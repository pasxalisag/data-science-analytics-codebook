# Data Science & Analytics Codebook

A growing collection of reusable code, analytical methods,
validation routines and practical solutions for data science,
business intelligence and reporting automation.

The codebook is developed alongside hands-on projects,
with an emphasis on reproducibility, maintainability
and business applications.

## Objectives

- Build reusable solutions for common analytical problems.
- Standardize data preparation and validation workflows.
- Document implementation methods and limitations.
- Reduce development time across recurring analytical tasks.
- Maintain tested examples for future projects.
- Connect technical implementation with business requirements.

## Available Modules

| Module | Topics | Status |
|---|---|---|
| [Power Query](power_query/README.md) | Data validation, custom functions, safe merging and testing | Available |
| [Case Studies](case_studies/) | Practical applications of reusable techniques | Available |

## Planned Modules

| Module | Scope |
|---|---|
| Python | Data processing, automation and reusable functions |
| SQL | Data extraction, joins, CTEs and window functions |
| Excel | Formulas, reporting templates and automation |
| Power BI | Data modeling, DAX and interactive reporting |
| R | Statistical computing and analysis |
| Statistics | Descriptive and inferential statistics |
| Machine Learning | Regression, classification and clustering |
| Time Series | Forecasting and temporal validation |
| Templates | Reusable analytical and reporting workflows |

## Reusable Functions

### Power Query M

| Function | Description |
|---|---|
| [fnIsMissing](power_query/06_custom_functions/fnIsMissing.pq) | Detect null, empty and whitespace-only values |
| [fnFindMissingValues](power_query/04_data_validation/fnFindMissingValues.pq) | Identify records with missing values in a specified column |
| [fnAddUniqueLookup](power_query/05_merging_joining/fnAddUniqueLookup.pq) | Attach lookup values while preventing row multiplication from duplicate matches |

## Testing and Validation

Reusable functions are accompanied by test cases covering
expected behavior, edge cases and potential data quality issues.

| Test Suite | Test Cases | Passed | Failed |
|---|---:|---:|---:|
| [Power Query Validation and Lookup Tests](power_query/08_testing/RunChecks.pq) | 20 | 20 | 0 |

The initial test suite was executed successfully in Microsoft
Excel Power Query using synthetic test data.

## Case Studies

### Sales Operations Automation

A practical implementation of automated sales data integration,
manual note preservation and data quality monitoring.

Key techniques include:

- Folder-based data ingestion
- Dynamic source paths
- Data type management
- Missing value detection
- Duplicate identification
- Referential integrity checks
- Duplicate-safe data merging
- Automated reconciliation
- Conditional KPI publication

[View the codebook example](case_studies/sales_operations_automation/example.pq)

[View the original project](https://github.com/pasxalisag/excel-sales-operations-automation)

## Getting Started

1. Select the relevant module.
2. Review its documentation and requirements.
3. Examine the example inputs and expected outputs.
4. Run the available tests.
5. Adapt the implementation to your dataset and business rules.

Each module documents its own dependencies and usage instructions.

## Development Principles

- Reusability
- Readability
- Reproducibility
- Data integrity
- Explicit error handling
- Independent validation
- Practical business relevance

## Data Policy

Examples and test cases use synthetic data.
Confidential business information and private client datasets
must remain outside the repository.

## Development Status

This repository is under active development.

New techniques are added progressively as they are implemented,
tested and documented through practical analytical projects.

## Author

**Paschalis Angelopoulos**

Data Science | Business Intelligence | Data Quality | Automation

[GitHub Profile](https://github.com/pasxalisag)