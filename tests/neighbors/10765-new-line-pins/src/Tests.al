// The new line of a list that its table field inserted, then CurrPage.SaveRecord or CurrPage.Update in the control's OnValidate.
// Test names: page, code of the control (P, `case State.GetP()` in Pages.al), code of the table field (T), rows before (S) and steps.
// Steps: R reads, V, W, N, A, M SetValue, P Previous, X Next, F First, L Last, Q New, O OK, C Close, E Cancel. Expected values: BC 28.5.
codeunit 70100 "NX Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        State: Codeunit "NX State"; Lib: Codeunit "NX Lib"; R, Script: Text; ByOpen: Boolean;

    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S0_RVRO() begin GoPlain(0, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RVRO() begin GoPlain(0, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P0_T0_S0_RVRO() begin GoHost(0, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P1_T0_S0_RVRO() begin GoPlain(1, 0, 0, 'RVRO', 'open=new=set=[A/Set/]V[A/Set/V]O end= rows=G1:A/Set/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P1_T0_S1_RVRO() begin GoPlain(1, 0, 1, 'RVRO', 'open=new=set=[A/Set/]V[A/Set/V]O end= rows=G1:B////0/false;G1:A/Set/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P1_T0_S0_RVRO() begin GoHost(1, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A/Set/);AGR(A/Set/);AGCR(A/Set/);P.AGR(A/Set/);[A/Set/#Set//A]V[A/Set/V#Set//A]O end= rows=G1:A/Set/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S0_RVRO() begin GoPlain(2, 0, 0, 'RVRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]O end= rows=G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RVRO() begin GoPlain(2, 0, 1, 'RVRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]O end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P2_T0_S0_RVRO() begin GoHost(2, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A/Stamped/);AGR(A/Stamped/);AGCR(A/Stamped/);P.AGR(A/Stamped/);[A/Stamped/#Stamped//A]V[A/Stamped/V#Stamped//A]O end= rows=G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P3_T0_S0_RVRO() begin GoPlain(3, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P3_T0_S1_RVRO() begin GoPlain(3, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P3_T0_S0_RVRO() begin GoHost(3, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P4_T0_S0_RVRO() begin GoPlain(4, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P4_T0_S1_RVRO() begin GoPlain(4, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P4_T0_S0_RVRO() begin GoHost(4, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Added;Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P5_T0_S0_RVRO() begin GoPlain(5, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Changed;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P5_T0_S1_RVRO() begin GoPlain(5, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Changed;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P5_T0_S0_RVRO() begin GoHost(5, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Changed;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P6_T0_S0_RVRO() begin GoPlain(6, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P6_T0_S1_RVRO() begin GoPlain(6, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P6_T0_S0_RVRO() begin GoHost(6, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P7_T0_S0_RVRO() begin GoPlain(7, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P8_T0_S0_RVRO() begin GoPlain(8, 0, 0, 'RVRO', 'open=new=set=[A/Set/]V[A/Set/V]O end= rows=G1:A/Set/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P9_T0_S0_RVRO() begin GoPlain(9, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P9_T0_S1_RVRO() begin GoPlain(9, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P10_T0_S0_RVRO() begin GoPlain(10, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P11_T0_S0_RVRO() begin GoPlain(11, 0, 0, 'RVRO', 'open=new=set=[A//pv]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P11_T0_S1_RVRO() begin GoPlain(11, 0, 1, 'RVRO', 'open=new=set=[A//pv]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P11_T0_S0_RVRO() begin GoHost(11, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//pv);AGR(A//pv);AGCR(A//pv);P.AGR(A//pv);[A//pv#/pv/A]V[A//V#/pv/A]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P12_T0_S0_RVRO() begin GoPlain(12, 0, 0, 'RVRO', 'open=new=set=[A//sv]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P12_T0_S1_RVRO() begin GoPlain(12, 0, 1, 'RVRO', 'open=new=set=[A//sv]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P12_T0_S0_RVRO() begin GoHost(12, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//sv);AGR(A//sv);AGCR(A//sv);P.AGR(A//sv);[A//sv#/sv/A]V[A//V#/sv/A]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P13_T0_S0_RVRO() begin GoPlain(13, 0, 0, 'RVRO', 'open=new=set=[A/Set/sv]V[A/Set/V]O end= rows=G1:A/Set/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P13_T0_S1_RVRO() begin GoPlain(13, 0, 1, 'RVRO', 'open=new=set=[A/Set/sv]V[A/Set/V]O end= rows=G1:B////0/false;G1:A/Set/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P13_T0_S0_RVRO() begin GoHost(13, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A/Set/sv);AGR(A/Set/sv);AGCR(A/Set/sv);P.AGR(A/Set/sv);[A/Set/sv#Set/sv/A]V[A/Set/V#Set/sv/A]O end= rows=G1:A/Set/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P14_T0_S0_RVRO() begin GoPlain(14, 0, 0, 'RVRO', 'open=new=set=[A/S1/S2]V[A/S1/V]O end= rows=G1:A/S1/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P14_T0_S1_RVRO() begin GoPlain(14, 0, 1, 'RVRO', 'open=new=set=[A/S1/S2]V[A/S1/V]O end= rows=G1:B////0/false;G1:A/S1/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P14_T0_S0_RVRO() begin GoHost(14, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A/S1/S2);AGR(A/S1/S2);AGCR(A/S1/S2);P.AGR(A/S1/S2);[A/S1/S2#S1/S2/A]V[A/S1/V#S1/S2/A]O end= rows=G1:A/S1/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P15_T0_S0_RVRO() begin GoPlain(15, 0, 0, 'RVRO', 'open=new=set=[A/S1/]V[A/S1/V]O end= rows=G1:A/S1/V//0/false;|Added;Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P15_T0_S1_RVRO() begin GoPlain(15, 0, 1, 'RVRO', 'open=new=set=[A/S1/]V[A/S1/V]O end= rows=G1:B////0/false;G1:A/S1/V//0/false;|Added;Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P15_T0_S0_RVRO() begin GoHost(15, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A/S1/);AGR(A/S1/);AGCR(A/S1/);P.AGR(A/S1/);[A/S1/#S1//A]V[A/S1/V#S1//A]O end= rows=G1:A/S1/V//0/false;|Added;Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P16_T0_S0_RVRO() begin GoPlain(16, 0, 0, 'RVRO', 'open=new=set=[A/ByRef/]V[A/ByRef/V]O end= rows=G1:A/ByRef/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P16_T0_S1_RVRO() begin GoPlain(16, 0, 1, 'RVRO', 'open=new=set=[A/ByRef/]V[A/ByRef/V]O end= rows=G1:B////0/false;G1:A/ByRef/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P16_T0_S0_RVRO() begin GoHost(16, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A/ByRef/);AGR(A/ByRef/);AGCR(A/ByRef/);P.AGR(A/ByRef/);[A/ByRef/#ByRef//A]V[A/ByRef/V#ByRef//A]O end= rows=G1:A/ByRef/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P17_T0_S0_RVRO() begin GoPlain(17, 0, 0, 'RVRO', 'open=new=set=[A/Chk/]V[A/Chk/V]O end= rows=G1:A/Chk/V/x/0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P17_T0_S1_RVRO() begin GoPlain(17, 0, 1, 'RVRO', 'open=new=set=[A/Chk/]V[A/Chk/V]O end= rows=G1:B////0/false;G1:A/Chk/V/x/0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P17_T0_S0_RVRO() begin GoHost(17, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A/Chk/);AGR(A/Chk/);AGCR(A/Chk/);P.AGR(A/Chk/);[A/Chk/#Chk//A]V[A/Chk/V#Chk//A]O end= rows=G1:A/Chk/V/x/0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P18_T0_S0_RVRO() begin GoPlain(18, 0, 0, 'RVRO', 'open=new=set=[A/Late/]V[A/Late/V]O end= rows=G1:A/Late/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P18_T0_S1_RVRO() begin GoPlain(18, 0, 1, 'RVRO', 'open=new=set=[A/Late/]V[A/Late/V]O end= rows=G1:B////0/false;G1:A/Late/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P19_T0_S0_RVRO() begin GoPlain(19, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P19_T0_S1_RVRO() begin GoPlain(19, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P20_T0_S0_RVRO() begin GoPlain(20, 0, 0, 'RVRO', 'open=new=set=[Other//]V[Other//V]O end= rows=G1:Other//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P20_T0_S1_RVRO() begin GoPlain(20, 0, 1, 'RVRO', 'open=new=set=[Other//]V[Other//V]O end= rows=G1:B////0/false;G1:Other//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P20_T0_S0_RVRO() begin GoHost(20, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(Other//);AGR(Other//);AGCR(Other//);P.AGR(Other//);[Other//#//Other]V[Other//V#//Other]O end= rows=G1:Other//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P21_T0_S0_RVRO() begin GoPlain(21, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//2.5/true;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P21_T0_S1_RVRO() begin GoPlain(21, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//2.5/true;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P21_T0_S0_RVRO() begin GoHost(21, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//2.5/true;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P22_T0_S0_RVRO() begin GoPlain(22, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P22_T0_S1_RVRO() begin GoPlain(22, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P22_T0_S0_RVRO() begin GoHost(22, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P23_T0_S0_RVRO() begin GoPlain(23, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P23_T0_S1_RVRO() begin GoPlain(23, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P23_T0_S0_RVRO() begin GoHost(23, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P25_T0_S0_RVRO() begin GoPlain(25, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P25_T0_S1_RVRO() begin GoPlain(25, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P25_T0_S0_RVRO() begin GoHost(25, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P26_T0_S0_RVRO() begin GoPlain(26, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P26_T0_S1_RVRO() begin GoPlain(26, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P26_T0_S0_RVRO() begin GoHost(26, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P27_T0_S0_RVRO() begin GoPlain(27, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P27_T0_S1_RVRO() begin GoPlain(27, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P27_T0_S0_RVRO() begin GoHost(27, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P28_T0_S0_RVRO() begin GoPlain(28, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Changed;Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P28_T0_S1_RVRO() begin GoPlain(28, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Changed;Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P28_T0_S0_RVRO() begin GoHost(28, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Changed;Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P29_T0_S0_RVRO() begin GoPlain(29, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P29_T0_S1_RVRO() begin GoPlain(29, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P29_T0_S0_RVRO() begin GoHost(29, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P30_T0_S0_RVRO() begin GoPlain(30, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P30_T0_S1_RVRO() begin GoPlain(30, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P30_T0_S0_RVRO() begin GoHost(30, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P31_T0_S0_RVRO() begin GoHost(31, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Added;Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P32_T0_S0_RVRO() begin GoHost(32, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=P.AGR(A//);[A//#//A]V[A//V#//A]O end= rows=G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P33_T0_S0_RVRO() begin GoHost(33, 0, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=P.AGR(A//);[A/Late/#//A]V[A/Late/V#//A]O end= rows=G1:A/Late/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P34_T0_S0_RVRO() begin GoPlain(34, 0, 0, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:A//V//0/false;|Added;Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P34_T0_S1_RVRO() begin GoPlain(34, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T4_S0_RVRO() begin GoPlain(0, 4, 0, 'RVRO', 'open=new=set=[A/ByTable/]V[A/ByTable/V]O end= rows=G1:A/ByTable/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T4_S1_RVRO() begin GoPlain(0, 4, 1, 'RVRO', 'open=new=set=[A/ByTable/]V[A/ByTable/V]O end= rows=G1:B////0/false;G1:A/ByTable/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P1_T4_S0_RVRO() begin GoPlain(1, 4, 0, 'RVRO', 'open=new=set=[A/Set/]V[A/Set/V]O end= rows=G1:A/Set/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P1_T4_S1_RVRO() begin GoPlain(1, 4, 1, 'RVRO', 'open=new=set=[A/Set/]V[A/Set/V]O end= rows=G1:B////0/false;G1:A/Set/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T4_S0_RVRO() begin GoPlain(2, 4, 0, 'RVRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]O end= rows=G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T4_S1_RVRO() begin GoPlain(2, 4, 1, 'RVRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]O end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P7_T4_S0_RVRO() begin GoPlain(7, 4, 0, 'RVRO', 'open=new=set=[A/ByTable/]V[A/ByTable/V]O end= rows=G1:A/ByTable/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P8_T4_S0_RVRO() begin GoPlain(8, 4, 0, 'RVRO', 'open=new=set=[A/Set/]V[A/Set/V]O end= rows=G1:A/Set/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P0_T4_S0_RVRO() begin GoHost(0, 4, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A/ByTable/);AGR(A/ByTable/);AGCR(A/ByTable/);P.AGR(A/ByTable/);[A/ByTable/#ByTable//A]V[A/ByTable/V#ByTable//A]O end= rows=G1:A/ByTable/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P0_T4_S1_RVRO() begin GoHost(0, 4, 1, 'RVRO', 'open=AGR(B//);AGR(B//);AGCR(B//);P.AGR(B//);new=AGCR(//);set=AGR(A/ByTable/);AGR(B//);AGR(A/ByTable/);AGR(A/ByTable/);AGCR(A/ByTable/);P.AGR(A/ByTable/);[A/ByTable/#ByTable//A]V[A/ByTable/V#ByTable//A]O end= rows=G1:B////0/false;G1:A/ByTable/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P2_T4_S0_RVRO() begin GoHost(2, 4, 0, 'RVRO', 'open=AGCR(//);AGCR(//);new=AGCR(//);set=AGR(A/Stamped/);AGR(A/Stamped/);AGCR(A/Stamped/);P.AGR(A/Stamped/);[A/Stamped/#Stamped//A]V[A/Stamped/V#Stamped//A]O end= rows=G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P2_T4_S1_RVRO() begin GoHost(2, 4, 1, 'RVRO', 'open=AGR(B//);AGR(B//);AGCR(B//);P.AGR(B//);new=AGCR(//);set=AGR(A/Stamped/);AGR(B//);AGR(A/Stamped/);AGR(A/Stamped/);AGCR(A/Stamped/);P.AGR(A/Stamped/);[A/Stamped/#Stamped//A]V[A/Stamped/V#Stamped//A]O end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RO() begin GoPlain(0, 0, 1, 'RO', 'open=new=set=[A//]O end= rows=G1:B////0/false;G1:A////0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RO() begin GoPlain(2, 0, 1, 'RO', 'open=new=set=[A/Stamped/]O end= rows=G1:B////0/false;G1:A/Stamped///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RO() begin GoRSave(0, 0, 1, 'RO', 'open=new=set=[A/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RO() begin GoRSave(0, 0, 2, 'RO', 'open=new=set=[A/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RO() begin GoRTrue(0, 0, 1, 'RO', 'open=new=set=[A/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RO() begin GoRTrue(0, 0, 2, 'RO', 'open=new=set=[A/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RVRPRO() begin GoPlain(0, 0, 1, 'RVRPRO', 'open=new=set=[A//]V[A//V]Ptrue[B//]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RVRPRO() begin GoPlain(2, 0, 1, 'RVRPRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]Ptrue[B//]O end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RVRPRO() begin GoRSave(0, 0, 1, 'RVRPRO', 'open=new=set=[A/]V[A/V]Ptrue[B/]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RVRPRO() begin GoRSave(0, 0, 2, 'RVRPRO', 'open=new=set=[A/]V[A/V]Ptrue[B/bv]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RVRPRO() begin GoRTrue(0, 0, 1, 'RVRPRO', 'open=new=set=[A/]V[A/V]Ptrue[B/]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RVRPRO() begin GoRTrue(0, 0, 2, 'RVRPRO', 'open=new=set=[A/]V[A/V]Ptrue[B/bv]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RHost_P0_T0_S1_RVRPRO() begin GoRHost(0, 0, 1, 'RVRPRO', 'open=new=set=[A/#A]V[A/V#A]Ptrue[B/#B]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RHost_P0_T0_S2_RVRPRO() begin GoRHost(0, 0, 2, 'RVRPRO', 'open=new=set=[A/#A]V[A/V#A]Ptrue[B/bv#B]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RVRXRO() begin GoPlain(0, 0, 1, 'RVRXRO', 'open=new=set=[A//]V[A//V]Xtrue[//]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RVRXRO() begin GoPlain(2, 0, 1, 'RVRXRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]Xtrue[//]O end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RVRXRO() begin GoRSave(0, 0, 1, 'RVRXRO', 'open=new=set=[A/]V[A/V]Xtrue[/]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RVRXRO() begin GoRSave(0, 0, 2, 'RVRXRO', 'open=new=set=[A/]V[A/V]Xtrue[/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RVRXRO() begin GoRTrue(0, 0, 1, 'RVRXRO', 'open=new=set=[A/]V[A/V]Xtrue[/]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RVRXRO() begin GoRTrue(0, 0, 2, 'RVRXRO', 'open=new=set=[A/]V[A/V]Xtrue[/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RPRO() begin GoPlain(0, 0, 1, 'RPRO', 'open=new=set=[A//]Ptrue[B//]O end= rows=G1:B////0/false;G1:A////0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RPRO() begin GoPlain(2, 0, 1, 'RPRO', 'open=new=set=[A/Stamped/]Ptrue[B//]O end= rows=G1:B////0/false;G1:A/Stamped///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RPRO() begin GoRSave(0, 0, 1, 'RPRO', 'open=new=set=[A/]Ptrue[B/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RPRO() begin GoRSave(0, 0, 2, 'RPRO', 'open=new=set=[A/]Ptrue[B/bv]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RPRO() begin GoRTrue(0, 0, 1, 'RPRO', 'open=new=set=[A/]Ptrue[B/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RPRO() begin GoRTrue(0, 0, 2, 'RPRO', 'open=new=set=[A/]Ptrue[B/bv]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RXRO() begin GoPlain(0, 0, 1, 'RXRO', 'open=new=set=[A//]Xtrue[//]O end= rows=G1:B////0/false;G1:A////0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RXRO() begin GoPlain(2, 0, 1, 'RXRO', 'open=new=set=[A/Stamped/]Xtrue[//]O end= rows=G1:B////0/false;G1:A/Stamped///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RXRO() begin GoRSave(0, 0, 1, 'RXRO', 'open=new=set=[A/]Xtrue[/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RXRO() begin GoRSave(0, 0, 2, 'RXRO', 'open=new=set=[A/]Xtrue[/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RXRO() begin GoRTrue(0, 0, 1, 'RXRO', 'open=new=set=[A/]Xtrue[/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RXRO() begin GoRTrue(0, 0, 2, 'RXRO', 'open=new=set=[A/]Xtrue[/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RFRO() begin GoPlain(0, 0, 1, 'RFRO', 'open=new=set=[A//]Ftrue[B//]O end= rows=G1:B////0/false;G1:A////0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RFRO() begin GoPlain(2, 0, 1, 'RFRO', 'open=new=set=[A/Stamped/]Ftrue[B//]O end= rows=G1:B////0/false;G1:A/Stamped///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RFRO() begin GoRSave(0, 0, 1, 'RFRO', 'open=new=set=[A/]Ftrue[B/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RFRO() begin GoRSave(0, 0, 2, 'RFRO', 'open=new=set=[A/]Ftrue[B/bv]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RFRO() begin GoRTrue(0, 0, 1, 'RFRO', 'open=new=set=[A/]Ftrue[B/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RFRO() begin GoRTrue(0, 0, 2, 'RFRO', 'open=new=set=[A/]Ftrue[B/bv]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RLRO() begin GoPlain(0, 0, 1, 'RLRO', 'open=new=set=[A//]Ltrue[A//]O end= rows=G1:B////0/false;G1:A////0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RLRO() begin GoPlain(2, 0, 1, 'RLRO', 'open=new=set=[A/Stamped/]Ltrue[A/Stamped/]O end= rows=G1:B////0/false;G1:A/Stamped///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RLRO() begin GoRSave(0, 0, 1, 'RLRO', 'open=new=set=[A/]Ltrue[A/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RLRO() begin GoRSave(0, 0, 2, 'RLRO', 'open=new=set=[A/]Ltrue[A/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RLRO() begin GoRTrue(0, 0, 1, 'RLRO', 'open=new=set=[A/]Ltrue[A/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RLRO() begin GoRTrue(0, 0, 2, 'RLRO', 'open=new=set=[A/]Ltrue[A/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RVRVRO() begin GoPlain(0, 0, 1, 'RVRVRO', 'open=new=set=[A//]V[A//V]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RVRVRO() begin GoPlain(2, 0, 1, 'RVRVRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]V[A/Stamped/V]O end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RVRVRO() begin GoRSave(0, 0, 1, 'RVRVRO', 'open=new=set=[A/]V[A/V]V[A/V]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RVRVRO() begin GoRSave(0, 0, 2, 'RVRVRO', 'open=new=set=[A/]V[A/V]V[A/V]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RVRVRO() begin GoRTrue(0, 0, 1, 'RVRVRO', 'open=new=set=[A/]V[A/V]V[A/V]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RVRVRO() begin GoRTrue(0, 0, 2, 'RVRVRO', 'open=new=set=[A/]V[A/V]V[A/V]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RVRWRO() begin GoPlain(0, 0, 1, 'RVRWRO', 'open=new=set=[A//]V[A//V]W[A//W]O end= rows=G1:B////0/false;G1:A//W//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RVRWRO() begin GoPlain(2, 0, 1, 'RVRWRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]W[A/Stamped/W]O end= rows=G1:B////0/false;G1:A/Stamped/W//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RVRWRO() begin GoRSave(0, 0, 1, 'RVRWRO', 'open=new=set=[A/]V[A/V]W[A/W]O end= rows=G1:B/;G1:A/W;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RVRWRO() begin GoRSave(0, 0, 2, 'RVRWRO', 'open=new=set=[A/]V[A/V]W[A/W]O end= rows=G0:Z/zv;G1:B/bv;G1:A/W;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RVRWRO() begin GoRTrue(0, 0, 1, 'RVRWRO', 'open=new=set=[A/]V[A/V]W[A/W]O end= rows=G1:B/;G1:A/W;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RVRWRO() begin GoRTrue(0, 0, 2, 'RVRWRO', 'open=new=set=[A/]V[A/V]W[A/W]O end= rows=G0:Z/zv;G1:B/bv;G1:A/W;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RNRO() begin GoPlain(0, 0, 1, 'RNRO', 'open=new=set=[A//][A/n/]O end= rows=G1:B////0/false;G1:A/n///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RNRO() begin GoPlain(2, 0, 1, 'RNRO', 'open=new=set=[A/Stamped/][A/n/]O end= rows=G1:B////0/false;G1:A/n///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P0_T0_S1_RNRO() begin GoHost(0, 0, 1, 'RNRO', 'open=AGR(B//);AGR(B//);AGCR(B//);P.AGR(B//);new=AGCR(//);set=AGR(A//);AGR(B//);AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);[A//#//A][A/n/#//A]O end= rows=G1:B////0/false;G1:A/n///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P2_T0_S1_RNRO() begin GoHost(2, 0, 1, 'RNRO', 'open=AGR(B//);AGR(B//);AGCR(B//);P.AGR(B//);new=AGCR(//);set=AGR(A/Stamped/);AGR(B//);AGR(A/Stamped/);AGR(A/Stamped/);AGCR(A/Stamped/);P.AGR(A/Stamped/);[A/Stamped/#Stamped//A][A/n/#Stamped//A]O end= rows=G1:B////0/false;G1:A/n///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RNRO() begin GoRSave(0, 0, 1, 'RNRO', 'open=new=set=[A/][A/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RNRO() begin GoRSave(0, 0, 2, 'RNRO', 'open=new=set=[A/][A/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RNRO() begin GoRTrue(0, 0, 1, 'RNRO', 'open=new=set=[A/][A/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RNRO() begin GoRTrue(0, 0, 2, 'RNRO', 'open=new=set=[A/][A/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RNRVRO() begin GoPlain(0, 0, 1, 'RNRVRO', 'open=new=set=[A//][A/n/]V[A/n/V]O end= rows=G1:B////0/false;G1:A/n/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RNRVRO() begin GoPlain(2, 0, 1, 'RNRVRO', 'open=new=set=[A/Stamped/][A/n/]V[A/n/V]O end= rows=G1:B////0/false;G1:A/n/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RNRVRO() begin GoRSave(0, 0, 1, 'RNRVRO', 'open=new=set=[A/][A/]V[A/V]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RNRVRO() begin GoRSave(0, 0, 2, 'RNRVRO', 'open=new=set=[A/][A/]V[A/V]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RNRVRO() begin GoRTrue(0, 0, 1, 'RNRVRO', 'open=new=set=[A/][A/]V[A/V]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RNRVRO() begin GoRTrue(0, 0, 2, 'RNRVRO', 'open=new=set=[A/][A/]V[A/V]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RHost_P0_T0_S1_RNRVRO() begin GoRHost(0, 0, 1, 'RNRVRO', 'open=new=set=[A/#A][A/#A]V[A/V#A]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RHost_P0_T0_S2_RNRVRO() begin GoRHost(0, 0, 2, 'RNRVRO', 'open=new=set=[A/#A][A/#A]V[A/V#A]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RARO() begin GoPlain(0, 0, 1, 'RARO', 'open=new=set=[A//]A[C//]O end= rows=G1:B////0/false;G1:C////0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RARO() begin GoPlain(2, 0, 1, 'RARO', 'open=new=set=[A/Stamped/]A[C/Stamped/]O end= rows=G1:B////0/false;G1:C/Stamped///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RARO() begin GoRSave(0, 0, 1, 'RARO', 'open=new=set=[A/]A[C/]O end= rows=G1:B/;G1:C/;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RARO() begin GoRSave(0, 0, 2, 'RARO', 'open=new=set=[A/]A[C/]O end= rows=G0:Z/zv;G1:B/bv;G1:C/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RARO() begin GoRTrue(0, 0, 1, 'RARO', 'open=new=set=[A/]A[C/]O end= rows=G1:B/;G1:C/;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RARO() begin GoRTrue(0, 0, 2, 'RARO', 'open=new=set=[A/]A[C/]O end= rows=G0:Z/zv;G1:B/bv;G1:C/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RVRARO() begin GoPlain(0, 0, 1, 'RVRARO', 'open=new=set=[A//]V[A//V]A[C//V]O end= rows=G1:B////0/false;G1:C//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RVRARO() begin GoPlain(2, 0, 1, 'RVRARO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]A[C/Stamped/V]O end= rows=G1:B////0/false;G1:C/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RVRARO() begin GoRSave(0, 0, 1, 'RVRARO', 'open=new=set=[A/]V[A/V]A[C/V]O end= rows=G1:B/;G1:C/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RVRARO() begin GoRSave(0, 0, 2, 'RVRARO', 'open=new=set=[A/]V[A/V]A[C/V]O end= rows=G0:Z/zv;G1:B/bv;G1:C/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RVRARO() begin GoRTrue(0, 0, 1, 'RVRARO', 'open=new=set=[A/]V[A/V]A[C/V]O end= rows=G1:B/;G1:C/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RVRARO() begin GoRTrue(0, 0, 2, 'RVRARO', 'open=new=set=[A/]V[A/V]A[C/V]O end= rows=G0:Z/zv;G1:B/bv;G1:C/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RQRO() begin GoPlain(0, 0, 1, 'RQRO', 'open=new=set=[A//]Q[//]O end= rows=G1:B////0/false;G1:A////0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RQRO() begin GoPlain(2, 0, 1, 'RQRO', 'open=new=set=[A/Stamped/]Q[//]O end= rows=G1:B////0/false;G1:A/Stamped///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RQRO() begin GoRSave(0, 0, 1, 'RQRO', 'open=new=set=[A/]Q[/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RQRO() begin GoRSave(0, 0, 2, 'RQRO', 'open=new=set=[A/]Q[/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RQRO() begin GoRTrue(0, 0, 1, 'RQRO', 'open=new=set=[A/]Q[/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RQRO() begin GoRTrue(0, 0, 2, 'RQRO', 'open=new=set=[A/]Q[/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RVRFRLRO() begin GoPlain(0, 0, 1, 'RVRFRLRO', 'open=new=set=[A//]V[A//V]Ftrue[B//]Ltrue[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RVRFRLRO() begin GoPlain(2, 0, 1, 'RVRFRLRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]Ftrue[B//]Ltrue[A/Stamped/V]O end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RVRFRLRO() begin GoRSave(0, 0, 1, 'RVRFRLRO', 'open=new=set=[A/]V[A/V]Ftrue[B/]Ltrue[A/V]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RVRFRLRO() begin GoRSave(0, 0, 2, 'RVRFRLRO', 'open=new=set=[A/]V[A/V]Ftrue[B/bv]Ltrue[A/V]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RVRFRLRO() begin GoRTrue(0, 0, 1, 'RVRFRLRO', 'open=new=set=[A/]V[A/V]Ftrue[B/]Ltrue[A/V]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RVRFRLRO() begin GoRTrue(0, 0, 2, 'RVRFRLRO', 'open=new=set=[A/]V[A/V]Ftrue[B/bv]Ltrue[A/V]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_VO() begin GoPlain(0, 0, 1, 'VO', 'open=new=set=VO end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_VO() begin GoPlain(2, 0, 1, 'VO', 'open=new=set=VO end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P0_T0_S1_VO() begin GoHost(0, 0, 1, 'VO', 'open=AGR(B//);AGR(B//);AGCR(B//);P.AGR(B//);new=AGCR(//);set=AGR(A//);AGR(B//);AGR(A//);AGR(A//);AGCR(A//);P.AGR(A//);VO end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Host_P2_T0_S1_VO() begin GoHost(2, 0, 1, 'VO', 'open=AGR(B//);AGR(B//);AGCR(B//);P.AGR(B//);new=AGCR(//);set=AGR(A/Stamped/);AGR(B//);AGR(A/Stamped/);AGR(A/Stamped/);AGCR(A/Stamped/);P.AGR(A/Stamped/);VO end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_VO() begin GoRSave(0, 0, 1, 'VO', 'open=new=set=VO end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_VO() begin GoRSave(0, 0, 2, 'VO', 'open=new=set=VO end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_VO() begin GoRTrue(0, 0, 1, 'VO', 'open=new=set=VO end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_VO() begin GoRTrue(0, 0, 2, 'VO', 'open=new=set=VO end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RHost_P0_T0_S1_VO() begin GoRHost(0, 0, 1, 'VO', 'open=new=set=VO end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RHost_P0_T0_S2_VO() begin GoRHost(0, 0, 2, 'VO', 'open=new=set=VO end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_O() begin GoPlain(0, 0, 1, 'O', 'open=new=set=O end= rows=G1:B////0/false;G1:A////0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_O() begin GoPlain(2, 0, 1, 'O', 'open=new=set=O end= rows=G1:B////0/false;G1:A/Stamped///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_O() begin GoRSave(0, 0, 1, 'O', 'open=new=set=O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_O() begin GoRSave(0, 0, 2, 'O', 'open=new=set=O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_O() begin GoRTrue(0, 0, 1, 'O', 'open=new=set=O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_O() begin GoRTrue(0, 0, 2, 'O', 'open=new=set=O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_R() begin GoPlain(0, 0, 1, 'R', 'open=new=set=[A//] end= rows=G1:B////0/false;G1:A////0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_R() begin GoPlain(2, 0, 1, 'R', 'open=new=set=[A/Stamped/] end= rows=G1:B////0/false;G1:A/Stamped///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_R() begin GoRSave(0, 0, 1, 'R', 'open=new=set=[A/] end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_R() begin GoRSave(0, 0, 2, 'R', 'open=new=set=[A/] end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_R() begin GoRTrue(0, 0, 1, 'R', 'open=new=set=[A/] end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_R() begin GoRTrue(0, 0, 2, 'R', 'open=new=set=[A/] end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RV() begin GoPlain(0, 0, 1, 'RV', 'open=new=set=[A//]V end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RV() begin GoPlain(2, 0, 1, 'RV', 'open=new=set=[A/Stamped/]V end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RV() begin GoRSave(0, 0, 1, 'RV', 'open=new=set=[A/]V end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RV() begin GoRSave(0, 0, 2, 'RV', 'open=new=set=[A/]V end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RV() begin GoRTrue(0, 0, 1, 'RV', 'open=new=set=[A/]V end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RV() begin GoRTrue(0, 0, 2, 'RV', 'open=new=set=[A/]V end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RVRPRWRO() begin GoPlain(0, 0, 1, 'RVRPRWRO', 'open=new=set=[A//]V[A//V]Ptrue[B//]W[B//W]O end= rows=G1:B//W//0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RVRPRWRO() begin GoPlain(2, 0, 1, 'RVRPRWRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]Ptrue[B//]W[B//W]O end= rows=G1:B//W//0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RVRPRWRO() begin GoRSave(0, 0, 1, 'RVRPRWRO', 'open=new=set=[A/]V[A/V]Ptrue[B/]W[B/W]O end= rows=G1:B/W;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RVRPRWRO() begin GoRSave(0, 0, 2, 'RVRPRWRO', 'open=new=set=[A/]V[A/V]Ptrue[B/bv]W[B/W]O end= rows=G0:Z/zv;G1:B/W;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RVRPRWRO() begin GoRTrue(0, 0, 1, 'RVRPRWRO', 'open=new=set=[A/]V[A/V]Ptrue[B/]W[B/W]O end= rows=G1:B/W;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RVRPRWRO() begin GoRTrue(0, 0, 2, 'RVRPRWRO', 'open=new=set=[A/]V[A/V]Ptrue[B/bv]W[B/W]O end= rows=G0:Z/zv;G1:B/W;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RHost_P0_T0_S1_RVRPRWRO() begin GoRHost(0, 0, 1, 'RVRPRWRO', 'open=new=set=[A/#A]V[A/V#A]Ptrue[B/#B]W[B/W#B]O end= rows=G1:B/W;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RHost_P0_T0_S2_RVRPRWRO() begin GoRHost(0, 0, 2, 'RVRPRWRO', 'open=new=set=[A/#A]V[A/V#A]Ptrue[B/bv#B]W[B/W#B]O end= rows=G0:Z/zv;G1:B/W;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RVRPRXRO() begin GoPlain(0, 0, 1, 'RVRPRXRO', 'open=new=set=[A//]V[A//V]Ptrue[B//]Xtrue[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RVRPRXRO() begin GoPlain(2, 0, 1, 'RVRPRXRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]Ptrue[B//]Xtrue[A/Stamped/V]O end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RVRPRXRO() begin GoRSave(0, 0, 1, 'RVRPRXRO', 'open=new=set=[A/]V[A/V]Ptrue[B/]Xtrue[A/V]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RVRPRXRO() begin GoRSave(0, 0, 2, 'RVRPRXRO', 'open=new=set=[A/]V[A/V]Ptrue[B/bv]Xtrue[A/V]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RVRPRXRO() begin GoRTrue(0, 0, 1, 'RVRPRXRO', 'open=new=set=[A/]V[A/V]Ptrue[B/]Xtrue[A/V]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RVRPRXRO() begin GoRTrue(0, 0, 2, 'RVRPRXRO', 'open=new=set=[A/]V[A/V]Ptrue[B/bv]Xtrue[A/V]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RPRXRO() begin GoPlain(0, 0, 1, 'RPRXRO', 'open=new=set=[A//]Ptrue[B//]Xtrue[A//]O end= rows=G1:B////0/false;G1:A////0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RPRXRO() begin GoPlain(2, 0, 1, 'RPRXRO', 'open=new=set=[A/Stamped/]Ptrue[B//]Xtrue[A/Stamped/]O end= rows=G1:B////0/false;G1:A/Stamped///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RPRXRO() begin GoRSave(0, 0, 1, 'RPRXRO', 'open=new=set=[A/]Ptrue[B/]Xtrue[A/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RPRXRO() begin GoRSave(0, 0, 2, 'RPRXRO', 'open=new=set=[A/]Ptrue[B/bv]Xtrue[A/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RPRXRO() begin GoRTrue(0, 0, 1, 'RPRXRO', 'open=new=set=[A/]Ptrue[B/]Xtrue[A/]O end= rows=G1:B/;G1:A/;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RPRXRO() begin GoRTrue(0, 0, 2, 'RPRXRO', 'open=new=set=[A/]Ptrue[B/bv]Xtrue[A/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RARVRO() begin GoPlain(0, 0, 1, 'RARVRO', 'open=new=set=[A//]A[C//]V[C//V]O end= rows=G1:B////0/false;G1:C//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RARVRO() begin GoPlain(2, 0, 1, 'RARVRO', 'open=new=set=[A/Stamped/]A[C/Stamped/]V[C/Stamped/V]O end= rows=G1:B////0/false;G1:C/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RARVRO() begin GoRSave(0, 0, 1, 'RARVRO', 'open=new=set=[A/]A[C/]V[C/V]O end= rows=G1:B/;G1:C/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RARVRO() begin GoRSave(0, 0, 2, 'RARVRO', 'open=new=set=[A/]A[C/]V[C/V]O end= rows=G0:Z/zv;G1:B/bv;G1:C/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RARVRO() begin GoRTrue(0, 0, 1, 'RARVRO', 'open=new=set=[A/]A[C/]V[C/V]O end= rows=G1:B/;G1:C/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RARVRO() begin GoRTrue(0, 0, 2, 'RARVRO', 'open=new=set=[A/]A[C/]V[C/V]O end= rows=G0:Z/zv;G1:B/bv;G1:C/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RVRNRARO() begin GoPlain(0, 0, 1, 'RVRNRARO', 'open=new=set=[A//]V[A//V][A/n/V]A[C/n/V]O end= rows=G1:B////0/false;G1:C/n/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RVRNRARO() begin GoPlain(2, 0, 1, 'RVRNRARO', 'open=new=set=[A/Stamped/]V[A/Stamped/V][A/n/V]A[C/Stamped/V]O end= rows=G1:B////0/false;G1:C/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RVRNRARO() begin GoRSave(0, 0, 1, 'RVRNRARO', 'open=new=set=[A/]V[A/V][A/V]A[C/V]O end= rows=G1:B/;G1:C/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RVRNRARO() begin GoRSave(0, 0, 2, 'RVRNRARO', 'open=new=set=[A/]V[A/V][A/V]A[C/V]O end= rows=G0:Z/zv;G1:B/bv;G1:C/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RVRNRARO() begin GoRTrue(0, 0, 1, 'RVRNRARO', 'open=new=set=[A/]V[A/V][A/V]A[C/V]O end= rows=G1:B/;G1:C/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RVRNRARO() begin GoRTrue(0, 0, 2, 'RVRNRARO', 'open=new=set=[A/]V[A/V][A/V]A[C/V]O end= rows=G0:Z/zv;G1:B/bv;G1:C/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RVRQRO() begin GoPlain(0, 0, 1, 'RVRQRO', 'open=new=set=[A//]V[A//V]Q[//]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RVRQRO() begin GoPlain(2, 0, 1, 'RVRQRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]Q[//]O end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RVRQRO() begin GoRSave(0, 0, 1, 'RVRQRO', 'open=new=set=[A/]V[A/V]Q[/]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RVRQRO() begin GoRSave(0, 0, 2, 'RVRQRO', 'open=new=set=[A/]V[A/V]Q[/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RVRQRO() begin GoRTrue(0, 0, 1, 'RVRQRO', 'open=new=set=[A/]V[A/V]Q[/]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RVRQRO() begin GoRTrue(0, 0, 2, 'RVRQRO', 'open=new=set=[A/]V[A/V]Q[/]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P0_T0_S1_RPRVRO() begin GoPlain(0, 0, 1, 'RPRVRO', 'open=new=set=[A//]Ptrue[B//]V[B//V]O end= rows=G1:B//V//0/false;G1:A////0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P2_T0_S1_RPRVRO() begin GoPlain(2, 0, 1, 'RPRVRO', 'open=new=set=[A/Stamped/]Ptrue[B//]V[B//V]O end= rows=G1:B//V//0/false;G1:A/Stamped///0/false;|Added;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RPRVRO() begin GoRSave(0, 0, 1, 'RPRVRO', 'open=new=set=[A/]Ptrue[B/]V[B/V]O end= rows=G1:B/V;G1:A/;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RPRVRO() begin GoRSave(0, 0, 2, 'RPRVRO', 'open=new=set=[A/]Ptrue[B/bv]V[B/V]O end= rows=G0:Z/zv;G1:B/V;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RPRVRO() begin GoRTrue(0, 0, 1, 'RPRVRO', 'open=new=set=[A/]Ptrue[B/]V[B/V]O end= rows=G1:B/V;G1:A/;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RPRVRO() begin GoRTrue(0, 0, 2, 'RPRVRO', 'open=new=set=[A/]Ptrue[B/bv]V[B/V]O end= rows=G0:Z/zv;G1:B/V;G1:A/;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S1_RVRO() begin GoRSave(0, 0, 1, 'RVRO', 'open=new=set=[A/]V[A/V]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRSave')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RSave_P0_T0_S2_RVRO() begin GoRSave(0, 0, 2, 'RVRO', 'open=new=set=[A/]V[A/V]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S1_RVRO() begin GoRTrue(0, 0, 1, 'RVRO', 'open=new=set=[A/]V[A/V]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRTrue')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RTrue_P0_T0_S2_RVRO() begin GoRTrue(0, 0, 2, 'RVRO', 'open=new=set=[A/]V[A/V]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HRHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RHost_P0_T0_S1_RVRO() begin GoRHost(0, 0, 1, 'RVRO', 'open=new=set=[A/#A]V[A/V#A]O end= rows=G1:B/;G1:A/V;'); end;
    [Test] [HandlerFunctions('HRHost')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure RHost_P0_T0_S2_RVRO() begin GoRHost(0, 0, 2, 'RVRO', 'open=new=set=[A/#A]V[A/V#A]O end= rows=G0:Z/zv;G1:B/bv;G1:A/V;G2:Y/yv;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P7_T0_S1_RVRO() begin GoPlain(7, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P8_T0_S1_RVRO() begin GoPlain(8, 0, 1, 'RVRO', 'open=new=set=[A/Set/]V[A/Set/V]O end= rows=G1:B////0/false;G1:A/Set/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P10_T0_S1_RVRO() begin GoPlain(10, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P24_T0_S1_RVRO() begin GoPlain(24, 0, 1, 'RVRO', 'open=new=set=[A/Stamped/]V[A/Stamped/V]O end= rows=G1:B////0/false;G1:A/Stamped/V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P31_T0_S1_RVRO() begin GoPlain(31, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P32_T0_S1_RVRO() begin GoPlain(32, 0, 1, 'RVRO', 'open=new=set=[A//]V[A//V]O end= rows=G1:B////0/false;G1:A//V//0/false;|Added;'); end;
    [Test] [HandlerFunctions('HPlain')] [TransactionModel(TransactionModel::AutoCommit)]
    procedure Plain_P33_T0_S1_RVRO() begin GoPlain(33, 0, 1, 'RVRO', 'open=new=set=[A/Late/]V[A/Late/V]O end= rows=G1:B////0/false;G1:A/Late/V//0/false;|Added;'); end;

    local procedure GoHost(P: Integer; T: Integer; S: Integer; NewScript: Text; Expected: Text)
    var
        Line: Record "NX Line";
    begin
        R := ''; Script := NewScript; Lib.Fill(S); State.Set(P, T, 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"NX Host", Line);
        R := R + ' end=' + State.Take() + ' rows=' + Lib.Rows();
        if DelChr(R, '=', ' ') <> DelChr(Expected, '=', ' ') then Error('expected %1, shown %2', Expected, R);
    end;

    local procedure GoPlain(P: Integer; T: Integer; S: Integer; NewScript: Text; Expected: Text)
    var
        Line: Record "NX Line";
    begin
        R := ''; Script := NewScript; Lib.Fill(S); State.Set(P, T, 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"NX Plain", Line);
        R := R + ' end=' + State.Take() + ' rows=' + Lib.Rows();
        if DelChr(R, '=', ' ') <> DelChr(Expected, '=', ' ') then Error('expected %1, shown %2', Expected, R);
    end;

    local procedure GoRHost(P: Integer; T: Integer; S: Integer; NewScript: Text; Expected: Text)
    var
        Line: Record "NX Repro Line";
    begin
        R := ''; Script := NewScript; Lib.Fill(S); State.Set(P, T, 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"NX Repro Host", Line);
        R := R + ' end=' + State.Take() + ' rows=' + Lib.ReproRows();
        if DelChr(R, '=', ' ') <> DelChr(Expected, '=', ' ') then Error('expected %1, shown %2', Expected, R);
    end;

    local procedure GoRSave(P: Integer; T: Integer; S: Integer; NewScript: Text; Expected: Text)
    var
        Line: Record "NX Repro Line";
    begin
        R := ''; Script := NewScript; Lib.Fill(S); State.Set(P, T, 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"NX Repro Save", Line);
        R := R + ' end=' + State.Take() + ' rows=' + Lib.ReproRows();
        if DelChr(R, '=', ' ') <> DelChr(Expected, '=', ' ') then Error('expected %1, shown %2', Expected, R);
    end;

    local procedure GoRTrue(P: Integer; T: Integer; S: Integer; NewScript: Text; Expected: Text)
    var
        Line: Record "NX Repro Line";
    begin
        R := ''; Script := NewScript; Lib.Fill(S); State.Set(P, T, 0);
        Line.SetRange("Group Code", 'G1');
        Page.RunModal(Page::"NX Repro True", Line);
        R := R + ' end=' + State.Take() + ' rows=' + Lib.ReproRows();
        if DelChr(R, '=', ' ') <> DelChr(Expected, '=', ' ') then Error('expected %1, shown %2', Expected, R);
    end;

    local procedure DriveHost(var Pg: TestPage "NX Host")
    var
        I: Integer;
    begin
        Pg.New();
        R += 'new=' + State.Take();
        Pg.Name.SetValue('A');
        R += 'set=' + State.Take();
        for I := 1 to StrLen(Script) do
            case Script[I] of
                'R': R += '[' + Pg.Name.Value() + '/' + Pg.Note.Value() + '/' + Pg.Value.Value() + '#' + Pg.Info.Note.Value() + '/' + Pg.Info.Value.Value() + '/' + Pg.Info.Info.Value() + ']' + State.Take();
                'V': begin Pg.Value.SetValue('V'); R += 'V' + State.Take(); end;
                'W': begin Pg.Value.SetValue('W'); R += 'W' + State.Take(); end;
                'N': Pg.Note.SetValue('n');
                'A': begin Pg.Name.SetValue('C'); R += 'A' + State.Take(); end;
                'M': begin Pg.Name.SetValue('D'); R += 'M' + State.Take(); end;
                'P': R += 'P' + Format(Pg.Previous(), 0, 9) + State.Take();
                'X': R += 'X' + Format(Pg.Next(), 0, 9) + State.Take();
                'F': R += 'F' + Format(Pg.First(), 0, 9) + State.Take();
                'L': R += 'L' + Format(Pg.Last(), 0, 9) + State.Take();
                'Q': begin Pg.New(); R += 'Q' + State.Take(); end;
                'O': begin if ByOpen then Pg.OK().Invoke() else Pg.OK().Invoke(); R += 'O' + State.Take(); end;
                'C': begin Pg.Close(); R += 'C' + State.Take(); end;
                'E': begin Pg.Cancel().Invoke(); R += 'E' + State.Take(); end;
            end;
    end;
    [ModalPageHandler]
    procedure HHost(var Pg: TestPage "NX Host") begin R += 'open=' + State.Take(); DriveHost(Pg); end;
    local procedure DrivePlain(var Pg: TestPage "NX Plain")
    var
        I: Integer;
    begin
        Pg.New();
        R += 'new=' + State.Take();
        Pg.Name.SetValue('A');
        R += 'set=' + State.Take();
        for I := 1 to StrLen(Script) do
            case Script[I] of
                'R': R += '[' + Pg.Name.Value() + '/' + Pg.Note.Value() + '/' + Pg.Value.Value() + ']' + State.Take();
                'V': begin Pg.Value.SetValue('V'); R += 'V' + State.Take(); end;
                'W': begin Pg.Value.SetValue('W'); R += 'W' + State.Take(); end;
                'N': Pg.Note.SetValue('n');
                'A': begin Pg.Name.SetValue('C'); R += 'A' + State.Take(); end;
                'M': begin Pg.Name.SetValue('D'); R += 'M' + State.Take(); end;
                'P': R += 'P' + Format(Pg.Previous(), 0, 9) + State.Take();
                'X': R += 'X' + Format(Pg.Next(), 0, 9) + State.Take();
                'F': R += 'F' + Format(Pg.First(), 0, 9) + State.Take();
                'L': R += 'L' + Format(Pg.Last(), 0, 9) + State.Take();
                'Q': begin Pg.New(); R += 'Q' + State.Take(); end;
                'O': begin if ByOpen then Pg.OK().Invoke() else Pg.OK().Invoke(); R += 'O' + State.Take(); end;
                'C': begin Pg.Close(); R += 'C' + State.Take(); end;
                'E': begin Pg.Cancel().Invoke(); R += 'E' + State.Take(); end;
            end;
    end;
    [ModalPageHandler]
    procedure HPlain(var Pg: TestPage "NX Plain") begin R += 'open=' + State.Take(); DrivePlain(Pg); end;
    local procedure DriveRHost(var Pg: TestPage "NX Repro Host")
    var
        I: Integer;
    begin
        Pg.New();
        R += 'new=' + State.Take();
        Pg.Name.SetValue('A');
        R += 'set=' + State.Take();
        for I := 1 to StrLen(Script) do
            case Script[I] of
                'R': R += '[' + Pg.Name.Value() + '/' + Pg.Value.Value() + '#' + Pg.LineFactBox.Name.Value() + ']' + State.Take();
                'V': begin Pg.Value.SetValue('V'); R += 'V' + State.Take(); end;
                'W': begin Pg.Value.SetValue('W'); R += 'W' + State.Take(); end;
                'A': begin Pg.Name.SetValue('C'); R += 'A' + State.Take(); end;
                'M': begin Pg.Name.SetValue('D'); R += 'M' + State.Take(); end;
                'P': R += 'P' + Format(Pg.Previous(), 0, 9) + State.Take();
                'X': R += 'X' + Format(Pg.Next(), 0, 9) + State.Take();
                'F': R += 'F' + Format(Pg.First(), 0, 9) + State.Take();
                'L': R += 'L' + Format(Pg.Last(), 0, 9) + State.Take();
                'Q': begin Pg.New(); R += 'Q' + State.Take(); end;
                'O': begin if ByOpen then Pg.OK().Invoke() else Pg.OK().Invoke(); R += 'O' + State.Take(); end;
                'C': begin Pg.Close(); R += 'C' + State.Take(); end;
                'E': begin Pg.Cancel().Invoke(); R += 'E' + State.Take(); end;
            end;
    end;
    [ModalPageHandler]
    procedure HRHost(var Pg: TestPage "NX Repro Host") begin R += 'open=' + State.Take(); DriveRHost(Pg); end;
    local procedure DriveRSave(var Pg: TestPage "NX Repro Save")
    var
        I: Integer;
    begin
        Pg.New();
        R += 'new=' + State.Take();
        Pg.Name.SetValue('A');
        R += 'set=' + State.Take();
        for I := 1 to StrLen(Script) do
            case Script[I] of
                'R': R += '[' + Pg.Name.Value() + '/' + Pg.Value.Value() + ']' + State.Take();
                'V': begin Pg.Value.SetValue('V'); R += 'V' + State.Take(); end;
                'W': begin Pg.Value.SetValue('W'); R += 'W' + State.Take(); end;
                'A': begin Pg.Name.SetValue('C'); R += 'A' + State.Take(); end;
                'M': begin Pg.Name.SetValue('D'); R += 'M' + State.Take(); end;
                'P': R += 'P' + Format(Pg.Previous(), 0, 9) + State.Take();
                'X': R += 'X' + Format(Pg.Next(), 0, 9) + State.Take();
                'F': R += 'F' + Format(Pg.First(), 0, 9) + State.Take();
                'L': R += 'L' + Format(Pg.Last(), 0, 9) + State.Take();
                'Q': begin Pg.New(); R += 'Q' + State.Take(); end;
                'O': begin if ByOpen then Pg.OK().Invoke() else Pg.OK().Invoke(); R += 'O' + State.Take(); end;
                'C': begin Pg.Close(); R += 'C' + State.Take(); end;
                'E': begin Pg.Cancel().Invoke(); R += 'E' + State.Take(); end;
            end;
    end;
    [ModalPageHandler]
    procedure HRSave(var Pg: TestPage "NX Repro Save") begin R += 'open=' + State.Take(); DriveRSave(Pg); end;
    local procedure DriveRTrue(var Pg: TestPage "NX Repro True")
    var
        I: Integer;
    begin
        Pg.New();
        R += 'new=' + State.Take();
        Pg.Name.SetValue('A');
        R += 'set=' + State.Take();
        for I := 1 to StrLen(Script) do
            case Script[I] of
                'R': R += '[' + Pg.Name.Value() + '/' + Pg.Value.Value() + ']' + State.Take();
                'V': begin Pg.Value.SetValue('V'); R += 'V' + State.Take(); end;
                'W': begin Pg.Value.SetValue('W'); R += 'W' + State.Take(); end;
                'A': begin Pg.Name.SetValue('C'); R += 'A' + State.Take(); end;
                'M': begin Pg.Name.SetValue('D'); R += 'M' + State.Take(); end;
                'P': R += 'P' + Format(Pg.Previous(), 0, 9) + State.Take();
                'X': R += 'X' + Format(Pg.Next(), 0, 9) + State.Take();
                'F': R += 'F' + Format(Pg.First(), 0, 9) + State.Take();
                'L': R += 'L' + Format(Pg.Last(), 0, 9) + State.Take();
                'Q': begin Pg.New(); R += 'Q' + State.Take(); end;
                'O': begin if ByOpen then Pg.OK().Invoke() else Pg.OK().Invoke(); R += 'O' + State.Take(); end;
                'C': begin Pg.Close(); R += 'C' + State.Take(); end;
                'E': begin Pg.Cancel().Invoke(); R += 'E' + State.Take(); end;
            end;
    end;
    [ModalPageHandler]
    procedure HRTrue(var Pg: TestPage "NX Repro True") begin R += 'open=' + State.Take(); DriveRTrue(Pg); end;
}
