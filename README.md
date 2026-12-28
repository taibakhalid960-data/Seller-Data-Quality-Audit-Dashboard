# Seller Data Quality Audit Dashboard

## Project Overview

The **Seller Data Quality Audit Dashboard** is an end-to-end data analytics project designed to analyze seller catalog data, identify data quality issues, monitor compliance, and evaluate operational performance.

The project uses SQL and Databricks for data analysis and transformation, along with Power BI to develop an interactive dashboard that converts raw seller data into meaningful business insights.

## Project Objectives

- Identify missing product attributes and data quality issues.
- Detect duplicate product listings.
- Analyze taxonomy mismatches and compliance defects.
- Monitor audit scores and reviewer productivity.
- Evaluate queue-wise and category-wise performance.
- Track monthly review trends and operational metrics.

## Technology Stack

| Technology | Purpose |
|---|---|
| SQL | Data analysis and transformations |
| Databricks | Data ingestion and SQL-based analysis |
| Power BI | Interactive dashboard and visualization |
| CSV | Dataset storage |

## Dataset Description

The project uses a synthetic dataset containing **5,000 seller catalog records**.

### Key Columns

- Seller_ID
- ASIN
- Queue
- Category
- Brand
- Product_Name
- Review_Date
- Audit_Score
- Defect_Type
- Compliance_Status
- TAT_Hours
- Productivity
- Reviewer

## Data Processing Workflow

The project follows the Medallion Architecture concept:

**1. Bronze Layer – Raw Data**
- Ingested the original seller dataset into Databricks.
- Preserved the source data for analysis.

**2. Silver Layer – Data Quality Analysis**
- Analyzed missing product attributes.
- Identified duplicate listings.
- Examined compliance failures.
- Evaluated audit scores and defect patterns.
- Performed queue-wise and reviewer-wise analysis.

**3. Gold Layer – Business Reporting**
- Prepared business-oriented KPI calculations.
- Analyzed monthly performance trends.
- Evaluated category and queue performance.
- Prepared metrics for Power BI reporting.

## Power BI Dashboard Features

The interactive dashboard includes:

### KPI Metrics
- Total Listings
- Average Audit Score
- Average Productivity
- Failed Compliance
- Total Defects

### Visualizations
- Queue Performance Analysis
- Monthly Audit Score Trend
- Category Performance
- Defect Distribution
- Compliance Monitoring
- Reviewer Productivity

### Interactive Filters
- Reviewer
- Queue
- Category

## Key Business Insights

The dashboard helps stakeholders:

- Identify queues with comparatively lower audit scores.
- Monitor recurring catalog defects.
- Track compliance failures.
- Compare reviewer productivity.
- Understand monthly data quality trends.
- Identify categories requiring additional quality checks.

## Project Outcome

Developed an interactive seller data quality reporting solution that demonstrates practical skills in SQL-based analysis, data quality monitoring, KPI development, and Power BI dashboard creation.

## Repository Structure

```text
Seller-Data-Quality-Audit-Dashboard/
│
├── Dataset/
│   └── seller_raw.csv
│
├── SQL/
│   ├── Bronze_Layer.sql
│   ├── Silver_Layer.sql
│   ├── Gold_Layer.sql
│   └── Data_Quality_Analysis.sql
│
├── PowerBI/
│   └── Seller_Data_Quality_Dashboard.pbix
│
├── Screenshots/
│   └── Dashboard.png
│
└── README.md
```

## Skills Demonstrated

- SQL Query Writing
- Data Cleaning and Validation
- Data Quality Analysis
- Root Cause Analysis
- KPI Development
- Databricks
- Power BI
- Data Visualization
- Business Intelligence

## Disclaimer

This project uses a synthetic dataset created for learning and portfolio demonstration purposes. It does not contain actual Amazon seller or employee data.

---

**Author:** Data Analytics Portfolio Project

**Tools:** SQL | Databricks | Power BI
