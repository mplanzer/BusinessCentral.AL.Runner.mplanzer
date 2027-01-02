// The cultures that AL code sets itself. The runtime decides in which code one counts (al-vm dotnet/al_culture.rs); here each culture
// object that AL code made current has a number, and the `culture` request names the one that counts now.
using System.Globalization;
using System.Reflection;
using System.Text.Json.Nodes;

namespace AlDotNetSidecar;

public sealed class AlCulture(RegionCulture regionCulture)
{
    readonly CultureInfo uiStart = CultureInfo.CurrentUICulture;
    readonly List<CultureInfo> objects = [];
    /// The object that AL code set last, whichever code it counts in.
    CultureInfo? last, lastUi;
    /// The UI culture that counts now. .NET has it only while AL code reads or sets it: what else depends on it is not measured
    /// (texts of time zones and regions do not change, corpus-pr2908:"DOT CuScope Tests"/CultureScope_UiCultureOfLanguage).
    CultureInfo ui = CultureInfo.CurrentUICulture;
    JsonObject cultures = [];

    /// `al`, `uiObject`: numbers of `objects`; `language`: the LCID of the UI culture. Null: the culture of the region or session.
    public void Use(string? region, int? al, int? uiObject, int? language)
    {
        regionCulture.Set(region);
        CultureInfo.CurrentCulture = al is { } n ? objects[n] : regionCulture.Current;
        ui = uiObject is { } u ? objects[u] : language is { } l ? CultureInfo.GetCultureInfo(l) : uiStart;
    }

    /// Calls `m` through `call`, and notes what it did to the cultures.
    public object? Invoke(MethodInfo m, object? target, object?[] args, Func<object?> call)
    {
        var culture = CultureInfo.CurrentCulture;
        bool ofUi = m.Name is "get_CurrentUICulture" or "set_CurrentUICulture" || m.Name == "get_DisplayName" && target is CultureInfo;
        var others = CultureInfo.CurrentUICulture;
        if (ofUi) CultureInfo.CurrentUICulture = ui;
        object? result = null;
        Exception? failure = null;
        try { return result = call(); }
        catch (TargetInvocationException e) { failure = e.InnerException; throw; }
        finally
        {
            if (ofUi)
            {
                if (!ReferenceEquals(CultureInfo.CurrentUICulture, ui))
                {
                    lastUi = ui = CultureInfo.CurrentUICulture;
                    cultures["setUi"] = Number(ui);
                }
                else if (!ReferenceEquals(ui, lastUi ?? uiStart)) cultures["ui"] = true;
                CultureInfo.CurrentUICulture = others;
            }
            if (!ReferenceEquals(CultureInfo.CurrentCulture, culture))
            {
                last = CultureInfo.CurrentCulture;
                cultures["set"] = Number(last);
            }
            else if (last != null && !ReferenceEquals(last, culture) && MayDiffer(m, target, args, result, failure))
                cultures["ended"] = true;
        }
    }

    int Number(CultureInfo c)
    {
        int n = objects.FindIndex(o => ReferenceEquals(o, c));
        if (n >= 0) return n;
        objects.Add(c);
        return objects.Count - 1;
    }

    /// Whether the call may give something else in the culture that AL code set last. A call without an effect is asked again in it.
    /// Any other counts when it can write or read a date or a number, or compares texts.
    bool MayDiffer(MethodInfo m, object? target, object?[] args, object? result, Exception? failure)
    {
        var type = m.DeclaringType!;
        bool reader = m.IsSpecialName && m.Name.StartsWith("get_") && (m.IsStatic || m.Name == "get_CurrentCulture");
        if (reader || RegionCulture.Repeatable(m, target, args))
            return !RegionCulture.SameIn(last!, m, target, args, result, failure);
        bool takesObjects = m.GetParameters().Any(p => p.ParameterType == typeof(object) || p.ParameterType == typeof(object[]));
        return m.Name.Contains("Sort") || m.Name.Contains("Compare")
            || type.Namespace?.StartsWith("System.Collections") == true && type.Name.StartsWith("Sorted")
            || args.Append(target).Any(v => Formatted(v, takesObjects));
    }

    static bool Formatted(object? v, bool numbers) => v switch
    {
        DateTime or DateTimeOffset or TimeSpan or decimal or double or float => true,
        object?[] a => a.Any(x => Formatted(x, numbers)),
        int or long or short => numbers,
        _ => false,
    };

    /// Adds to the reply what the call did.
    public void Note(JsonObject reply)
    {
        if (cultures.Count > 0) reply["cultures"] = cultures;
        cultures = [];
    }

    /// The end of a session.
    public void Forget()
    {
        regionCulture.Forget();
        Use(null, null, null, null);
        objects.Clear();
        (last, lastUi, cultures) = (null, null, []);
    }
}
