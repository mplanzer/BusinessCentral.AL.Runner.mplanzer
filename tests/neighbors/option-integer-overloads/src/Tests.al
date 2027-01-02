// Each test calls one shape next to the measured ones. All of them pass on BC, and the undecided ones at the end are not measured.
codeunit 95710 "Neighbor OIO Tests"
{
    Subtype = Test;

    [Test]
    procedure OptionVariable()
    var
        O: Option A,B;
    begin
        Check(OptionOrInteger(O), 'Integer');
    end;

    [Test]
    procedure OptionMember()
    var
        O: Option A,B;
    begin
        Check(OptionOrInteger(O::B), 'Integer');
    end;

    [Test]
    procedure OptionField()
    var
        Row: Record "Neighbor OIO Row";
    begin
        Check(OptionOrInteger(Row.Choice), 'Integer');
    end;

    [Test]
    procedure OptionFieldMember()
    var
        Row: Record "Neighbor OIO Row";
    begin
        Check(OptionOrInteger(Row.Choice::B), 'Integer');
    end;

    [Test]
    procedure IntegerVariable()
    var
        I: Integer;
    begin
        Check(OptionOrInteger(I), 'Integer');
    end;

    [Test]
    procedure BigIntegerVariable()
    var
        L: BigInteger;
    begin
        Check(OptionOrInteger(L), 'Option');
    end;

    [Test]
    procedure DecimalVariable()
    var
        D: Decimal;
    begin
        Check(OptionOrInteger(D), 'Option');
    end;

    [Test]
    procedure HolderTable()
    var
        O: Option A,B;
        Row: Record "Neighbor OIO Row";
    begin
        Check(Row.OfTable(O), 'Integer');
    end;

    [Test]
    procedure HolderPage()
    var
        O: Option A,B;
        Pag: Page "Neighbor OIO Page";
    begin
        Check(Pag.OfPage(O), 'Integer');
    end;

    [Test]
    procedure HolderCodeunit()
    var
        O: Option A,B;
        Host: Codeunit "Neighbor OIO Host";
    begin
        Check(Host.OfCodeunit(O), 'Integer');
    end;

    [Test]
    procedure HolderInterface()
    var
        O: Option A,B;
        Holder: Interface "Neighbor OIO Holder";
    begin
        Holder := GetHolder();
        Check(Holder.OfInterface(O), 'Integer');
    end;

    [Test]
    procedure LocalProcedure()
    var
        O: Option A,B;
    begin
        Check(LocalOptionOrInteger(O), 'Integer');
    end;

    [Test]
    procedure OwnTypeAmongThree()
    var
        O: Option A,B;
    begin
        Check(ThreeOverloads(O), 'Integer');
    end;

    [Test]
    procedure LiteralByteLimitInside()
    begin
        Check(BigIntegerOrByte(255), 'Byte');
    end;

    [Test]
    procedure LiteralByteLimitOutside()
    begin
        Check(BigIntegerOrByte(256), 'BigInteger');
    end;

    [Test]
    procedure LiteralCharLimitInside()
    begin
        Check(BigIntegerOrChar(32767), 'Char');
    end;

    [Test]
    procedure LiteralCharLimitOutside()
    begin
        Check(BigIntegerOrChar(32768), 'BigInteger');
    end;

    [Test]
    procedure VarOptionAgainstInteger()
    var
        O: Option A,B;
    begin
        Check(VarOptionOrInteger(O), 'Integer');
    end;

    [Test]
    procedure TwoParametersOneEarlier()
    var
        O: Option A,B;
    begin
        Check(TwoParameters(O, O), 'second');
    end;

    [Test]
    procedure TextLiteral()
    begin
        Check(TextOrInteger('x'), 'Text');
    end;

    [Test]
    procedure BooleanAgainstOption()
    begin
        Check(BooleanOrOption(true), 'Boolean');
    end;

    [Test]
    procedure VariantArgument()
    var
        V: Variant;
    begin
        V := 1;
        Check(VariantOrInteger(V), 'Variant');
    end;

    [Test]
    procedure ExactOptionAlone()
    var
        O: Option A,B;
    begin
        Check(SameMembersOrDecimal(O), 'Option');
    end;

    [Test]
    procedure ByArity()
    var
        O: Option A,B;
    begin
        Check(ByArity(O), 'one');
    end;

    [Test]
    procedure LocalOfAnotherObject()
    var
        Host: Codeunit "Neighbor OIO Host";
        O: Option A,B;
    begin
        Check(Host.WithLocal(O), 'public');
    end;

    [Test]
    procedure LocalOfAnotherObjectExactType()
    var
        Host: Codeunit "Neighbor OIO Host";
        I: Integer;
    begin
        Check(Host.WithLocal(I), 'public');
    end;

    [Test]
    procedure LocalOfAnotherObjectMember()
    var
        Host: Codeunit "Neighbor OIO Host";
        O: Option A,B;
    begin
        Check(Host.WithLocal(O::B), 'public');
    end;

    [Test]
    procedure InternalOfTheSameApp()
    var
        Host: Codeunit "Neighbor OIO Host";
        O: Option A,B;
    begin
        Check(Host.WithInternal(O), 'internal');
    end;

    [Test]
    procedure LocalOfATable()
    var
        Row: Record "Neighbor OIO Row";
        O: Option A,B;
    begin
        Check(Row.WithLocal(O), 'public');
    end;

    [Test]
    procedure ProtectedOfATable()
    var
        Row: Record "Neighbor OIO Row";
        O: Option A,B;
    begin
        Check(Row.WithProtected(O), 'public');
    end;

    [Test]
    procedure ProtectedInAnExtension()
    var
        Row: Record "Neighbor OIO Row";
    begin
        Check(Row.ExtensionWithProtected(), 'protected');
    end;

    [Test]
    procedure EnumToItsInterfaceOrVariant()
    var
        K: Enum "Neighbor OIO Kind";
    begin
        Check(VariantOrInterface(K), 'Interface');
    end;

    [Test]
    procedure EnumToItsInterfaceOrDecimal()
    var
        K: Enum "Neighbor OIO Kind";
    begin
        Check(DecimalOrInterface(K), 'Interface');
    end;

    [Test]
    procedure CallAsStatement()
    var
        Host: Codeunit "Neighbor OIO Host";
        O: Option A,B;
    begin
        Host.Note(O);
        Check(Host.LastNote(), 'Integer');
    end;

    local procedure GetHolder(): Interface "Neighbor OIO Holder"
    var
        Host: Codeunit "Neighbor OIO Host";
    begin
        exit(Host);
    end;

    procedure VariantOrInterface(P: Variant): Text
    begin
        exit('Variant');
    end;

    procedure VariantOrInterface(P: Interface "Neighbor OIO Holder"): Text
    begin
        exit('Interface');
    end;

    procedure DecimalOrInterface(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    procedure DecimalOrInterface(P: Interface "Neighbor OIO Holder"): Text
    begin
        exit('Interface');
    end;

    procedure OptionOrInteger(P: Option C,D): Text
    begin
        exit('Option');
    end;

    procedure OptionOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure LocalOptionOrInteger(P: Option C,D): Text
    begin
        exit('Option');
    end;

    local procedure LocalOptionOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    procedure ThreeOverloads(P: Option C,D): Text
    begin
        exit('Option');
    end;

    procedure ThreeOverloads(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    procedure ThreeOverloads(P: Integer): Text
    begin
        exit('Integer');
    end;

    procedure BigIntegerOrByte(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    procedure BigIntegerOrByte(P: Byte): Text
    begin
        exit('Byte');
    end;

    procedure BigIntegerOrChar(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    procedure BigIntegerOrChar(P: Char): Text
    begin
        exit('Char');
    end;

    procedure VarOptionOrInteger(var P: Option C,D): Text
    begin
        exit('Option');
    end;

    procedure VarOptionOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    procedure TwoParameters(P1: Option C,D; P2: Option C,D): Text
    begin
        exit('first');
    end;

    procedure TwoParameters(P1: Integer; P2: Option C,D): Text
    begin
        exit('second');
    end;

    procedure TextOrInteger(P: Text): Text
    begin
        exit('Text');
    end;

    procedure TextOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    procedure BooleanOrOption(P: Option C,D): Text
    begin
        exit('Option');
    end;

    procedure BooleanOrOption(P: Boolean): Text
    begin
        exit('Boolean');
    end;

    procedure VariantOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    procedure VariantOrInteger(P: Variant): Text
    begin
        exit('Variant');
    end;

    procedure SameMembersOrDecimal(P: Decimal): Text
    begin
        exit('Decimal');
    end;

    procedure SameMembersOrDecimal(P: Option A,B): Text
    begin
        exit('Option');
    end;

    procedure ByArity(P: Option C,D): Text
    begin
        exit('one');
    end;

    procedure ByArity(P: Integer; Q: Integer): Text
    begin
        exit('two');
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('Ran %1, expected %2', Actual, Expected);
    end;
}

// Shapes the order leaves undecided: main's result stays. The error text names the overload that ran.
codeunit 95711 "Neighbor OIO Undecided"
{
    Subtype = Test;

    // BC reports AL0196
    [Test]
    procedure SameMembersTie()
    var
        O: Option A,B;
    begin
        Error('Ran %1', SameMembersOrInteger(O));
    end;

    // not measured
    [Test]
    procedure CrossingOverloads()
    var
        O: Option A,B;
    begin
        Error('Ran %1', Crossing(O, O));
    end;

    // BC: Integer
    [Test]
    procedure OptionPlusOne()
    var
        O: Option A,B;
    begin
        Error('Ran %1', OptionOrInteger(O + 1));
    end;

    // BC: Char
    [Test]
    procedure ConstantExpressionAgainstChar()
    begin
        Error('Ran %1', BigIntegerOrChar(1 + 1));
    end;

    // not measured
    [Test]
    procedure ActionArgument()
    var
        A: Action;
    begin
        Error('Ran %1', OptionOrInteger(A));
    end;

    // A with statement: not measured
    [Test]
    procedure LocalNamedInAWith()
    var
        Row: Record "Neighbor OIO Row";
    begin
        Error('Ran %1', Row.InWith());
    end;

    procedure OptionOrInteger(P: Option C,D): Text
    begin
        exit('Option');
    end;

    procedure OptionOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    procedure BigIntegerOrChar(P: BigInteger): Text
    begin
        exit('BigInteger');
    end;

    procedure BigIntegerOrChar(P: Char): Text
    begin
        exit('Char');
    end;

    procedure SameMembersOrInteger(P: Option A,B): Text
    begin
        exit('Option');
    end;

    procedure SameMembersOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    procedure Crossing(P1: Option C,D; P2: Integer): Text
    begin
        exit('first');
    end;

    procedure Crossing(P1: Integer; P2: Option C,D): Text
    begin
        exit('second');
    end;
}

// Refused on main, so it stands last: a test after a refused one is flagged.
codeunit 95712 "Neighbor OIO Refused Before"
{
    Subtype = Test;

    [Test]
    procedure EnumVariable()
    var
        K: Enum "Neighbor OIO Kind";
    begin
        Check(OptionOrInteger(K), 'Integer');
    end;

    [Test]
    procedure EnumToItsInterfaceOrInteger()
    var
        K: Enum "Neighbor OIO Kind";
    begin
        Check(InterfaceOrInteger(K), 'Integer');
    end;

    procedure InterfaceOrInteger(P: Interface "Neighbor OIO Holder"): Text
    begin
        exit('Interface');
    end;

    procedure InterfaceOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    procedure OptionOrInteger(P: Option C,D): Text
    begin
        exit('Option');
    end;

    procedure OptionOrInteger(P: Integer): Text
    begin
        exit('Integer');
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('Ran %1, expected %2', Actual, Expected);
    end;
}
