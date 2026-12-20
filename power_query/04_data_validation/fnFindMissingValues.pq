(inputTable as table, columnName as text) as table =>
    if not Table.HasColumns(inputTable, columnName) then
        error Error.Record("Schema", "Missing column", columnName)
    else
        Table.SelectRows(inputTable, each fnIsMissing(Record.Field(_, columnName)))
