// Next that turns its direction in the order of a lookup FlowField, and the shapes next to it. The words of a program are those of `Step`;
// the expected rows are those of Business Central 28.5 (corpus branch flowfield-next-back-rows, codeunit "REC Next Back Lookup Key").
codeunit 50100 "Neighbor NNB Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure NothingChanges_FindSet()
    begin
        Check(false, 'set n1 n1 n-1 n-1 n-1 n1 n1 n1 n1 n1 n-1', '1H2 1H3 -1H2 -1H1 0H1 1H2 1H3 1H4 1H5 0H5 -1H4');
    end;

    [Test]
    procedure NothingChanges_FindMinus()
    begin
        Check(false, 'minus n1 n-1 n-1 n1', '1H2 -1H1 0H1 1H2');
    end;

    [Test]
    procedure ReadRowsMove_ReadsThemAgainInTheOldOrder_Back()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 n-1 n-1 n-1', '1H2 1H3 -1H2 -1H1 0H1');
    end;

    [Test]
    procedure ReadRowsMove_ReadsThemAgainInTheOldOrder_BackAndOn()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 n-1 n-1 n1 n1 n1 n1 n1 n1', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4 1H5 1H2 0H2');
    end;

    [Test]
    procedure ReadRowsGetNoValue_ReadsThemAgain_Previous()
    begin
        Check(false, 'set n1 n1 d2 n-1 n-1 n1 n1 n1', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4');
    end;

    [Test]
    procedure ReadRowsGetNoValue_ReadsThemAgain_All()
    begin
        Check(false, 'set n1 n1 d1 d2 d3 n-1 n-1 n-1 n1 n1 n1', '1H2 1H3 -1H2 -1H1 0H1 1H2 1H3 1H4');
    end;

    [Test]
    procedure OtherRowMoves_BackwardLeavesItOut_Back()
    begin
        Check(false, 'set n1 n1 p5:45 n-1 n-1 n-1 n1 n1 n1 n1', '1H2 1H3 -1H2 -1H1 0H1 1H2 1H3 1H4 0H4');
    end;

    [Test]
    procedure OtherRowMoves_BackwardLeavesItOut_FromTheEnd()
    begin
        Check(false, 'plus n-1 n-1 p1:25 n1 n1 n1 n-1 n-1 n-1 n-1', '-1H4 -1H3 1H4 1H5 0H5 -1H4 -1H3 -1H2 0H2');
    end;

    [Test]
    procedure BeforeTheFirstRowOfASet_ReadsNothing_FindSet()
    begin
        Check(false, 'set p2:70 n-1 n1 n-1', '0H1 1H3 -1H1');
    end;

    [Test]
    procedure BeforeTheFirstRowOfASet_ReadsNothing_FindSet_Later()
    begin
        Check(false, 'set n1 p3:70 n-1 n-1 n1', '1H2 -1H1 0H1 1H2');
    end;

    // The same answer as without this rule, so it stays without a mark (generated cases, Business Central 28.5).
    [Test]
    procedure BeforeTheFirstRowOfASet_ReadsNothing_SameAnswerAfterCalcFields()
    begin
        Check(false, 'set p1:70 calc n-1 n-1', '0H1 0H1');
    end;

    [Test]
    procedure AfterFindFirstAndFindLast_ReadsNothing_FindFirst()
    begin
        Check(false, 'first p2:70 n-1 n-1', '0H1 0H1');
    end;

    [Test]
    procedure AfterFindFirstAndFindLast_ReadsNothing_FindFirst_CalcFields()
    begin
        Check(false, 'first p2:70 p1:35 calc n-1', '0H1');
    end;

    [Test]
    procedure FirstNextAfterFindFirst_OpensASet_Still()
    begin
        Check(false, 'first n1 n-1 n-1 n1', '1H2 -1H1 0H1 1H2');
    end;

    [Test]
    procedure FirstNextAfterFindFirst_OpensASet_MovedOn()
    begin
        Check(false, 'first n1 p1:25 n-1 n1 n1', '1H2 0H2 1H3 1H1');
    end;

    [Test]
    procedure EndOfTheLoop_StaysTheEnd_After()
    begin
        Check(false, 'set n1 n1 n1 n1 n1 p2:5 n1 n1 n-1 n1 n1', '1H2 1H3 1H4 1H5 0H5 0H5 0H5 -1H4 1H5 0H5');
    end;

    [Test]
    procedure EndOfTheLoop_StaysTheEnd_Before()
    begin
        Check(false, 'set n1 n1 n1 n1 p2:5 n1 n1 n-1 n-1', '1H2 1H3 1H4 1H5 1H2 0H2 -1H5 -1H4');
    end;

    [Test]
    procedure MoreThanOneStep_Back()
    begin
        Check(false, 'set n4 p2:5 p3:45 n-2 n-1 n3', '4H5 -2H3 -1H2 3H5');
    end;

    [Test]
    procedure MoreThanOneStep_BackBeyond()
    begin
        Check(false, 'set n2 p2:5 n-5 n5', '2H3 -2H1 5H2');
    end;

    [Test]
    procedure NextZero_ChangesNothing_Zero()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 n0 n-1 n0 n-1 n0 n1', '1H2 1H3 0H3 -1H2 0H2 -1H1 0H1 1H2');
    end;

    [Test]
    procedure ValueShown_None()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 n-1 v n1 v n1 v', '1H2 1H3 -1H2 (-40 0 2) 1H3 (-30 0 3) 1H4 (-20 0 4)');
    end;

    [Test]
    procedure ValueShown_Key()
    begin
        Check(false, 'autokey set n1 n1 v p3:45 p2:5 n-1 v n1 v n1 v', '1H2 1H3 (-30 0 3) -1H2 (-40 0 2) 1H3 (-30 0 3) 1H4 (-20 0 4)');
    end;

    [Test]
    procedure ValueShown_Other()
    begin
        Check(false, 'autosum set n1 n1 v p3:45 p2:5 n-1 v n1 v n1 v', '1H2 1H3 (-30 -30 3) -1H2 (-40 -40 2) 1H3 (-30 -30 3) 1H4 (-20 -20 4)');
    end;

    [Test]
    procedure ValueShown_Both()
    begin
        Check(false, 'autoboth set n1 n1 v p3:45 p2:5 n-1 v n1 v n1 v', '1H2 1H3 (-30 -30 3) -1H2 (-40 -40 2) 1H3 (-30 -30 3) 1H4 (-20 -20 4)');
    end;

    [Test]
    procedure ValueShown_CalcFields()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 n-1 v calc v n-1 v', '1H2 1H3 -1H2 (-40 0 2) (-5 0 2) -1H1 (-50 0 1)');
    end;

    [Test]
    procedure LockTable_First()
    begin
        Check(false, 'commit set n1 n1 p3:45 p2:5 lockg n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure LockTable_FirstRecordRef()
    begin
        Check(false, 'commit set n1 n1 p3:45 p2:5 lockrr n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure LockTable_Second()
    begin
        Check(false, 'commit lockg set n1 n1 p3:45 p2:5 lockg n-1 n1', '1H2 1H3 -1H2 1H3');
    end;

    [Test]
    procedure LockTable_SecondRecordRef()
    begin
        Check(false, 'commit lockrr set n1 n1 p3:45 p2:5 lockg n-1 n1', '1H2 1H3 -1H2 1H3');
    end;

    [Test]
    procedure LockTable_SecondAfterCommit()
    begin
        Check(false, 'commit lockg set n1 n1 p3:45 p2:5 commit lockg n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure LockTable_AfterModify()
    begin
        Check(false, 'commit modify set n1 n1 p3:45 p2:5 lockg n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure LockTable_AfterUpdLockRead()
    begin
        Check(false, 'commit updlock set n1 n1 p3:45 p2:5 lockg n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure LockTable_AfterLockOfTheOtherTable()
    begin
        Check(false, 'commit lockd set n1 n1 p3:45 p2:5 lockg n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure EndsTheSetOfRows_modify()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 modify n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure EndsTheSetOfRows_slv()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 slv n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure EndsTheSetOfRows_filter()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 filter n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure EndsTheSetOfRows_permfilter()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 permfilter n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure EndsTheSetOfRows_keyaway()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 keyaway n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure EndsTheSetOfRows_descback()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 descback n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure EndsTheSetOfRows_reset()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 reset n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure EndsTheSetOfRows_keyrank()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 keyrank n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure EndsTheSetOfRows_autosum()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 autosum n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure EndsTheSetOfRows_CalcFields_modify()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 modify calc n-1 n1', '1H2 1H3 -1H1 1H3');
    end;

    [Test]
    procedure EndsTheSetOfRows_CalcFields_slv()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 slv calc n-1 n1', '1H2 1H3 -1H1 1H3');
    end;

    [Test]
    procedure EndsTheSetOfRows_FindFirst_modify()
    begin
        Check(false, 'first p2:70 modify n-1 n1', '-1H2 1H1');
    end;

    [Test]
    procedure EndsTheSetOfRows_FindFirst_slv()
    begin
        Check(false, 'first p2:70 slv n-1 n1', '-1H2 1H1');
    end;

    [Test]
    procedure EndsTheSetOfRows_FindFirst_filter()
    begin
        Check(false, 'first p2:70 filter n-1 n1', '-1H2 1H1');
    end;

    [Test]
    procedure EndsTheSetOfRows_FindFirst_permfilter()
    begin
        Check(false, 'first p2:70 permfilter n-1 n1', '-1H2 1H1');
    end;

    [Test]
    procedure EndsTheSetOfRows_FindFirst_keyaway()
    begin
        Check(false, 'first p2:70 keyaway n-1 n1', '-1H2 1H1');
    end;

    [Test]
    procedure EndsTheSetOfRows_FindFirst_descback()
    begin
        Check(false, 'first p2:70 descback n-1 n1', '-1H2 1H1');
    end;

    [Test]
    procedure EndsTheSetOfRows_FindFirst_reset()
    begin
        Check(false, 'first p2:70 reset n-1 n1', '-1H2 1H1');
    end;

    [Test]
    procedure EndsTheSetOfRows_FindFirst_keyrank()
    begin
        Check(false, 'first p2:70 keyrank n-1 n1', '-1H2 1H1');
    end;

    [Test]
    procedure EndsTheSetOfRows_FindFirst_autosum()
    begin
        Check(false, 'first p2:70 autosum n-1 n1', '-1H2 1H1');
    end;

    [Test]
    procedure KeepsTheSetOfRows_range()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 range n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_samekey()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 samekey n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_asc()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 asc n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_init()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 init n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_rank()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 rank n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_validate()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 validate n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_count()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 count n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_isempty()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 isempty n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_calcsum()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 calcsum n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_next0()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 n0 n-1 n-1 n1', '1H2 1H3 0H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_commit()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 commit n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_rollback()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 rollback n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_gettable()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 gettable n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_lockd()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 lockd n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure KeepsTheSetOfRows_FindFirst_range()
    begin
        Check(false, 'first p2:70 range n-1', '0H1');
    end;

    [Test]
    procedure KeepsTheSetOfRows_FindFirst_samekey()
    begin
        Check(false, 'first p2:70 samekey n-1', '0H1');
    end;

    [Test]
    procedure ValueAssigned_Assigned()
    begin
        Check(false, 'set n1 n1 p2:5 assign n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure ValueAssigned_Assigned_CalcFields()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 assign calc n-1 n1', '1H2 1H3 -1H1 1H3');
    end;

    [Test]
    procedure ValueAssigned_Init()
    begin
        Check(false, 'set n1 n1 p2:5 init n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure ValueAssigned_Init_LockTable()
    begin
        Check(false, 'set n1 n1 p2:5 init lockg n-1 n1', '1H2 1H3 -1H2 0H2');
    end;

    [Test]
    procedure ValueAssigned_FindFirst_Assigned()
    begin
        Check(false, 'first p2:70 assign n-1 n1', '-1H3 1H4');
    end;

    [Test]
    procedure ValueAssigned_FindFirst_Init()
    begin
        Check(false, 'first p2:70 init n-1 n1', '0H1 0H1');
    end;

    [Test]
    procedure SecondVariable_TakesItsOwnSet_copy()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 copy gn-1 gn-1 n-1 gn1 n1 gn1 n1', '1H2 1H3 -1H2g -1H1g -1H2 1H2g 1H3 1H3g 1H4');
    end;

    [Test]
    procedure SecondVariable_TakesItsOwnSet_let()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 let gn-1 gn-1 n-1 gn1 n1 gn1 n1', '1H2 1H3 -1H2g -1H1g -1H2 1H2g 1H3 1H3g 1H4');
    end;

    [Test]
    procedure SecondVariable_TakesItsOwnSet_settable()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 settable gn-1 gn-1 n-1 gn1 n1 gn1 n1', '1H2 1H3 -1H2g -1H1g -1H2 1H2g 1H3 1H3g 1H4');
    end;

    [Test]
    procedure SecondVariable_TakesItsOwnSet_copyback()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 copyback n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure SecondVariable_TakesItsOwnSet_letback()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 letback n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure SecondVariable_OtherFilter_Assigned()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 letfilter gn-1 gn1 n-1 n1', '1H2 1H3 -1H3g 1H4g -1H2 1H3');
    end;

    [Test]
    procedure SecondVariable_OtherFilter_CopyThenFilter()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 copy gfilter gn-1 gn1 n-1 n1', '1H2 1H3 -1H3g 1H4g -1H2 1H3');
    end;

    [Test]
    procedure FilterOnTheFlowField_NoLongerInside()
    begin
        Check(false, 'valfilter set n1 n1 p2:5 n-1 n-1 n1 n1 n1 n1', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4 0H4');
    end;

    [Test]
    procedure FilterOnTheFlowField_CurrentRowToo()
    begin
        Check(false, 'valfilter set n1 n1 p2:5 p3:5 n-1 n1 n1 n1', '1H2 1H3 -1H2 1H3 1H4 0H4');
    end;

    [Test]
    procedure OtherSortOrders_Descending()
    begin
        Check(false, 'desc set n1 n1 p3:25 p4:55 n-1 n-1 n1 n1 n1', '1H4 1H3 -1H4 -1H5 1H4 1H3 1H2');
    end;

    [Test]
    procedure OtherSortOrders_SecondField()
    begin
        Check(false, 'key2 set n1 n1 p3:45 p2:5 n-1 n-1 n1 n1 n1', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4');
    end;

    [Test]
    procedure OtherReaders_RecordRef()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 rrwalk', '1H2 1H3 -1H2 -1H1 1H2 1H3');
    end;

    [Test]
    procedure OtherReaders_ByValue()
    begin
        Check(false, 'set n1 n1 p3:45 p2:5 byvalue', '1H2 1H3 -1H2 -1H1 1H2 1H3');
    end;

    [Test]
    procedure Negated_NothingChanges_FindSet()
    begin
        Check(true, 'set n1 n1 n-1 n-1 n-1 n1 n1 n1 n1 n1 n-1', '1H2 1H3 -1H2 -1H1 0H1 1H2 1H3 1H4 1H5 0H5 -1H4');
    end;

    [Test]
    procedure Negated_ReadRowsMove_ReadsThemAgainInTheOldOrder_Back()
    begin
        Check(true, 'set n1 n1 p3:45 p2:5 n-1 n-1 n-1', '1H2 1H3 -1H2 -1H1 0H1');
    end;

    [Test]
    procedure Negated_ReadRowsGetNoValue_ReadsThemAgain_Previous()
    begin
        Check(true, 'set n1 n1 d2 n-1 n-1 n1 n1 n1', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4');
    end;

    [Test]
    procedure Negated_OtherRowMoves_BackwardLeavesItOut_Back()
    begin
        Check(true, 'set n1 n1 p5:45 n-1 n-1 n-1 n1 n1 n1 n1', '1H2 1H3 -1H2 -1H1 0H1 1H2 1H3 1H4 0H4');
    end;

    [Test]
    procedure Negated_BeforeTheFirstRowOfASet_ReadsNothing_FindSet()
    begin
        Check(true, 'set p2:70 n-1 n1 n-1', '0H1 1H3 -1H1');
    end;

    [Test]
    procedure Negated_EndOfTheLoop_StaysTheEnd_After()
    begin
        Check(true, 'set n1 n1 n1 n1 n1 p2:5 n1 n1 n-1 n1 n1', '1H2 1H3 1H4 1H5 0H5 0H5 0H5 -1H4 1H5 0H5');
    end;

    [Test]
    procedure Negated_MoreThanOneStep_Back()
    begin
        Check(true, 'set n4 p2:5 p3:45 n-2 n-1 n3', '4H5 -2H3 -1H2 3H5');
    end;

    [Test]
    procedure Negated_NextZero_ChangesNothing_Zero()
    begin
        Check(true, 'set n1 n1 p3:45 p2:5 n0 n-1 n0 n-1 n0 n1', '1H2 1H3 0H3 -1H2 0H2 -1H1 0H1 1H2');
    end;

    [Test]
    procedure Negated_LockTable_First()
    begin
        Check(true, 'commit set n1 n1 p3:45 p2:5 lockg n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure Negated_EndsTheSetOfRows_modify()
    begin
        Check(true, 'set n1 n1 p3:45 p2:5 modify n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure Negated_EndsTheSetOfRows_CalcFields_modify()
    begin
        Check(true, 'set n1 n1 p3:45 p2:5 modify calc n-1 n1', '1H2 1H3 -1H2 0H2');
    end;

    [Test]
    procedure Negated_KeepsTheSetOfRows_range()
    begin
        Check(true, 'set n1 n1 p3:45 p2:5 range n-1 n-1 n1', '1H2 1H3 -1H2 -1H1 1H2');
    end;

    [Test]
    procedure Negated_ValueAssigned_Assigned()
    begin
        Check(true, 'set n1 n1 p2:5 assign n-1 n1', '1H2 1H3 -1H3 1H4');
    end;

    [Test]
    procedure Negated_SecondVariable_TakesItsOwnSet_copy()
    begin
        Check(true, 'set n1 n1 p3:45 p2:5 copy gn-1 gn-1 n-1 gn1 n1 gn1 n1', '1H2 1H3 -1H2g -1H1g -1H2 1H2g 1H3 1H3g 1H4');
    end;

    [Test]
    procedure Negated_FilterOnTheFlowField_NoLongerInside()
    begin
        Check(true, 'valfilter set n1 n1 p2:5 n-1 n-1 n1 n1 n1 n1', '1H2 1H3 -1H2 -1H1 1H2 1H3 1H4 0H4');
    end;

    [Test]
    procedure Negated_OtherSortOrders_Descending()
    begin
        Check(true, 'desc set n1 n1 p3:25 p4:55 n-1 n-1 n1 n1 n1', '1H4 1H3 -1H4 -1H5 1H4 1H3 1H2');
    end;

    [Test]
    procedure Negated_SecondVariable_OtherFilter_Assigned()
    begin
        Check(true, 'set n1 n1 p3:45 p2:5 letfilter gn-1 gn1 n-1 n1', '1H2 1H3 -1H3g 1H4g -1H2 1H3');
    end;

    [Test]
    procedure Negated_OtherReaders_RecordRef()
    begin
        Check(true, 'set n1 n1 p3:45 p2:5 rrwalk', '1H2 1H3 -1H2 -1H1 1H2 1H3');
    end;

    local procedure Check(Negated: Boolean; Program: Text; Expected: Text)
    var
        Result: Text;
    begin
        Result := Walk(Negated, Program);
        if Result <> Expected then
            Error('expected [%1] but was [%2]', Expected, Result);
    end;

    local procedure Walk(Negated: Boolean; Program: Text): Text
    // Runs the words of Program on a fresh set of five rows and lists what every Next answered, with the row after it.
    var
        H: Record "NNB Header";
        G: Record "NNB Header";
        Word: Text;
        Result: Text;
    begin
        InsertRows(Negated);
        SetKey(H, Negated);
        foreach Word in Program.Split(' ') do
            Step(H, G, Negated, Word, Result);
        exit(Result.TrimEnd());
    end;

    local procedure Step(var H: Record "NNB Header"; var G: Record "NNB Header"; Negated: Boolean; Word: Text; var Result: Text)
    begin
        case true of
            Word.StartsWith('n') and (Word <> 'none'):
                Move(H, Word.Substring(2), '', Result);
            Word.StartsWith('gn'):
                Move(G, Word.Substring(3), 'g', Result);
            Word.StartsWith('p') and Word.Contains(':'):
                MoveRow(Negated, Word);
            Word.StartsWith('d') and (StrLen(Word) = 2):
                DeleteLookedUpRow(Word);
            not (Start(H, Word) or ReadOnlyCall(H, G, Negated, Word) or OrderOrFilter(H, G, Negated, Word)
              or Transaction(H, G, Word) or SecondVariable(H, G, Negated, Word)):
                Other(H, Negated, Word, Result);
        end;
    end;

    local procedure Move(var H: Record "NNB Header"; Steps: Text; Tag: Text; var Result: Text)
    var
        N: Integer;
    begin
        Evaluate(N, Steps);
        N := H.Next(N);
        Result += Format(N) + H.Code + Tag + ' ';
    end;

    local procedure MoveRow(Negated: Boolean; Word: Text)
    // p3:45 gives H3 the value that belongs where 45 is: -45 for the lookup, 45 for the -lookup, so both read the rows in the same order.
    var
        D: Record "NNB Detail";
        Amount: Decimal;
        EntryNo: Integer;
    begin
        Evaluate(EntryNo, Word.Substring(2, 1));
        Evaluate(Amount, Word.Substring(4));
        D.Get(EntryNo);
        D.Amt := Signed(Negated, Amount);
        D.Modify();
    end;

    local procedure DeleteLookedUpRow(Word: Text)
    var
        D: Record "NNB Detail";
        EntryNo: Integer;
    begin
        Evaluate(EntryNo, Word.Substring(2));
        D.Get(EntryNo);
        D.Delete();
    end;

    local procedure Start(var H: Record "NNB Header"; Word: Text): Boolean
    begin
        case Word of
            'set':
                H.FindSet();
            'minus':
                H.Find('-');
            'plus':
                H.Find('+');
            'first':
                H.FindFirst();
            'last':
                H.FindLast();
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure ReadOnlyCall(var H: Record "NNB Header"; var G: Record "NNB Header"; Negated: Boolean; Word: Text): Boolean
    var
        RecRef: RecordRef;
        Number: Integer;
    begin
        case Word of
            'calc':
                if Negated then
                    H.CalcFields(NLkDecF)
                else
                    H.CalcFields(LkDecF);
            'calcsum':
                H.CalcFields(SumF);
            'calcsums':
                H.CalcSums(Rank);
            'count':
                Number := H.Count();
            'isempty':
                if H.IsEmpty() then
                    Number := 0;
            'mark':
                H.Mark(true);
            'gettable':
                RecRef.GetTable(H);
            'init':
                H.Init();
            'rank':
                H.Rank := 7;
            'validate':
                H.Validate(Rank, 7);
            'company':
                H.ChangeCompany(CompanyName());
            'assign':
                if Negated then
                    H.NLkDecF := -25
                else
                    H.LkDecF := -25;
            'position':
                H.SetPosition(H.GetPosition());
            'transfer':
                begin
                    G := H;
                    H.TransferFields(G);
                end;
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure OrderOrFilter(var H: Record "NNB Header"; var G: Record "NNB Header"; Negated: Boolean; Word: Text): Boolean
    begin
        case Word of
            'samekey':
                SetKey(H, Negated);
            'keyaway':
                begin
                    H.SetCurrentKey(Rank);
                    SetKey(H, Negated);
                end;
            'key2', 'keyrank':
                if Negated then
                    H.SetCurrentKey(NLkDecF, Rank)
                else
                    H.SetCurrentKey(LkDecF, Rank);
            'asc':
                H.Ascending(true);
            'desc':
                H.Ascending(false);
            'descback':
                begin
                    H.Ascending(false);
                    H.Ascending(true);
                end;
            'reset':
                begin
                    H.Reset();
                    SetKey(H, Negated);
                end;
            'range':
                H.SetRange(Rank);
            'filter':
                H.SetFilter(Rank, '<>77');
            'filtergroup':
                begin
                    H.FilterGroup(2);
                    H.SetFilter(Rank, '<>77');
                    H.FilterGroup(0);
                end;
            'permfilter':
                H.SetPermissionFilter();
            'view':
                H.SetView(H.GetView());
            'copyfilters':
                H.CopyFilters(G);
            'valfilter':
                if Negated then
                    H.SetFilter(NLkDecF, '<=-20')
                else
                    H.SetFilter(LkDecF, '<=-20');
            'autokey':
                H.SetAutoCalcFields(LkDecF);
            'autosum':
                H.SetAutoCalcFields(SumF);
            'autoboth':
                H.SetAutoCalcFields(SumF, LkDecF);
            'loadfields':
                H.SetLoadFields(Rank);
            'isolation':
                H.ReadIsolation := IsolationLevel::ReadCommitted;
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure Transaction(var H: Record "NNB Header"; var G: Record "NNB Header"; Word: Text): Boolean
    var
        D: Record "NNB Detail";
        Other: Record "NNB Header";
        RecRef: RecordRef;
    begin
        case Word of
            'lock':
                H.LockTable();
            'lockg':
                G.LockTable();
            'lockd':
                D.LockTable();
            'lockrr':
                begin
                    RecRef.Open(Database::"NNB Header");
                    RecRef.LockTable();
                end;
            'updlock':
                begin
                    Other.ReadIsolation := IsolationLevel::UpdLock;
                    Other.Get('H5');
                end;
            'modify':
                begin
                    Other.Get('H5');
                    Other.Rank := 3;
                    Other.Modify();
                end;
            'slv':
                SelectLatestVersion();
            'commit':
                Commit();
            'rollback':
                begin
                    Commit();
                    asserterror Error('rolled back');
                end;
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure SecondVariable(var H: Record "NNB Header"; var G: Record "NNB Header"; Negated: Boolean; Word: Text): Boolean
    var
        RecRef: RecordRef;
    begin
        case Word of
            'copy':
                G.Copy(H);
            'let':
                begin
                    SetKey(G, Negated);
                    G := H;
                end;
            'settable':
                begin
                    RecRef.GetTable(H);
                    RecRef.SetTable(G);
                end;
            'copyback':
                begin
                    G.Copy(H);
                    H.Copy(G);
                end;
            'letback':
                begin
                    G := H;
                    H := G;
                end;
            'letfilter':
                begin
                    SetKey(G, Negated);
                    G.SetFilter(Rank, '<>77');
                    G := H;
                end;
            'gfilter':
                G.SetFilter(Rank, '<>77');
            else
                exit(false);
        end;
        exit(true);
    end;

    local procedure Other(var H: Record "NNB Header"; Negated: Boolean; Word: Text; var Result: Text)
    begin
        case Word of
            'v':
                Result += StrSubstNo('(%1 %2 %3) ', H.LkDecF, H.SumF, H.Rank);
            'rrwalk':
                Result += WalkRecordRef(H);
            'byvalue':
                Result += WalkByValue(H, Negated);
            '':
                ;
            else
                Error('The program holds the unknown word %1.', Word);
        end;
    end;

    local procedure WalkRecordRef(var H: Record "NNB Header") Result: Text
    var
        G: Record "NNB Header";
        RecRef: RecordRef;
        Answer: Integer;
        N: Integer;
    begin
        RecRef.GetTable(H);
        for N := 1 to 4 do begin
            if N <= 2 then
                Answer := RecRef.Next(-1)
            else
                Answer := RecRef.Next();
            RecRef.SetTable(G);
            Result += Format(Answer) + G.Code + ' ';
        end;
    end;

    local procedure WalkByValue(H: Record "NNB Header"; Negated: Boolean) Result: Text
    var
        G: Record "NNB Header";
    begin
        Step(H, G, Negated, 'n-1', Result);
        Step(H, G, Negated, 'n-1', Result);
        Step(H, G, Negated, 'n1', Result);
        Step(H, G, Negated, 'n1', Result);
    end;

    local procedure SetKey(var H: Record "NNB Header"; Negated: Boolean)
    begin
        if Negated then
            H.SetCurrentKey(NLkDecF)
        else
            H.SetCurrentKey(LkDecF);
    end;

    local procedure Signed(Negated: Boolean; Amount: Decimal): Decimal
    begin
        if Negated then
            exit(Amount);
        exit(-Amount);
    end;

    local procedure InsertRows(Negated: Boolean)
    // The rows H1 to H5. The order of the FlowField is the order of the codes: the lookup gives -50 to -10, the -lookup the same from 50 to 10.
    var
        D: Record "NNB Detail";
        H: Record "NNB Header";
        I: Integer;
    begin
        DeleteCommittedRows();
        for I := 1 to 5 do begin
            H.Init();
            H.Code := 'H' + Format(I);
            H.Rank := I;
            H.Insert();
            D.Init();
            D."Entry No." := I;
            D.Owner := H.Code;
            D.Amt := Signed(Negated, 60 - 10 * I);
            D.Insert();
        end;
        Commit();
    end;

    local procedure DeleteCommittedRows()
    var
        D: Record "NNB Detail";
        H: Record "NNB Header";
    begin
        D.DeleteAll();
        H.DeleteAll();
        Commit();
    end;
}
