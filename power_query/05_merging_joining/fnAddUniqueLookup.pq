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
    Result
