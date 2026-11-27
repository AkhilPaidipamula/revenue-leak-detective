# Revenue Leak Detective — architecture and access

Revenue Leak Detective is a local batch analytics project for synthetic Indian e-commerce data. The analyst runs the pipeline, validates its totals, and shares selected reports with reviewers.

## How data reaches the dashboards

```mermaid
flowchart TD
    CSV["Nine business CSVs and data dictionary"] --> PY["Python audit and aggregation"]
    CSV --> IMPORT["SQL Server import"]
    IMPORT --> DB["SQL Server tables"]
    DB --> TSQL["T-SQL business queries"]
    PY --> EX["Processed reporting tables"]
    EX --> CHECK["Independent KPI checks"]
    DB --> CHECK
    CSV --> SQLITE["In-memory SQLite checks"]
    SQLITE --> CHECK
    EX --> BUILD["Report builder"]
    BUILD --> BI["Power BI import model and report"]
    BUILD --> HTML["Offline HTML dashboard"]
```

## How to follow one number

For delivered product profit, the Python pipeline joins items to their order headers, selects delivered orders, and sums line profit. The SQL product-margin query independently performs the same aggregation. The report builder packages the processed figures into the Power BI model and HTML dashboard. Viewing either report uses its embedded snapshot. Refresh the source extracts and rebuild the report to reflect changed CSVs.

| Responsibility | Entry point |
|---|---|
| Create SQL Server tables | `sql/01_database_setup/01_create_database.sql` |
| Import CSVs in one transaction | `python/src/import_sqlserver.py` |
| Audit source records and produce analytical extracts | `python/src/pipeline.py` |
| Investigate revenue, customers and operations | `sql/02_data_quality/` through `sql/07_delivery_analysis/` |
| Reconcile SQL totals with pandas and verify embedded extracts | `python/src/validate.py` (SQLite by default, SQL Server with `--sqlserver`) |
| Build the Power BI and offline HTML reports | `python/src/build_report.py` |

## Authentication and access

- **Repository contributors.** GitHub controls who may push changes through account authentication and repository permissions. The Git commit author name and email identify the author in history.
- **Database analysts.** The importer and SQL Server validation mode connect through ODBC using `Trusted_Connection=yes`. SQL Server authenticates the Windows identity running the process and checks its database permissions. Setup requires permission to create the database and tables. The importer reads and inserts records. The validator reads analytical data. The connection strings contain no database password.
- **Local development connection.** The SQL Server scripts use `TrustServerCertificate=yes` for the local instance. For a remote deployment, configure a trusted server certificate and enable certificate validation.
- **Report viewers.** The local dashboard is a self-contained HTML file. A recipient with a copy can view its embedded data offline. Repository visibility controls access to the hosted files. Distribution of a downloaded copy is a separate decision.
- **Future private deployment.** If a business requires named viewer access, publish to a managed reporting service with authenticated sharing and restrict access to approved users or groups. Keep downloadable copies and their embedded data within the same intended audience.

## Verification status

The packaged project includes portable SQLite-to-pandas checks and checks of the Power BI model extracts. Live SQL Server Windows authentication and Power BI Desktop rendering require acceptance testing on the target machine. To identify the account for an SSMS Windows Authentication session, run `SELECT ORIGINAL_LOGIN() AS login_name, DB_NAME() AS database_name;` in the project database. To exercise the Python connection itself, run `python python/src/validate.py --sqlserver` after importing the data and generating the processed extracts.
