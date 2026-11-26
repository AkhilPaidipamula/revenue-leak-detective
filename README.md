# Revenue Leak Detective
**E-commerce revenue, customer behavior and operational intelligence**

A portfolio investigation of a synthetic Indian retailer. Orders span 1 January 2023 to 31 December 2025. The business question is where to focus first: recovering failed sales, protecting product margin, or improving delivery reliability.

## First look
1. Extract the entire ZIP in File Explorer. Keep the folders together.
2. Double-click **powerbi/Dashboard.html** for the interactive offline edition. Choose a page and change the filter. Hover a bar or trend point for the exact value. Expand the source rows to inspect the numbers. Amounts marked ₹m are millions of rupees; divide millions by ten for crores.
3. Read **reports/executive_summary/Decision_brief.pdf** and **reports/insights/Findings.md**. Open **presentation/Revenue_Leak_Detective.pptx** for the interview deck.
4. On Windows, open **powerbi/Detective.pbip** in Power BI Desktop, then select **Home → Refresh**. The model includes compressed extracts and needs no CSV paths or SQL credentials. In Desktop versions with preview features, enable Power BI Project and enhanced report format (PBIR) support if prompted, then restart Desktop. Save a local PBIX using **File → Save As** if desired. See **powerbi/Validation.md** for the acceptance checks.
5. Follow the phases below to reproduce the project. Each checkpoint gives you a result to compare before moving on.

## What is verified
All ten inputs are included unchanged. Every business-table primary key and referenced ID was checked. Four notebook files contain actual code outputs. Fourteen independent SQL totals were evaluated against the raw records in SQLite and compared with pandas to within ₹0.01. Each Power BI model extract was decoded and compared with its source analysis table. The report files were checked against Microsoft's JSON schemas. SQL Server execution, DAX engine results, and Power BI Desktop rendering require Windows-side acceptance. Screenshots identify the offline dashboard edition.

## Phase 1 · Scope and grains
Open **data/processed/inventory.csv** for source sizes and SHA-256 hashes. Use **data/raw/data_dictionary.csv** for supplied field definitions. Keep the raw files read-only in your workflow. The folders follow the project phases; **python/src** contains the repeatable processing, import, validation and report-build programs.

| Business question | Unit of analysis | KPI and denominator |
|---|---|---|
| How much booked activity reached delivery? | Order | Delivered final_amount / all final_amount |
| Where did selling price fall below cost? | Delivered order line | Sum of negative line profits in absolute rupees; gross margin = sum(profit) / sum(item_revenue) |
| Which customers returned to buy? | Customer | Customers with ≥2 delivered orders / customers with ≥1 |
| Do campaigns generate delivered value? | Campaign | Linked delivered final_amount / estimated media cost; click conversion = linked orders / estimated clicks |
| How much was refunded? | Payment or return request | Payment-ledger refunds and item-register amounts reported separately |
| How often are deliveries late? | Shipment with actual date | Actual after expected / dated shipments |
| Is lateness associated with ratings? | Reviewed order linked to a dated shipment | One mean review score per order, then one mean per timing group |

## Phase 2 · Prepare Python and SQL Server
Use **Command Prompt** in the extracted project root (open the folder in File Explorer, type cmd in the address bar and press Enter). These instructions use Python 3.12 and Windows authentication.
 
```bat
py -3.12 -m venv .venv
.venv\Scripts\activate.bat
python -m pip install -r requirements.txt
```

1. In SQL Server Management Studio connect to your local SQL Server instance. Open **sql/01_database_setup/01_create_database.sql** and press **F5**. Expect a database called RevenueLeakDetective. Refresh Object Explorer and inspect its ten tables.
2. Install Microsoft ODBC Driver 18 for SQL Server if your machine lacks it. In the same Command Prompt set the server name to the one shown in SSMS. This example uses SQL Express. Use localhost for a default local instance.
 
```bat
set "RLD_SQL_SERVER=localhost\SQLEXPRESS"
python python\src\import_sqlserver.py
```

