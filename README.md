# Data Science & Analytics Codebook
## 01 · Preserve sales lines when attaching notes

A sales coordinator needs one delivery note on one product line. Joining by order would attach it to the wrong product as well. Expanding two matching notes would count revenue twice. This recipe uses a stable line key and attaches a value only when exactly one row matches.

### Run the checks in Excel

1. Open a blank workbook. Select **Data → Get Data → From Other Sources → Blank Query**.
2. Open [RunChecks.pq](power_query/08_testing/RunChecks.pq) as plain text in VS Code. Copy the entire file into **Home → Advanced Editor**, replacing the placeholder.
3. Select **Done**. Expect 20 rows with `Result = PASS`. Filter for `FAIL` or `ERROR` to investigate. In the two tests that expect a blank note, `null` is intentional.
4. Close the workbook without saving if you only wanted a trial. The query contains its own sample rows and functions. It does not read or modify an external file.

### Reuse in another workbook

Create one blank Power Query query per file. Use the exact name in the first column. Copy each file into its own Advanced Editor. Keep functions as connections. The self-contained test query is optional.

| Query | File | Purpose |
|---|---|---|
| fnIsMissing | [M](power_query/06_custom_functions/fnIsMissing.pq) | Recognize null, empty text and whitespace. Keep zero and false. |
| fnFindMissingValues | [M](power_query/04_data_validation/fnFindMissingValues.pq) | Return rows whose chosen field is missing. Requires fnIsMissing. |
| fnAddUniqueLookup | [M](power_query/05_merging_joining/fnAddUniqueLookup.pq) | Preserve the original rows and add a single lookup value and its status. Requires fnIsMissing. |
| Example | [M](case_studies/sales_operations_automation/example.pq) | Run the two-line example after creating the functions. |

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
