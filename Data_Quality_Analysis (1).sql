-- Seller Data Quality Audit Dashboard
-- Platform: Databricks SQL (Free Edition)
-- Source: synthetic CSV uploaded to a Unity Catalog Volume
-- IMPORTANT:
-- This workspace used direct CSV queries because persistent CREATE TABLE
-- operations were unavailable in the selected SQL Warehouse. The Bronze /
-- Silver / Gold labels below describe the logical Medallion workflow; they
-- are not claims that physical Delta tables were created.

-- Update this path if your Volume path differs.
-- Source file: /Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv

-- ============================================================
-- BRONZE: inspect source data as ingested (CSV header is row 1)
-- ============================================================
SELECT *
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
LIMIT 10;

-- ============================================================
-- SILVER: standardized clean record set
-- Column mapping: _c0 Seller_ID ... _c12 Reviewer
-- Exclude the CSV header row; cast numeric/date columns safely.
-- This CTE can be reused by replacing the FROM clause in each query.
-- ============================================================
WITH silver_clean AS (
    SELECT
        TRIM(_c0) AS Seller_ID,
        TRIM(_c1) AS ASIN,
        TRIM(_c2) AS Queue,
        TRIM(_c3) AS Category,
        NULLIF(TRIM(_c4), '') AS Brand,
        TRIM(_c5) AS Product_Name,
        TRY_CAST(_c6 AS DATE) AS Review_Date,
        TRY_CAST(_c7 AS DOUBLE) AS Audit_Score,
        TRIM(_c8) AS Defect_Type,
        TRIM(_c9) AS Compliance_Status,
        TRY_CAST(_c10 AS DOUBLE) AS TAT_Hours,
        TRY_CAST(_c11 AS INT) AS Productivity,
        TRIM(_c12) AS Reviewer
    FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
    WHERE _c0 <> 'Seller_ID'
)
SELECT * FROM silver_clean LIMIT 20;

-- ============================================================
-- SILVER: data quality checks
-- ============================================================

-- 1. Total valid records
WITH silver_clean AS (
    SELECT TRIM(_c0) Seller_ID, TRIM(_c1) ASIN, TRIM(_c2) Queue,
           TRIM(_c3) Category, NULLIF(TRIM(_c4), '') Brand,
           TRY_CAST(_c6 AS DATE) Review_Date,
           TRY_CAST(_c7 AS DOUBLE) Audit_Score,
           TRIM(_c8) Defect_Type, TRIM(_c9) Compliance_Status,
           TRY_CAST(_c10 AS DOUBLE) TAT_Hours,
           TRY_CAST(_c11 AS INT) Productivity, TRIM(_c12) Reviewer
    FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
    WHERE _c0 <> 'Seller_ID'
)
SELECT COUNT(*) AS Total_Records FROM silver_clean;

-- 2. Missing brand records
SELECT COUNT(*) AS Missing_Brand_Records
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID' AND (_c4 IS NULL OR TRIM(_c4) = '');

-- 3. Compliance failures
SELECT COUNT(*) AS Failed_Compliance_Records
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID' AND _c9 = 'Failed';

-- 4. Low audit score records (threshold: below 95)
SELECT COUNT(*) AS Low_Audit_Score_Records
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID' AND TRY_CAST(_c7 AS DOUBLE) < 95;

-- 5. Defect distribution (No Defect excluded from defect count)
SELECT _c8 AS Defect_Type, COUNT(*) AS Record_Count
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID' AND _c8 <> 'No Defect'
GROUP BY _c8
ORDER BY Record_Count DESC;

-- 6. Duplicate ASINs (report duplicates; do not delete blindly because
-- multiple seller records may legitimately reference the same ASIN)
SELECT _c1 AS ASIN, COUNT(*) AS Listing_Count
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID'
GROUP BY _c1
HAVING COUNT(*) > 1
ORDER BY Listing_Count DESC;

-- ============================================================
-- GOLD: business-ready KPI queries
-- ============================================================

