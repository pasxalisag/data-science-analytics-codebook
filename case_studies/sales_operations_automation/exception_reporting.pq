// Requires fnBuildExceptions. Both inputs are synthetic and local to this query.
let
    Sales = #table(
        {"Source.Name", "LineID", "OrderID", "CustomerID", "ProductID"},
        {
            {"Sales_2025_01.txt", "SO-202501-005-01", "SO-202501-005", null, null},
            {"Sales_2025_01.txt", "SO-202501-004-02", "SO-202501-004", "C-002", "P-005"}
        }
    ),
    Notes = #table(
        {"LineID", "Note"},
        {
            {"SO-202501-004-02", "Confirm delivery date"},
            {"SO-202501-004-02", "Second delivery confirmation"}
        }
    ),

    // The sample ID columns contain text or null.
    Required = {"OrderID", "CustomerID", "ProductID"},
    WithMissingFields = Table.AddColumn(
        Sales, "MissingFields",
        (r as record) as text =>
            Text.Combine(
                List.Select(Required, (name as text) as logical =>
                    let v = Record.Field(r, name)
                    in v = null or Text.Trim(v) = ""
                ),
                ", "
            ),
        type text
    ),
    MissingIDs = Table.SelectRows(WithMissingFields, each [MissingFields] <> ""),
    ValidNoteKeys = Table.SelectRows(
        Notes, each [LineID] <> null and Text.Trim([LineID]) <> ""
    ),
    Groups = Table.Group(
        ValidNoteKeys, {"LineID"},
        {
            {"Occurrences", each Table.RowCount(_), Int64.Type},
            {"Notes", each [Note], type list}
        }
    ),
    DuplicateNotes = Table.ExpandListColumn(
        Table.SelectRows(Groups, each [Occurrences] > 1), "Notes"
    ),

    Exceptions = Table.Combine({
        fnBuildExceptions(MissingIDs, "Missing Required IDs", "CRITICAL", "MissingFields", "Sales"),
        fnBuildExceptions(DuplicateNotes, "Duplicate Note Line IDs", "WARNING", "LineID", "Notes")
    }),
    Result = Table.Sort(
        Exceptions,
        {{"Severity", Order.Ascending}, {"LineID", Order.Ascending}, {"Note", Order.Ascending}}
    )
in
    Result
