# Seller Data Quality Audit Dashboard

## Project overview
A portfolio analytics project using a **synthetic dataset of 5,000 seller catalog review records**. SQL in Databricks is used to inspect and analyze the CSV, and Power BI is used to present catalog quality and operational metrics.

## Tools
- Databricks SQL (Free Edition)
- SQL
- Microsoft Power BI
- CSV

## Dataset
`Dataset/seller_raw.csv` contains 5,000 synthetic records and 13 fields: Seller_ID, ASIN, Queue, Category, Brand, Product_Name, Review_Date, Audit_Score, Defect_Type, Compliance_Status, TAT_Hours, Productivity, and Reviewer.

## Workflow
1. **Raw/Bronze concept:** uploaded the source CSV to a Databricks Unity Catalog Volume and queried the raw file.
2. **Cleaning/Silver concept:** standardized column names through SQL aliases, safely cast dates and numeric fields, excluded the CSV header row from analysis, and checked missing brands, low audit scores, compliance failures, defects, and repeated ASINs.
3. **Reporting/Gold concept:** calculated overall KPIs and grouped metrics by queue, month, reviewer, category, seller, and compliance status.
4. **Visualization:** built an interactive Power BI report with KPI cards, queue/category performance, monthly trend, defect distribution, compliance, reviewer productivity, and slicers.

> **Implementation note:** In the Databricks Free Edition SQL Warehouse used for this portfolio project, persistent `CREATE TABLE` operations were not supported in the selected workspace/catalog. Therefore, the Bronze–Silver–Gold layers are documented as a logical Medallion workflow and demonstrated through SQL queries over the uploaded CSV; persistent Delta Bronze/Silver/Gold tables were not created.

## Dashboard preview
See [`Screenshots/Dashboard.png`](Screenshots/Dashboard.png).

## Repository contents
- `Dataset/` — synthetic source dataset.
- `SQL/Data_Quality_Analysis.sql` — SQL analysis queries. Update the Volume path at the top if your upload path differs.
- `PowerBI/` — place your locally saved `.pbix` report here.
- `Screenshots/` — dashboard preview.

## Disclaimer
This is a learning and portfolio project using synthetic data. It is not actual Amazon seller, customer, or employee data and does not represent measured improvements in a live production environment.