-- 7. Overall KPI summary
SELECT
    COUNT(*) AS Total_Listings,
    ROUND(AVG(TRY_CAST(_c7 AS DOUBLE)), 2) AS Average_Audit_Score,
    ROUND(AVG(TRY_CAST(_c11 AS DOUBLE)), 2) AS Average_Productivity,
    SUM(CASE WHEN _c9 = 'Failed' THEN 1 ELSE 0 END) AS Failed_Compliance,
    SUM(CASE WHEN _c8 <> 'No Defect' THEN 1 ELSE 0 END) AS Total_Defects,
    SUM(CASE WHEN _c4 IS NULL OR TRIM(_c4) = '' THEN 1 ELSE 0 END) AS Missing_Brand
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID';

-- 8. Queue performance
SELECT
    _c2 AS Queue,
    COUNT(*) AS Total_Reviews,
    ROUND(AVG(TRY_CAST(_c7 AS DOUBLE)), 2) AS Average_Audit_Score,
    ROUND(AVG(TRY_CAST(_c11 AS DOUBLE)), 2) AS Average_Productivity,
    ROUND(AVG(TRY_CAST(_c10 AS DOUBLE)), 2) AS Average_TAT_Hours
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID'
GROUP BY _c2
ORDER BY Average_Audit_Score DESC;

-- 9. Monthly review trend
SELECT
    DATE_FORMAT(TRY_CAST(_c6 AS DATE), 'yyyy-MM') AS Review_Month,
    COUNT(*) AS Total_Reviews,
    ROUND(AVG(TRY_CAST(_c7 AS DOUBLE)), 2) AS Average_Audit_Score
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID'
GROUP BY DATE_FORMAT(TRY_CAST(_c6 AS DATE), 'yyyy-MM')
ORDER BY Review_Month;

-- 10. Monthly defect trend
SELECT
    DATE_FORMAT(TRY_CAST(_c6 AS DATE), 'yyyy-MM') AS Review_Month,
    COUNT(*) AS Total_Defects
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID' AND _c8 <> 'No Defect'
GROUP BY DATE_FORMAT(TRY_CAST(_c6 AS DATE), 'yyyy-MM')
ORDER BY Review_Month;

-- 11. Reviewer performance
SELECT
    _c12 AS Reviewer,
    COUNT(*) AS Total_Reviews,
    ROUND(AVG(TRY_CAST(_c7 AS DOUBLE)), 2) AS Average_Audit_Score,
    ROUND(AVG(TRY_CAST(_c11 AS DOUBLE)), 2) AS Average_Productivity
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID'
GROUP BY _c12
ORDER BY Average_Productivity DESC;

-- 12. Category performance
SELECT
    _c3 AS Category,
    COUNT(*) AS Total_Listings,
    ROUND(AVG(TRY_CAST(_c7 AS DOUBLE)), 2) AS Average_Audit_Score
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID'
GROUP BY _c3
ORDER BY Average_Audit_Score DESC;

-- 13. Compliance by queue
SELECT
    _c2 AS Queue,
    _c9 AS Compliance_Status,
    COUNT(*) AS Record_Count
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID'
GROUP BY _c2, _c9
ORDER BY _c2, _c9;

-- 14. Defect type by category
SELECT
    _c3 AS Category,
    _c8 AS Defect_Type,
    COUNT(*) AS Record_Count
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID' AND _c8 <> 'No Defect'
GROUP BY _c3, _c8
ORDER BY Category, Record_Count DESC;

-- 15. Seller-level defect summary
SELECT
    _c0 AS Seller_ID,
    COUNT(*) AS Total_Listings,
    SUM(CASE WHEN _c8 <> 'No Defect' THEN 1 ELSE 0 END) AS Defect_Count,
    ROUND(AVG(TRY_CAST(_c7 AS DOUBLE)), 2) AS Average_Audit_Score
FROM csv.`/Volumes/learning/project/project/Seller_Data_Quality_Dataset_5000.csv`
WHERE _c0 <> 'Seller_ID'
GROUP BY _c0
ORDER BY Defect_Count DESC;
