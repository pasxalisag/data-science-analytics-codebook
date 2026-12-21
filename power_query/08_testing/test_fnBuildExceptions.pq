// Requires the query fnBuildExceptions. No workbook tables or external files.
let
    SalesData = #table(
        {"Source.Name", "LineID", "OrderID", "Quantity"},
        {{"Sales_Test.txt", "L001", "O001", -5}}
    ),
    MissingData = #table(
        {"LineID", "MissingFields"},
        {{"L002", "CustomerID, ProductID"}}
    ),
    DuplicateNotes = #table(
        {"LineID", "Occurrences", "Notes"},
        {{"L003", 2, "First note"}, {"L003", 2, "Second note"}}
    ),
    SingleNote = #table(
        {"LineID", "Note"},
        {{"L004", "Test note"}}
    ),
    EmptyData = #table({"LineID", "Quantity"}, {}),

    SalesResult = fnBuildExceptions(
        SalesData, "Invalid Quantity", "CRITICAL", "Quantity", "Sales"
    ),
    MissingResult = fnBuildExceptions(
        MissingData, "Missing Required IDs", "CRITICAL", "MissingFields", "Sales"
    ),
    DuplicateResult = fnBuildExceptions(
        DuplicateNotes, "Duplicate Note Line IDs", "WARNING", "LineID", "Notes"
    ),
    NoteResult = fnBuildExceptions(
        SingleNote, "Unmatched Note Line IDs", "WARNING", "LineID", "Notes"
    ),
    EmptyResult = fnBuildExceptions(
        EmptyData, "Invalid Quantity", "CRITICAL", "Quantity", "Sales"
    ),

    Tests = #table(
        {"Test", "Expected", "Actual"},
        {
            {"Sales row count", 1, Table.RowCount(SalesResult)},
            {"Correct severity", "CRITICAL", SalesResult{0}[Severity]},
            {"Correct source file", "Sales_Test.txt", SalesResult{0}[SourceFile]},
            {"Correct Line ID", "L001", SalesResult{0}[LineID]},
            {"Invalid value conversion", "-5", SalesResult{0}[InvalidValue]},
            {"Missing fields description", "CustomerID, ProductID", MissingResult{0}[Field]},
            {"Missing value remains null", null, MissingResult{0}[InvalidValue]},
            {"Duplicate rows preserved", 2, Table.RowCount(DuplicateResult)},
            {"Duplicate occurrences", 2, DuplicateResult{0}[Occurrences]},
            {"Expanded note preserved", "First note", DuplicateResult{0}[Note]},
            {"Single note preserved", "Test note", NoteResult{0}[Note]},
            {"Empty table handled", 0, Table.RowCount(EmptyResult)}
        }
    ),
    Result = Table.AddColumn(
        Tests, "Result",
        each try (if [Expected] = [Actual] then "PASS" else "FAIL") otherwise "ERROR",
        type text
    )
in
    Result
