// Paste into the Advanced Editor of a single blank query. No files or connections required.
let
    fnIsMissing =
        (value as any) as logical =>
            if value = null then true
            else if value is text then Text.Trim(value) = ""
            else false,

    fnFindMissingValues =
        (inputTable as table, columnName as text) as table =>
            if not Table.HasColumns(inputTable, columnName) then
                error Error.Record("Schema", "Missing column", columnName)
            else
                Table.SelectRows(inputTable, each fnIsMissing(Record.Field(_, columnName))),

    fnAddUniqueLookup =
        // Attach one value per input row. Both keys must be text or null.
        // MatchStatus reports the number of matches, independently of the value itself.
        (facts as table, lookup as table, factKey as text, lookupKey as text,
            valueColumn as text, outputColumn as text) as table =>
        let
            Reserved = {"__Matches", "__JoinKey", "MatchStatus"},
            CheckedFacts =
                if not Table.HasColumns(facts, factKey) then
                    error Error.Record("Schema", "Missing primary key column", factKey)
                else if Text.Trim(outputColumn) = "" or List.Contains(Reserved, outputColumn)
                    or List.Count(List.Intersect({Table.ColumnNames(facts), Reserved & {outputColumn}})) > 0 then
                    error Error.Record("Schema", "Output or reserved column name conflict", outputColumn)
                else facts,
            CheckedLookup =
                if not Table.HasColumns(lookup, {lookupKey, valueColumn}) then
                    error Error.Record("Schema", "Missing lookup key or value column", {lookupKey, valueColumn})
                else lookup,
            CleanKey = (key as any) as nullable text =>
                if fnIsMissing(key) then null
                else if key is text then Text.Trim(key)
                else error Error.Record("KeyType", "Expected text or null", key),
            // Keep the original key in the output, including any surrounding spaces.
            JoinKey = "__JoinKey",
            ToJoin = (t as table, col as text) as table =>
                if Table.HasColumns(t, JoinKey) then
                    error Error.Record("Schema", "Reserved column exists", JoinKey)
                else Table.AddColumn(t, JoinKey, each CleanKey(Record.Field(_, col)), type nullable text),
            LeftRows = ToJoin(CheckedFacts, factKey),
            RightRows = Table.SelectRows(ToJoin(CheckedLookup, lookupKey), each [__JoinKey] <> null),
            Joined = Table.NestedJoin(LeftRows, {JoinKey}, RightRows, {JoinKey}, "__Matches", JoinKind.LeftOuter),
            Flagged = Table.AddColumn(Joined, "MatchStatus", each
                if [__JoinKey] = null then "MISSING_KEY"
                else if Table.IsEmpty([__Matches]) then "NO_MATCH"
                else if Table.RowCount([__Matches]) = 1 then "MATCHED"
                else "DUPLICATE", type text),
            Attached = Table.AddColumn(Flagged, outputColumn, each
                if [MatchStatus] = "MATCHED" then Record.Field([__Matches]{0}, valueColumn)
                else null),
            Result = Table.RemoveColumns(Attached, {"__JoinKey", "__Matches"})
        in
            Result,

    AllLines = #table(type table [LineID = text, ProductID = text, Units = number, NetCents = number], {
        {"SO-202501-005-01", "P-001", 3, 2685},
        {"SO-202501-004-01", "P-001", 11, 9845},
        {"SO-202501-002-02", "P-001", 10, 8950},
        {"SO-202501-004-02", "P-005", 9, 32175},
        {"SO-202501-002-01", "P-002", 5, 6250},
        {"SO-202501-003-01", "P-002", 1, 1250},
        {"SO-202501-003-02", "P-001", 10, 8950},
        {"SO-202501-006-02", "P-004", 12, 26880},
        {"SO-202501-006-01", "P-005", 1, 3575},
        {"SO-202501-001-01", "P-002", 5, 6250},
        {"SO-202501-001-02", "P-003", 8, 11960},
        {"SO-202501-005-02", "P-003", 7, 10465},
        {"SO-202502-001-01", "P-004", 12, 26880},
        {"SO-202502-002-02", "P-005", 5, 17875},
        {"SO-202502-001-02", "P-003", 9, 13455},
        {"SO-202502-006-01", "P-003", 1, 1495},
        {"SO-202502-005-01", "P-004", 12, 26880},
        {"SO-202502-004-02", "P-004", 3, 6720},
        {"SO-202502-005-02", "P-002", 3, 3750},
        {"SO-202502-003-01", "P-004", 10, 22400},
        {"SO-202502-003-02", "P-001", 9, 8055},
        {"SO-202502-002-01", "P-003", 9, 13455},
        {"SO-202502-004-01", "P-005", 4, 14300},
        {"SO-202502-006-02", "P-005", 6, 21450},
        {"SO-202503-004-02", "P-003", 9, 13455},
        {"SO-202503-002-01", "P-001", 8, 7160},
        {"SO-202503-006-02", "P-001", 9, 8055},
        {"SO-202503-003-01", "P-002", 3, 3750},
        {"SO-202503-004-01", "P-004", 6, 13440},
        {"SO-202503-003-02", "P-004", 7, 15680},
        {"SO-202503-001-01", "P-002", 4, 5000},
        {"SO-202503-002-02", "P-005", 9, 32175},
        {"SO-202503-006-01", "P-004", 8, 17920},
        {"SO-202503-005-01", "P-004", 4, 8960},
        {"SO-202503-001-02", "P-004", 7, 15680},
        {"SO-202503-005-02", "P-005", 12, 42900}
    }),
    Base = Table.FirstN(AllLines, 24),
    Key = "SO-202501-004-02",
    MessageText = "Confirm delivery date",
    Notes = #table({"Ref", "Message"}, {{Key, MessageText}}),
    Twice = #table({"Ref", "Message"}, {{Key, MessageText}, {" " & Key & " ", "Test"}}),
    AddNotes = (t as table, n as table) as table =>
        fnAddUniqueLookup(t, n, "LineID", "Ref", "Message", "Note"),
    Normal = AddNotes(Base, Notes),
    Reversed = AddNotes(Table.ReverseRows(Base), Notes),
    Duplicate = AddNotes(Base, Twice),
    March = AddNotes(AllLines, Notes),
    BlankKeys = AddNotes(#table({"LineID"}, {{"  "}, {null}}),
        #table({"Ref", "Message"}, {{null, "Bad"}, {" ", "Bad"}})),
    RowFor = (t as table, key as text) as record =>
        Table.SingleRow(Table.SelectRows(t, each [LineID] = key)),
    Check = (name as text, expected as any, getActual as function) as list =>
        let
            attempt = try getActual(),
            actual = if attempt[HasError] then attempt[Error][Message] else attempt[Value],
            result = if attempt[HasError] then "ERROR"
                else if actual = expected then "PASS" else "FAIL"
        in {name, expected, actual, result},
    Cases = {
        Check("Null is missing", true, () => fnIsMissing(null)),
        Check("Whitespace is missing", true, () => fnIsMissing("  ")),
        Check("Zero is present", false, () => fnIsMissing(0)),
        Check("Missing key count", 2, () => Table.RowCount(fnFindMissingValues(
            #table({"Code"}, {{null}, {" "}, {"C-002"}}), "Code"))),
        Check("24 lines remain", 24, () => Table.RowCount(Normal)),
        Check("One matching note", 1, () => List.NonNullCount(Normal[Note])),
        Check("Note on correct line", MessageText, () => RowFor(Normal, Key)[Note]),
        Check("Other line stays blank", null, () => RowFor(Normal,"SO-202501-004-01")[Note]),
        Check("Reordered source", MessageText, () => RowFor(Reversed, Key)[Note]),
        Check("Duplicate detected after trim", "DUPLICATE", () => RowFor(Duplicate, Key)[MatchStatus]),
        Check("Ambiguous note withheld", null, () => RowFor(Duplicate, Key)[Note]),
        Check("No extra rows", 24, () => Table.RowCount(Duplicate)),
        Check("No inflated sales in cents", 305950, () => List.Sum(Duplicate[NetCents])),
        Check("Missing keys flagged", 2, () => Table.RowCount(Table.SelectRows(BlankKeys, each [MatchStatus] = "MISSING_KEY"))),
        Check("No blank-to-blank matches", 0, () => List.NonNullCount(BlankKeys[Note])),
        Check("March line count", 36, () => Table.RowCount(March)),
        Check("March cumulative units", 251, () => List.Sum(March[Units])),
        Check("March cumulative sales in cents", 490125, () => List.Sum(March[NetCents])),
        Check("One note after March", 1, () => List.NonNullCount(March[Note])),
        Check("Unmatched status", "NO_MATCH", () => RowFor(Normal,"SO-202501-004-01")[MatchStatus])
    }
in
    #table({"Test", "Expected", "Actual", "Result"}, Cases)