The loader uses a single transaction. A failed import rolls back its inserts. It refuses to append to populated tables. If the import already succeeded, go straight to validation. Check the printed counts against inventory.csv.
3. In SSMS select **RevenueLeakDetective** in the database dropdown. Open and execute each file under **sql/02_data_quality** in numeric order. The inventory checks compare expected and actual counts, the reference checks look for missing parent records, and the profiles show distinct and missing values. Review **reports/insights/Methodology.md** for known exceptions. Run the Python pipeline below to reproduce the more detailed raw-file checks.
 
```bat
python python\src\pipeline.py
python python\src\validate.py --sqlserver
```

The second command compares live database results against the reporting extracts and writes **data/processed/live_sqlserver_checks.csv**. All rows should be True. To reproduce the portable SQL checks with SQLite, run the same command without --sqlserver.

## Phase 3 · Run the business queries
Open each named file under **sql**, keep RevenueLeakDetective selected, then press **F5**. Each file is an independent analysis.

| File (folder number) | Decision and method | Expected result / check |
|---|---|---|
| 01_monthly_revenue (03) | Size the order-status bridge; LAG computes monthly delivered growth | 36 months; booked = delivered + exposure + open |
| 02_product_margin (03) | Rank products by delivered profit within each state | Sum profit to ₹158.63m; never add margin percentages |
| 03_payment_bridge (03) | Compare recorded collections and the two refund ledgers | 100,000 payments overall; zero successful collection mismatches above one paisa |
| 01_rfm (04) | Select a win-back population from delivered history | 25,000 customer rows; 3,151 have no delivered order |
| 02_cohort (04) | Compare activity at the same time since first purchase | Every cohort starts at 100%; later months count unique buyers |
| 01_campaigns (05) | Compare channels using weighted conversion and ROAS | Attributed order counts and booked values reconcile to campaigns |
| 01_returns (06) | Prioritize return reasons; keep order and request denominators separate | 12,075 requests overall, 6,681 orders with Returned header status |
| 01_delivery_experience (07) | Compare reviewed orders by timing and method | 87,360 dated shipments; 54,363 have a review |

## Phase 4 · Explore the notebooks
```bat
jupyter lab python\notebooks
```
Open each numbered notebook and choose **Run → Run All Cells**. 01 checks nulls, duplicate keys and extreme values. 02 compares month-on-month movement and price-floor scenarios. 03 compares similarly mature customer cohorts. 04 tests the review-score difference and inspects the payment and marketing records. Every notebook states its grain and has a validation check or denominator. Use the embedded output to compare a fresh run.

## Phase 5 · Explore Power BI
The seven named report pages cover executive results, profit, customers, products and regions, campaigns, returns, and delivery. Each page has a local slicer and hover values. On **Product & Regional Performance**, right-click a category bar and choose **Drill through → Category detail** for the state breakdown. Use the Desktop page tabs to navigate back. The tables are page-specific aggregates; the customer page is a full-period snapshot. The full cohort analysis is in notebook 03.

After any changes to source data, run these commands in order. Close the Power BI project before rebuilding its source.
```bat
python python\src\pipeline.py
python python\src\build_report.py
python python\src\validate.py
```
Reopen Desktop and Refresh. The builder replaces the generated report definition and offline companion; preserve any manual report edits separately before rebuilding.

## Phases 6 and 7 · Explain and present
Read the decision brief, inspect the evidence tables cited in Findings.md, and present the slide deck. Use **reports/Interview.md** for resume bullets and practice questions. Screenshots in **powerbi/screenshots** show the offline edition. When you verify the report locally, capture the Desktop pages for your own portfolio.

## Repository map
- **data/raw** — nine business tables and one data dictionary
- **data/processed** — quality results, analytical extracts, RFM, cohort activity and validation
- **sql/01…07** — database setup, audits and independent business queries
- **python/notebooks** and **python/src** — executed analysis and reproducible programs
- **powerbi** — Desktop project, offline viewer, DAX, validation steps and images
- **reports** and **presentation** — findings, assumptions, executive brief, interview preparation and slides
