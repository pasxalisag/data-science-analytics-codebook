# Data Science & Analytics Codebook
## 01 · Preserve sales lines when attaching notes

A sales coordinator needs one delivery note on one product line. Joining by order would attach it to the wrong product as well. Expanding two matching notes would count revenue twice. This recipe uses a stable line key and attaches a value only when exactly one row matches.

### Run the checks in Excel

1. Open a blank workbook. Select **Data → Get Data → From Other Sources → Blank Query**.
2. Open [RunChecks.pq](08_testing/RunChecks.pq) as plain text in VS Code. Copy the entire file into **Home → Advanced Editor**, replacing the placeholder.
3. Select **Done**. Expect 20 rows with `Result = PASS`. Filter for `FAIL` or `ERROR` to investigate. In the two tests that expect a blank note, `null` is intentional.
4. Close the workbook without saving if you only wanted a trial. The query contains its own sample rows and functions. It does not read or modify an external file.

### Reuse in another workbook

Create one blank Power Query query per file. Use the exact name in the first column. Copy each file into its own Advanced Editor. Keep functions as connections. The self-contained test query is optional.

| Query | File | Purpose |
|---|---|---|
| fnIsMissing | [M](06_custom_functions/fnIsMissing.pq) | Recognize null, empty text and whitespace. Keep zero and false. |
| fnFindMissingValues | [M](04_data_validation/fnFindMissingValues.pq) | Return rows whose chosen field is missing. Requires fnIsMissing. |
| fnAddUniqueLookup | [M](05_merging_joining/fnAddUniqueLookup.pq) | Preserve the original rows and add a single lookup value and its status. Requires fnIsMissing. |
| Example | [M](../case_studies/sales_operations_automation/example.pq) | Run the two-line example after creating the functions. |

For a workbook that already has queries named `stg_Sales` and `stg_Notes`, use this expression in a new blank query.

```powerquery
fnAddUniqueLookup(stg_Sales, stg_Notes, "LineID", "LineID", "Note", "Note")
```

The six arguments are the input table, lookup table, input key, lookup key, value to retrieve and new output column. Set the output type to match your data after the join. A separate check for blank sales keys is `fnFindMissingValues(stg_Sales, "LineID")`.

| MatchStatus | Meaning | Output |
|---|---|---|
| MATCHED | One lookup record | Its value, possibly null |
| NO_MATCH | Key present, no matching row | null |
| MISSING_KEY | Missing input key | null |
| DUPLICATE | Several matching lookup records | null |

### Two-line example

| Product | LineID | Net sales | Note |
|---|---|---:|---|
| P-001 | SO-202501-004-01 | €98.45 | null |
| P-005 | SO-202501-004-02 | €321.75 | Confirm delivery date |

The two rows total €420.20. A second note on the P-005 line must leave the total unchanged and return DUPLICATE on that line. Fix the notes at their source.

### Scope and limits

