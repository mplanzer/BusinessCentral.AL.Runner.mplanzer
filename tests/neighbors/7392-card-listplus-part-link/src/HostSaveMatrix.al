// The matrix of review round 9: what the save of a host with a failed link value does at each step. Steps: n:x and o:x type x into Note and
// Other; L and Q = the part with the failed link value and the one beside it; H = the host. Expected per step: answer/MODIFY when the save
// ran [stored note,other, H9 = the row the save inserted before its error, x = the typed row of the part Quiet]. The values are
// those of BC 28.5 and 29.0 (local); the corpus holds the same kinds of cells in "PGF Host Save Error Tests".
codeunit 78745 "NFL Host Save Matrix"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "NFL Log";

    [Test]
    procedure Card_One_LinesLast_Two_LinesSetValue()
    begin
        CardSteps('n:one,LLast,n:two,LSet', '[] No/MODIFY[one] [one] No row[one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_LinesLast_Two_LinesActivate()
    begin
        CardSteps('n:one,LLast,n:two,LAct', '[] No/MODIFY[one] [one] [one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_LinesLast_Two_LinesAssign()
    begin
        CardSteps('n:one,LLast,n:two,LVal', '[] No/MODIFY[one] [one] No row[one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_LinesLast_Two_QuietSetValue()
    begin
        CardSteps('n:one,LLast,n:two,QSet', '[] No/MODIFY[one] [one] [one] MODIFY[two x]');
    end;

    [Test]
    procedure Card_One_LinesLast_Two_QuietActivate()
    begin
        CardSteps('n:one,LLast,n:two,QAct', '[] No/MODIFY[one] [one] [one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_LinesLast_Two_QuietAssign()
    begin
        CardSteps('n:one,LLast,n:two,QVal', '[] No/MODIFY[one] [one] [one] MODIFY[two x]');
    end;

    [Test]
    procedure Card_One_LinesLast_Two_LinesLast()
    begin
        CardSteps('n:one,LLast,n:two,LLast', '[] No/MODIFY[one] [one] No[one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_LinesLast_Two_QuietLast()
    begin
        CardSteps('n:one,LLast,n:two,QLast', '[] No/MODIFY[one] [one] Yes[one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_LinesLast_Other_LinesSetValue()
    begin
        CardSteps('n:one,LLast,o:two,LSet', '[] No/MODIFY[one] [one] No row/MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Card_One_LinesLast_Other_LinesActivate()
    begin
        CardSteps('n:one,LLast,o:two,LAct', '[] No/MODIFY[one] [one] MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Card_One_LinesLast_Other_LinesAssign()
    begin
        CardSteps('n:one,LLast,o:two,LVal', '[] No/MODIFY[one] [one] No row/MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Card_One_LinesLast_Other_QuietSetValue()
    begin
        CardSteps('n:one,LLast,o:two,QSet', '[] No/MODIFY[one] [one] MODIFY[one,two] [one,two x]');
    end;

    [Test]
    procedure Card_One_LinesLast_Other_QuietActivate()
    begin
        CardSteps('n:one,LLast,o:two,QAct', '[] No/MODIFY[one] [one] MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Card_One_LinesLast_Other_QuietAssign()
    begin
        CardSteps('n:one,LLast,o:two,QVal', '[] No/MODIFY[one] [one] MODIFY[one,two] [one,two x]');
    end;

    [Test]
    procedure Card_One_LinesLast_Other_LinesLast()
    begin
        CardSteps('n:one,LLast,o:two,LLast', '[] No/MODIFY[one] [one] No[one] MODIFY[one,two]');
    end;

    [Test]
    procedure Card_One_LinesLast_Other_QuietLast()
    begin
        CardSteps('n:one,LLast,o:two,QLast', '[] No/MODIFY[one] [one] Yes/MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Card_One_QuietLast_Two_LinesSetValue()
    begin
        CardSteps('n:one,QLast,n:two,LSet', '[] Yes/MODIFY[one] [one] No row[one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_QuietLast_Two_LinesActivate()
    begin
        CardSteps('n:one,QLast,n:two,LAct', '[] Yes/MODIFY[one] [one] [one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_QuietLast_Two_LinesAssign()
    begin
        CardSteps('n:one,QLast,n:two,LVal', '[] Yes/MODIFY[one] [one] No row[one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_QuietLast_Two_QuietSetValue()
    begin
        CardSteps('n:one,QLast,n:two,QSet', '[] Yes/MODIFY[one] [one] [one] MODIFY[two x]');
    end;

    [Test]
    procedure Card_One_QuietLast_Two_QuietActivate()
    begin
        CardSteps('n:one,QLast,n:two,QAct', '[] Yes/MODIFY[one] [one] [one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_QuietLast_Two_QuietAssign()
    begin
        CardSteps('n:one,QLast,n:two,QVal', '[] Yes/MODIFY[one] [one] [one] MODIFY[two x]');
    end;

    [Test]
    procedure Card_One_QuietLast_Two_LinesLast()
    begin
        CardSteps('n:one,QLast,n:two,LLast', '[] Yes/MODIFY[one] [one] No[one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_QuietLast_Two_QuietLast()
    begin
        CardSteps('n:one,QLast,n:two,QLast', '[] Yes/MODIFY[one] [one] Yes[one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_QuietLast_Other_LinesSetValue()
    begin
        CardSteps('n:one,QLast,o:two,LSet', '[] Yes/MODIFY[one] [one] No row/MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Card_One_QuietLast_Other_LinesActivate()
    begin
        CardSteps('n:one,QLast,o:two,LAct', '[] Yes/MODIFY[one] [one] MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Card_One_QuietLast_Other_LinesAssign()
    begin
        CardSteps('n:one,QLast,o:two,LVal', '[] Yes/MODIFY[one] [one] No row/MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Card_One_QuietLast_Other_QuietSetValue()
    begin
        CardSteps('n:one,QLast,o:two,QSet', '[] Yes/MODIFY[one] [one] MODIFY[one,two] [one,two x]');
    end;

    [Test]
    procedure Card_One_QuietLast_Other_QuietActivate()
    begin
        CardSteps('n:one,QLast,o:two,QAct', '[] Yes/MODIFY[one] [one] MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Card_One_QuietLast_Other_QuietAssign()
    begin
        CardSteps('n:one,QLast,o:two,QVal', '[] Yes/MODIFY[one] [one] MODIFY[one,two] [one,two x]');
    end;

    [Test]
    procedure Card_One_QuietLast_Other_LinesLast()
    begin
        CardSteps('n:one,QLast,o:two,LLast', '[] Yes/MODIFY[one] [one] No/MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Card_One_QuietLast_Other_QuietLast()
    begin
        CardSteps('n:one,QLast,o:two,QLast', '[] Yes/MODIFY[one] [one] Yes[one] MODIFY[one,two]');
    end;

    [Test]
    procedure Card_One_LinesSetValue_Two_LinesSetValue()
    begin
        CardSteps('n:one,LSet,n:two,LSet', '[] No row/MODIFY[one] [one] No row/MODIFY[two] [two]');
    end;

    [Test]
    procedure Card_One_LinesSetValue_Two_LinesActivate()
    begin
        CardSteps('n:one,LSet,n:two,LAct', '[] No row/MODIFY[one] [one] MODIFY[two] [two]');
    end;

    [Test]
    procedure Card_One_LinesSetValue_Two_LinesAssign()
    begin
        CardSteps('n:one,LSet,n:two,LVal', '[] No row/MODIFY[one] [one] No row/MODIFY[two] [two]');
    end;

    [Test]
    procedure Card_One_LinesSetValue_Two_QuietSetValue()
    begin
        CardSteps('n:one,LSet,n:two,QSet', '[] No row/MODIFY[one] [one] MODIFY[two] [two x]');
    end;

    [Test]
    procedure Card_One_LinesSetValue_Two_LinesLast()
    begin
        CardSteps('n:one,LSet,n:two,LLast', '[] No row/MODIFY[one] [one] No[one] MODIFY[two]');
    end;

    [Test]
    procedure Card_One_LinesSetValue_Two_QuietLast()
    begin
        CardSteps('n:one,LSet,n:two,QLast', '[] No row/MODIFY[one] [one] Yes/MODIFY[two] [two]');
    end;

    [Test]
    procedure Card_Testfield()
    begin
        CardSteps('n:testfield', '[] MODIFY[]');
    end;

    [Test]
    procedure Card_Testfield_LinesLast()
    begin
        CardSteps('n:testfield,LLast', '[] No/MODIFY[] MODIFY[]');
    end;

    [Test]
    procedure Card_Testfield_LinesLast_Commit()
    begin
        CardSteps('n:testfield,LLast,commit', '[] No/MODIFY[] [] MODIFY[]');
    end;

    [Test]
    procedure Card_Testfield_LinesLast_Testfield()
    begin
        CardSteps('n:testfield,LLast,n:testfield', '[] No/MODIFY[] [] MODIFY[]');
    end;

    [Test]
    procedure Card_Testfield_LinesLast_Fine()
    begin
        CardSteps('n:testfield,LLast,n:fine', '[] No/MODIFY[] [] MODIFY[fine]');
    end;

    [Test]
    procedure Card_Testfield_LinesLast_QuietLast()
    begin
        CardSteps('n:testfield,LLast,QLast', '[] No/MODIFY[] Yes[] MODIFY[]');
    end;

    [Test]
    procedure Card_Testfield_LinesSetValue()
    begin
        CardSteps('n:testfield,LSet', '[] No row/MODIFY[] MODIFY[]');
    end;

    [Test]
    procedure Card_Testfield_QuietSetValue()
    begin
        CardSteps('n:testfield,QSet', '[] MODIFY[] MODIFY[]');
    end;

    [Test]
    procedure Card_Fielderror()
    begin
        CardSteps('n:fielderror', '[] MODIFY[]');
    end;

    [Test]
    procedure Card_Fielderror_LinesLast()
    begin
        CardSteps('n:fielderror,LLast', '[] No/MODIFY[] []');
    end;

    [Test]
    procedure Card_Fielderror_LinesLast_Commit()
    begin
        CardSteps('n:fielderror,LLast,commit', '[] No/MODIFY[] [] []');
    end;

    [Test]
    procedure Card_Fielderror_LinesLast_Fielderror()
    begin
        CardSteps('n:fielderror,LLast,n:fielderror', '[] No/MODIFY[] [] []');
    end;

    [Test]
    procedure Card_Fielderror_LinesLast_Fine()
    begin
        CardSteps('n:fielderror,LLast,n:fine', '[] No/MODIFY[] [] []');
    end;

    [Test]
    procedure Card_Fielderror_LinesLast_QuietLast()
    begin
        CardSteps('n:fielderror,LLast,QLast', '[] No/MODIFY[] Yes[] []');
    end;

    [Test]
    procedure Card_Fielderror_LinesSetValue()
    begin
        CardSteps('n:fielderror,LSet', '[] No row/MODIFY[] []');
    end;

    [Test]
    procedure Card_Fielderror_QuietSetValue()
    begin
        CardSteps('n:fielderror,QSet', '[] MODIFY[] []');
    end;

    [Test]
    procedure Card_Get()
    begin
        CardSteps('n:get', '[] MODIFY[]');
    end;

    [Test]
    procedure Card_Get_LinesLast()
    begin
        CardSteps('n:get,LLast', '[] No/MODIFY[] []');
    end;

    [Test]
    procedure Card_Get_LinesLast_Commit()
    begin
        CardSteps('n:get,LLast,commit', '[] No/MODIFY[] [] []');
    end;

    [Test]
    procedure Card_Get_LinesLast_Get()
    begin
        CardSteps('n:get,LLast,n:get', '[] No/MODIFY[] [] []');
    end;

    [Test]
    procedure Card_Get_LinesLast_Fine()
    begin
        CardSteps('n:get,LLast,n:fine', '[] No/MODIFY[] [] []');
    end;

    [Test]
    procedure Card_Get_LinesLast_QuietLast()
    begin
        CardSteps('n:get,LLast,QLast', '[] No/MODIFY[] Yes[] []');
    end;

    [Test]
    procedure Card_Get_LinesSetValue()
    begin
        CardSteps('n:get,LSet', '[] No row/MODIFY[] []');
    end;

    [Test]
    procedure Card_Get_QuietSetValue()
    begin
        CardSteps('n:get,QSet', '[] MODIFY[] []');
    end;

    [Test]
    procedure Card_Write()
    begin
        CardSteps('n:write', '[] MODIFY[ H9]');
    end;

    [Test]
    procedure Card_Write_LinesLast()
    begin
        CardSteps('n:write,LLast', '[] No/MODIFY[ H9] [ H9]');
    end;

    [Test]
    procedure Card_Write_LinesLast_Commit()
    begin
        CardSteps('n:write,LLast,commit', '[] No/MODIFY[ H9] [ H9] [ H9]');
    end;

    [Test]
    procedure Card_Write_LinesLast_Write()
    begin
        CardSteps('n:write,LLast,n:write', '[] No/MODIFY[ H9] [ H9] [ H9]');
    end;

    [Test]
    procedure Card_Write_LinesLast_Fine()
    begin
        CardSteps('n:write,LLast,n:fine', '[] No/MODIFY[ H9] [ H9] [ H9]');
    end;

    [Test]
    procedure Card_Write_LinesLast_QuietLast()
    begin
        CardSteps('n:write,LLast,QLast', '[] No/MODIFY[ H9] Yes[ H9] [ H9]');
    end;

    [Test]
    procedure Card_Write_LinesSetValue()
    begin
        CardSteps('n:write,LSet', '[] No row/MODIFY[ H9] [ H9]');
    end;

    [Test]
    procedure Card_Write_QuietSetValue()
    begin
        CardSteps('n:write,QSet', '[] MODIFY[ H9] [ H9]');
    end;

    [Test]
    procedure Card_LinesLast_Error()
    begin
        CardSteps('LLast,n:error', 'No[] [] MODIFY[]');
    end;

    [Test]
    procedure Card_LinesLast_Error_LinesLast()
    begin
        CardSteps('LLast,n:error,LLast', 'No[] [] No[] MODIFY[]');
    end;

    [Test]
    procedure Card_LinesRead_Error_LinesRead()
    begin
        CardSteps('LRead,n:error,LRead', '[] [] [] MODIFY[]');
    end;

    [Test]
    procedure Card_QuietLast_Error_QuietLast()
    begin
        CardSteps('QLast,n:error,QLast', 'Yes[] [] Yes[] MODIFY[]');
    end;

    [Test]
    procedure Card_QuietLast_Error_LinesLast()
    begin
        CardSteps('QLast,n:error,LLast', 'Yes[] [] No/MODIFY[] []');
    end;

    [Test]
    procedure Card_Error()
    begin
        CardSteps('n:error', '[] MODIFY[]');
    end;

    [Test]
    procedure Card_Error_LinesLast_QuietSetValue_LinesSetValue()
    begin
        CardSteps('n:error,LLast,QSet,LSet', '[] No/MODIFY[] [] No row[ x] [ x]');
    end;

    [Test]
    procedure Card_Error_QuietSetValue_LinesLast()
    begin
        CardSteps('n:error,QSet,LLast', '[] MODIFY[] No[ x] [ x]');
    end;

    [Test]
    procedure Card_Error_LinesLast_HostLast()
    begin
        CardSteps('n:error,LLast,HLast', '[] No/MODIFY[] Yes[] []');
    end;

    [Test]
    procedure Card_Error_LinesLast_QuietSetValue_OK()
    begin
        CardSteps('n:error,LLast,QSet,HOK', '[] No/MODIFY[] [] [ x] [ x]');
    end;

    [Test]
    procedure Card_Testfield_QuietSetValue_LinesLast()
    begin
        CardSteps('n:testfield,QSet,LLast', '[] MODIFY[] No[ x] MODIFY[ x]');
    end;

    [Test]
    procedure Card_Testfield_LinesLast_Other_QuietLast()
    begin
        CardSteps('n:testfield,LLast,o:oth,QLast', '[] No/MODIFY[] [] Yes/MODIFY[] MODIFY[]');
    end;

    [Test]
    procedure Card_Testfield_LinesSetValue_Fine_QuietLast()
    begin
        CardSteps('n:testfield,LSet,n:fine,QLast', '[] No row/MODIFY[] [] Yes/MODIFY[fine] [fine]');
    end;

    [Test]
    procedure Card_Testfield_LinesLast_OK()
    begin
        CardSteps('n:testfield,LLast,HOK', '[] No/MODIFY[] MODIFY MODIFY[] MODIFY[]');
    end;

    [Test]
    procedure Card_Veto_QuietSetValue()
    begin
        CardSteps('n:veto,QSet', '[] MODIFY[] [ x]');
    end;

    [Test]
    procedure Card_Veto_LinesSetValue_Veto_QuietLast()
    begin
        CardSteps('n:veto,LSet,n:veto,QLast', '[] No row/MODIFY[] [] Yes[] []');
    end;

    [Test]
    procedure Card_Veto_LinesLast_Other_QuietLast()
    begin
        CardSteps('n:veto,LLast,o:oth,QLast', '[] No/MODIFY[] [] Yes/MODIFY[] []');
    end;

    [Test]
    procedure Card_Empty_LinesLast()
    begin
        CardSteps('n:empty,LLast', '[] No/MODIFY[] MODIFY[]');
    end;

    [Test]
    procedure Card_Veto_HostPrevious()
    begin
        CardSteps('n:veto,HPrev', '[] No/MODIFY[] []');
    end;

    [Test]
    procedure Document_One_LinesLast_Two_LinesSetValue()
    begin
        DocumentSteps('n:one,LLast,n:two,LSet', '[] No/MODIFY[one] [one] No row[one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_LinesLast_Two_LinesActivate()
    begin
        DocumentSteps('n:one,LLast,n:two,LAct', '[] No/MODIFY[one] [one] [one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_LinesLast_Two_LinesAssign()
    begin
        DocumentSteps('n:one,LLast,n:two,LVal', '[] No/MODIFY[one] [one] No row[one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_LinesLast_Two_QuietSetValue()
    begin
        DocumentSteps('n:one,LLast,n:two,QSet', '[] No/MODIFY[one] [one] [one] MODIFY[two x]');
    end;

    [Test]
    procedure Document_One_LinesLast_Two_QuietActivate()
    begin
        DocumentSteps('n:one,LLast,n:two,QAct', '[] No/MODIFY[one] [one] [one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_LinesLast_Two_QuietAssign()
    begin
        DocumentSteps('n:one,LLast,n:two,QVal', '[] No/MODIFY[one] [one] [one] MODIFY[two x]');
    end;

    [Test]
    procedure Document_One_LinesLast_Two_LinesLast()
    begin
        DocumentSteps('n:one,LLast,n:two,LLast', '[] No/MODIFY[one] [one] No[one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_LinesLast_Two_QuietLast()
    begin
        DocumentSteps('n:one,LLast,n:two,QLast', '[] No/MODIFY[one] [one] Yes[one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_LinesLast_Other_LinesSetValue()
    begin
        DocumentSteps('n:one,LLast,o:two,LSet', '[] No/MODIFY[one] [one] No row/MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Document_One_LinesLast_Other_LinesActivate()
    begin
        DocumentSteps('n:one,LLast,o:two,LAct', '[] No/MODIFY[one] [one] MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Document_One_LinesLast_Other_LinesAssign()
    begin
        DocumentSteps('n:one,LLast,o:two,LVal', '[] No/MODIFY[one] [one] No row/MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Document_One_LinesLast_Other_QuietSetValue()
    begin
        DocumentSteps('n:one,LLast,o:two,QSet', '[] No/MODIFY[one] [one] MODIFY[one,two] [one,two x]');
    end;

    [Test]
    procedure Document_One_LinesLast_Other_QuietActivate()
    begin
        DocumentSteps('n:one,LLast,o:two,QAct', '[] No/MODIFY[one] [one] MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Document_One_LinesLast_Other_QuietAssign()
    begin
        DocumentSteps('n:one,LLast,o:two,QVal', '[] No/MODIFY[one] [one] MODIFY[one,two] [one,two x]');
    end;

    [Test]
    procedure Document_One_LinesLast_Other_LinesLast()
    begin
        DocumentSteps('n:one,LLast,o:two,LLast', '[] No/MODIFY[one] [one] No[one] MODIFY[one,two]');
    end;

    [Test]
    procedure Document_One_LinesLast_Other_QuietLast()
    begin
        DocumentSteps('n:one,LLast,o:two,QLast', '[] No/MODIFY[one] [one] Yes/MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Document_One_QuietLast_Two_LinesSetValue()
    begin
        DocumentSteps('n:one,QLast,n:two,LSet', '[] Yes/MODIFY[one] [one] No row[one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_QuietLast_Two_LinesActivate()
    begin
        DocumentSteps('n:one,QLast,n:two,LAct', '[] Yes/MODIFY[one] [one] [one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_QuietLast_Two_LinesAssign()
    begin
        DocumentSteps('n:one,QLast,n:two,LVal', '[] Yes/MODIFY[one] [one] No row[one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_QuietLast_Two_QuietSetValue()
    begin
        DocumentSteps('n:one,QLast,n:two,QSet', '[] Yes/MODIFY[one] [one] [one] MODIFY[two x]');
    end;

    [Test]
    procedure Document_One_QuietLast_Two_QuietActivate()
    begin
        DocumentSteps('n:one,QLast,n:two,QAct', '[] Yes/MODIFY[one] [one] [one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_QuietLast_Two_QuietAssign()
    begin
        DocumentSteps('n:one,QLast,n:two,QVal', '[] Yes/MODIFY[one] [one] [one] MODIFY[two x]');
    end;

    [Test]
    procedure Document_One_QuietLast_Two_LinesLast()
    begin
        DocumentSteps('n:one,QLast,n:two,LLast', '[] Yes/MODIFY[one] [one] No[one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_QuietLast_Two_QuietLast()
    begin
        DocumentSteps('n:one,QLast,n:two,QLast', '[] Yes/MODIFY[one] [one] Yes[one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_QuietLast_Other_LinesSetValue()
    begin
        DocumentSteps('n:one,QLast,o:two,LSet', '[] Yes/MODIFY[one] [one] No row/MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Document_One_QuietLast_Other_LinesActivate()
    begin
        DocumentSteps('n:one,QLast,o:two,LAct', '[] Yes/MODIFY[one] [one] MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Document_One_QuietLast_Other_LinesAssign()
    begin
        DocumentSteps('n:one,QLast,o:two,LVal', '[] Yes/MODIFY[one] [one] No row/MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Document_One_QuietLast_Other_QuietSetValue()
    begin
        DocumentSteps('n:one,QLast,o:two,QSet', '[] Yes/MODIFY[one] [one] MODIFY[one,two] [one,two x]');
    end;

    [Test]
    procedure Document_One_QuietLast_Other_QuietActivate()
    begin
        DocumentSteps('n:one,QLast,o:two,QAct', '[] Yes/MODIFY[one] [one] MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Document_One_QuietLast_Other_QuietAssign()
    begin
        DocumentSteps('n:one,QLast,o:two,QVal', '[] Yes/MODIFY[one] [one] MODIFY[one,two] [one,two x]');
    end;

    [Test]
    procedure Document_One_QuietLast_Other_LinesLast()
    begin
        DocumentSteps('n:one,QLast,o:two,LLast', '[] Yes/MODIFY[one] [one] No/MODIFY[one,two] [one,two]');
    end;

    [Test]
    procedure Document_One_QuietLast_Other_QuietLast()
    begin
        DocumentSteps('n:one,QLast,o:two,QLast', '[] Yes/MODIFY[one] [one] Yes[one] MODIFY[one,two]');
    end;

    [Test]
    procedure Document_One_LinesSetValue_Two_LinesSetValue()
    begin
        DocumentSteps('n:one,LSet,n:two,LSet', '[] No row/MODIFY[one] [one] No row/MODIFY[two] [two]');
    end;

    [Test]
    procedure Document_One_LinesSetValue_Two_LinesActivate()
    begin
        DocumentSteps('n:one,LSet,n:two,LAct', '[] No row/MODIFY[one] [one] MODIFY[two] [two]');
    end;

    [Test]
    procedure Document_One_LinesSetValue_Two_LinesAssign()
    begin
        DocumentSteps('n:one,LSet,n:two,LVal', '[] No row/MODIFY[one] [one] No row/MODIFY[two] [two]');
    end;

    [Test]
    procedure Document_One_LinesSetValue_Two_QuietSetValue()
    begin
        DocumentSteps('n:one,LSet,n:two,QSet', '[] No row/MODIFY[one] [one] MODIFY[two] [two x]');
    end;

    [Test]
    procedure Document_One_LinesSetValue_Two_LinesLast()
    begin
        DocumentSteps('n:one,LSet,n:two,LLast', '[] No row/MODIFY[one] [one] No[one] MODIFY[two]');
    end;

    [Test]
    procedure Document_One_LinesSetValue_Two_QuietLast()
    begin
        DocumentSteps('n:one,LSet,n:two,QLast', '[] No row/MODIFY[one] [one] Yes/MODIFY[two] [two]');
    end;

    [Test]
    procedure Document_Testfield()
    begin
        DocumentSteps('n:testfield', '[] MODIFY[]');
    end;

    [Test]
    procedure Document_Testfield_LinesLast()
    begin
        DocumentSteps('n:testfield,LLast', '[] No/MODIFY[] MODIFY[]');
    end;

    [Test]
    procedure Document_Testfield_LinesLast_Commit()
    begin
        DocumentSteps('n:testfield,LLast,commit', '[] No/MODIFY[] [] MODIFY[]');
    end;

    [Test]
    procedure Document_Testfield_LinesLast_Testfield()
    begin
        DocumentSteps('n:testfield,LLast,n:testfield', '[] No/MODIFY[] [] MODIFY[]');
    end;

    [Test]
    procedure Document_Testfield_LinesLast_Fine()
    begin
        DocumentSteps('n:testfield,LLast,n:fine', '[] No/MODIFY[] [] MODIFY[fine]');
    end;

    [Test]
    procedure Document_Testfield_LinesLast_QuietLast()
    begin
        DocumentSteps('n:testfield,LLast,QLast', '[] No/MODIFY[] Yes[] MODIFY[]');
    end;

    [Test]
    procedure Document_Testfield_LinesSetValue()
    begin
        DocumentSteps('n:testfield,LSet', '[] No row/MODIFY[] MODIFY[]');
    end;

    [Test]
    procedure Document_Testfield_QuietSetValue()
    begin
        DocumentSteps('n:testfield,QSet', '[] MODIFY[] MODIFY[]');
    end;

    [Test]
    procedure Document_Fielderror()
    begin
        DocumentSteps('n:fielderror', '[] MODIFY[]');
    end;

    [Test]
    procedure Document_Fielderror_LinesLast()
    begin
        DocumentSteps('n:fielderror,LLast', '[] No/MODIFY[] []');
    end;

    [Test]
    procedure Document_Fielderror_LinesLast_Commit()
    begin
        DocumentSteps('n:fielderror,LLast,commit', '[] No/MODIFY[] [] []');
    end;

    [Test]
    procedure Document_Fielderror_LinesLast_Fielderror()
    begin
        DocumentSteps('n:fielderror,LLast,n:fielderror', '[] No/MODIFY[] [] []');
    end;

    [Test]
    procedure Document_Fielderror_LinesLast_Fine()
    begin
        DocumentSteps('n:fielderror,LLast,n:fine', '[] No/MODIFY[] [] []');
    end;

    [Test]
    procedure Document_Fielderror_LinesLast_QuietLast()
    begin
        DocumentSteps('n:fielderror,LLast,QLast', '[] No/MODIFY[] Yes[] []');
    end;

    [Test]
    procedure Document_Fielderror_LinesSetValue()
    begin
        DocumentSteps('n:fielderror,LSet', '[] No row/MODIFY[] []');
    end;

    [Test]
    procedure Document_Fielderror_QuietSetValue()
    begin
        DocumentSteps('n:fielderror,QSet', '[] MODIFY[] []');
    end;

    [Test]
    procedure Document_Get()
    begin
        DocumentSteps('n:get', '[] MODIFY[]');
    end;

    [Test]
    procedure Document_Get_LinesLast()
    begin
        DocumentSteps('n:get,LLast', '[] No/MODIFY[] []');
    end;

    [Test]
    procedure Document_Get_LinesLast_Commit()
    begin
        DocumentSteps('n:get,LLast,commit', '[] No/MODIFY[] [] []');
    end;

    [Test]
    procedure Document_Get_LinesLast_Get()
    begin
        DocumentSteps('n:get,LLast,n:get', '[] No/MODIFY[] [] []');
    end;

    [Test]
    procedure Document_Get_LinesLast_Fine()
    begin
        DocumentSteps('n:get,LLast,n:fine', '[] No/MODIFY[] [] []');
    end;

    [Test]
    procedure Document_Get_LinesLast_QuietLast()
    begin
        DocumentSteps('n:get,LLast,QLast', '[] No/MODIFY[] Yes[] []');
    end;

    [Test]
    procedure Document_Get_LinesSetValue()
    begin
        DocumentSteps('n:get,LSet', '[] No row/MODIFY[] []');
    end;

    [Test]
    procedure Document_Get_QuietSetValue()
    begin
        DocumentSteps('n:get,QSet', '[] MODIFY[] []');
    end;

    [Test]
    procedure Document_Write()
    begin
        DocumentSteps('n:write', '[] MODIFY[ H9]');
    end;

    [Test]
    procedure Document_Write_LinesLast()
    begin
        DocumentSteps('n:write,LLast', '[] No/MODIFY[ H9] [ H9]');
    end;

    [Test]
    procedure Document_Write_LinesLast_Commit()
    begin
        DocumentSteps('n:write,LLast,commit', '[] No/MODIFY[ H9] [ H9] [ H9]');
    end;

    [Test]
    procedure Document_Write_LinesLast_Write()
    begin
        DocumentSteps('n:write,LLast,n:write', '[] No/MODIFY[ H9] [ H9] [ H9]');
    end;

    [Test]
    procedure Document_Write_LinesLast_Fine()
    begin
        DocumentSteps('n:write,LLast,n:fine', '[] No/MODIFY[ H9] [ H9] [ H9]');
    end;

    [Test]
    procedure Document_Write_LinesLast_QuietLast()
    begin
        DocumentSteps('n:write,LLast,QLast', '[] No/MODIFY[ H9] Yes[ H9] [ H9]');
    end;

    [Test]
    procedure Document_Write_LinesSetValue()
    begin
        DocumentSteps('n:write,LSet', '[] No row/MODIFY[ H9] [ H9]');
    end;

    [Test]
    procedure Document_Write_QuietSetValue()
    begin
        DocumentSteps('n:write,QSet', '[] MODIFY[ H9] [ H9]');
    end;

    [Test]
    procedure Document_LinesLast_Error()
    begin
        DocumentSteps('LLast,n:error', 'No[] [] MODIFY[]');
    end;

    [Test]
    procedure Document_LinesLast_Error_LinesLast()
    begin
        DocumentSteps('LLast,n:error,LLast', 'No[] [] No[] MODIFY[]');
    end;

    [Test]
    procedure Document_LinesRead_Error_LinesRead()
    begin
        DocumentSteps('LRead,n:error,LRead', '[] [] [] MODIFY[]');
    end;

    [Test]
    procedure Document_QuietLast_Error_QuietLast()
    begin
        DocumentSteps('QLast,n:error,QLast', 'Yes[] [] Yes[] MODIFY[]');
    end;

    [Test]
    procedure Document_QuietLast_Error_LinesLast()
    begin
        DocumentSteps('QLast,n:error,LLast', 'Yes[] [] No/MODIFY[] []');
    end;

    [Test]
    procedure Document_Error()
    begin
        DocumentSteps('n:error', '[] MODIFY[]');
    end;

    [Test]
    procedure Document_Error_LinesLast_QuietSetValue_LinesSetValue()
    begin
        DocumentSteps('n:error,LLast,QSet,LSet', '[] No/MODIFY[] [] No row[ x] [ x]');
    end;

    [Test]
    procedure Document_Error_QuietSetValue_LinesLast()
    begin
        DocumentSteps('n:error,QSet,LLast', '[] MODIFY[] No[ x] [ x]');
    end;

    [Test]
    procedure Document_Error_LinesLast_HostLast()
    begin
        DocumentSteps('n:error,LLast,HLast', '[] No/MODIFY[] Yes[] []');
    end;

    [Test]
    procedure Document_Error_LinesLast_QuietSetValue_OK()
    begin
        DocumentSteps('n:error,LLast,QSet,HOK', '[] No/MODIFY[] [] [ x] [ x]');
    end;

    [Test]
    procedure Document_Testfield_QuietSetValue_LinesLast()
    begin
        DocumentSteps('n:testfield,QSet,LLast', '[] MODIFY[] No[ x] MODIFY[ x]');
    end;

    [Test]
    procedure Document_Testfield_LinesLast_Other_QuietLast()
    begin
        DocumentSteps('n:testfield,LLast,o:oth,QLast', '[] No/MODIFY[] [] Yes/MODIFY[] MODIFY[]');
    end;

    [Test]
    procedure Document_Testfield_LinesSetValue_Fine_QuietLast()
    begin
        DocumentSteps('n:testfield,LSet,n:fine,QLast', '[] No row/MODIFY[] [] Yes/MODIFY[fine] [fine]');
    end;

    [Test]
    procedure Document_Testfield_LinesLast_OK()
    begin
        DocumentSteps('n:testfield,LLast,HOK', '[] No/MODIFY[] MODIFY MODIFY[] MODIFY[]');
    end;

    [Test]
    procedure Document_Veto_QuietSetValue()
    begin
        DocumentSteps('n:veto,QSet', '[] MODIFY[] [ x]');
    end;

    [Test]
    procedure Document_Veto_LinesSetValue_Veto_QuietLast()
    begin
        DocumentSteps('n:veto,LSet,n:veto,QLast', '[] No row/MODIFY[] [] Yes[] []');
    end;

    [Test]
    procedure Document_Veto_LinesLast_Other_QuietLast()
    begin
        DocumentSteps('n:veto,LLast,o:oth,QLast', '[] No/MODIFY[] [] Yes/MODIFY[] []');
    end;

    [Test]
    procedure Document_Empty_LinesLast()
    begin
        DocumentSteps('n:empty,LLast', '[] No/MODIFY[] MODIFY[]');
    end;

    [Test]
    procedure Document_Veto_HostPrevious()
    begin
        DocumentSteps('n:veto,HPrev', '[] No/MODIFY[] []');
    end;

    local procedure CardSteps(Steps: Text; Expected: Text)
    var
        P: TestPage "NFL Save Card";
        Step: Text;
        Answer: Text;
        Saves: Text;
        Got: Text;
    begin
        Seed();
        P.OpenEdit();
        Log.Take();
        Steps += ',close';
        foreach Step in Steps.Split(',') do begin
            Answer := '';
            if Step = 'commit' then
                Commit()
            else
                if not TryCardStep(P, Step, Answer) then
                    Answer := 'No row';
            Saves := Log.Take().Trim();
            if (Answer <> '') and (Saves <> '') then
                Saves := '/' + Saves;
            Got += Answer + Saves + Stored() + ' ';
        end;
        if Got.Trim() <> Expected then
            Error('Expected <%1>, got <%2>.', Expected, Got);
    end;

    [TryFunction]
    local procedure TryCardStep(var P: TestPage "NFL Save Card"; Step: Text; var O: Text)
    begin
        if Step.StartsWith('n:') then begin
            P.Note.SetValue(Step.Substring(3));
            exit;
        end;
        if Step.StartsWith('o:') then begin
            P.Other.SetValue(Step.Substring(3));
            exit;
        end;
        case Step of
            'LLast':
                O := Format(P.Lines.Last());
            'QLast':
                O := Format(P.Quiet.Last());
            'LAct':
                P.Lines.Descr.Activate();
            'QAct':
                P.Quiet.Descr.Activate();
            'LSet':
                P.Lines.Descr.SetValue('x');
            'QSet':
                P.Quiet.Descr.SetValue('x');
            'LVal':
                P.Lines.Descr.Value := 'x';
            'QVal':
                P.Quiet.Descr.Value := 'x';
            'LRead':
                O := P.Lines.Descr.Value();
            'HLast':
                O := Format(P.Last());
            'HPrev':
                O := Format(P.Previous());
            'HOK':
                P.OK().Invoke();
            'close':
                P.Close();
        end;
    end;

    local procedure DocumentSteps(Steps: Text; Expected: Text)
    var
        P: TestPage "NFL Save Document";
        Step: Text;
        Answer: Text;
        Saves: Text;
        Got: Text;
    begin
        Seed();
        P.OpenEdit();
        Log.Take();
        Steps += ',close';
        foreach Step in Steps.Split(',') do begin
            Answer := '';
            if Step = 'commit' then
                Commit()
            else
                if not TryDocumentStep(P, Step, Answer) then
                    Answer := 'No row';
            Saves := Log.Take().Trim();
            if (Answer <> '') and (Saves <> '') then
                Saves := '/' + Saves;
            Got += Answer + Saves + Stored() + ' ';
        end;
        if Got.Trim() <> Expected then
            Error('Expected <%1>, got <%2>.', Expected, Got);
    end;

    [TryFunction]
    local procedure TryDocumentStep(var P: TestPage "NFL Save Document"; Step: Text; var O: Text)
    begin
        if Step.StartsWith('n:') then begin
            P.Note.SetValue(Step.Substring(3));
            exit;
        end;
        if Step.StartsWith('o:') then begin
            P.Other.SetValue(Step.Substring(3));
            exit;
        end;
        case Step of
            'LLast':
                O := Format(P.Lines.Last());
            'QLast':
                O := Format(P.Quiet.Last());
            'LAct':
                P.Lines.Descr.Activate();
            'QAct':
                P.Quiet.Descr.Activate();
            'LSet':
                P.Lines.Descr.SetValue('x');
            'QSet':
                P.Quiet.Descr.SetValue('x');
            'LVal':
                P.Lines.Descr.Value := 'x';
            'QVal':
                P.Quiet.Descr.Value := 'x';
            'LRead':
                O := P.Lines.Descr.Value();
            'HLast':
                O := Format(P.Last());
            'HPrev':
                O := Format(P.Previous());
            'HOK':
                P.OK().Invoke();
            'close':
                P.Close();
        end;
    end;

    local procedure Stored() Result: Text
    var
        Head: Record "NFL Head";
        Quiet: Record "NFL Quiet Line";
    begin
        Head.Get('H1');
        Result := '[' + Head.Note;
        if Head.Other <> '' then
            Result += ',' + Head.Other;
        if Head.Get('H9') then
            Result += ' H9';
        Quiet.SetRange(Descr, 'x');
        if not Quiet.IsEmpty() then
            Result += ' x';
        Result += ']';
    end;

    local procedure Seed()
    var
        Head: Record "NFL Head";
        Line: Record "NFL Line";
        Quiet: Record "NFL Quiet Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Quiet.DeleteAll();
        Head."Code" := 'H1';
        Head.Insert();
        Head."Code" := 'H2';
        Head.Insert();
        Quiet."Head Code" := 'H1';
        Quiet."Line No." := 10000;
        Quiet.Descr := 'q';
        Quiet.Insert();
        Commit();
        Log.Reset('error');
    end;
}