- Text keys are trimmed for matching. Matching is case-sensitive. Preserve leading zeros at import. Numeric keys trigger an error. Missing keys cannot match.
- Reserve the names `__JoinKey`, `__Matches` and `MatchStatus` in the input table and `__JoinKey` in the lookup table. Use a fresh name for the output.
- Existing duplicate sales lines stay in the input. Check primary-key uniqueness separately before publishing totals. Use a separate left anti join to find orphan notes.
- The check query embeds copies of the functions. If you edit a function, replace its embedded copy before rerunning this snapshot. Source files are independent of Excel after the initial paste.
- The original [Excel Sales Operations project](https://github.com/pasxalisag/excel-sales-operations-automation) supplied the workflow and synthetic data. This is a generalized implementation. The sample values were checked independently in Python. Run the M tests in Excel before relying on them.

### Control values

| Period | Lines | Units | Net sales in cents |
|---|---:|---:|---:|
| Jan–Feb | 24 | 165 | 305950 |
| Jan–Mar | 36 | 251 | 490125 |

The tests use whole cents so a one-cent difference is visible. The final March case still expects one note.

## 02 · Report exceptions from multiple checks

An order line is missing two IDs. A different line has two delivery notes. Which rows does the operator need to fix? This example reports three exceptions across two checks. It keeps both notes visible without adding rows to the sales table.

### Run in a blank Excel workbook

Create one **Blank Query** per row, in order. Open **Home → Advanced Editor**, replace the placeholder with the linked file contents, and name each query exactly as shown. Keep the function as a connection. The test and example call that function directly and use in-memory data.

| Query name | File | Expected preview |
|---|---|---|
| `fnBuildExceptions` | [Function](06_custom_functions/fnBuildExceptions.pq) | Five parameters. No manual invocation needed. |
| `test_fnBuildExceptions` | [12 checks](08_testing/test_fnBuildExceptions.pq) | 12 rows, all `PASS`. The seventh check expects `null`. |
| `example_Exceptions` | [Sales and notes](../case_studies/sales_operations_automation/exception_reporting.pq) | 3 rows, 10 columns. |

The 20 checks in recipe 01 remain separate. Rerun both test queries after changing the code they exercise.

### Read the result

| Severity | QualityCheck | LineID | Field | Note |
|---|---|---|---|---|
| CRITICAL | Missing Required IDs | SO-202501-005-01 | CustomerID, ProductID | null |
| WARNING | Duplicate Note Line IDs | SO-202501-004-02 | LineID | Confirm delivery date |
| WARNING | Duplicate Note Line IDs | SO-202501-004-02 | LineID | Second delivery confirmation |

Each flagged input row produces one exception. Both warning rows carry `Occurrences = 2` because they share a key. Count rows for the warning total. Summing that column would double-count the group. In the sales workbook, a critical issue blocks publication and a warning leaves sales visible. The workbook controls enforce that policy. The function only labels rows.

**Try a recovery test.** Remove the second note and the comma separating the two note rows. One critical row should remain. Replace the two missing IDs on the first sales row with `"C-007"` and `"P-001"`. The result should now have zero rows and retain all ten columns.

### Reuse the formatter

Pass a table of rows already flagged by a check, then its name, severity, field name and source label. For example, an inventory check can map its source key to the shared output schema before formatting.

```powerquery
let
    Flagged = #table({"MovementID", "Units"}, {{"M-001", -5}}),
    Mapped = Table.RenameColumns(Flagged, {{"MovementID", "LineID"}}),
    Result = fnBuildExceptions(Mapped, "Negative units", "CRITICAL", "Units", "Inventory")
in
    Result
```

- The output schema is sales-oriented. Map the source key to `LineID` and optional context to `OrderID` and `Source.Name`. Unavailable context becomes `null`.
- Use the exact source field name. A missing column can look like a blank value. Check required input columns separately. Passing `MissingFields` uses that text as the field description and leaves `InvalidValue` blank.
- Text conversion uses `el-GR`. Conversion failures appear as `[ERROR]`. Keep the original typed data for calculations.
- Expand grouped note lists before calling the function. If both columns exist, `Notes` takes precedence over `Note`. Supply numeric counts in `Occurrences`.
- The example covers two of the nine checks in the [sales workbook](https://github.com/pasxalisag/excel-sales-operations-automation/tree/d18d423). It does not read or modify that workbook.

## 03 · Decide whether a sales report can be published

A missing customer reference blocks publication. An inactive product needs review but leaves sales visible. Keep the decision separate from the exception list so operators still see every warning.

1. In a blank workbook create [fnQualityGate](06_custom_functions/fnQualityGate.pq) as a connection-only blank query with that exact name. Paste the source into the Power Query Advanced Editor.
2. Create [test_fnQualityGate](08_testing/test_fnQualityGate.pq) the same way. Expect ten PASS results. A PASS on the failed critical case means the gate correctly returned false.
3. In a copy of the sales workbook, after adding the function, try this expression in a separate blank query.

```powerquery
fnQualityGate(ctl_QualityResults, Table.RowCount(raw_Sales))
```

The function accepts a table with Severity and Status plus a count of sales rows. It requires positive volume, known severities, at least one critical rule and PASS for every critical rule. It rejects missing columns and evaluation failures inside the decision. A WARNING alone cannot establish readiness.

Keep the detail report available when publication is blocked. Validate the rule inventory separately because a missing critical rule cannot be inferred from the remaining rows. Time a loaded output after reopening Excel when comparing implementations. A connection-only preview may perform less work.

This standalone exercise models the workbook policy. The tests use in-memory fixtures and do not read external files.

### Read the test results

| Sales rows | Rule outcomes | Ready |
|---:|---|---|
| 24 | Critical PASS and warning FAIL | true |
| 24 | Critical PASS and critical FAIL | false |
| 24 | Only warnings, even if they pass | false |
| 0 | All critical rules pass | false |

The [sales workbook at 6ffbb7c](https://github.com/pasxalisag/excel-sales-operations-automation/tree/6ffbb7c) uses eight critical checks and six warnings. This function accepts other rule sets too. Use exact uppercase labels and a row count from the unfiltered source. A count from an output already gated by this decision would create a circular dependency.
