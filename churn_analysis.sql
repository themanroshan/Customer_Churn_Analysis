-- MySQL 8 or later. Run in the project folder with LOCAL INFILE enabled.
CREATE DATABASE IF NOT EXISTS telecom_churn;
USE telecom_churn;

CREATE TABLE IF NOT EXISTS customers (
    customerID VARCHAR(12) PRIMARY KEY,
    gender VARCHAR(10), SeniorCitizen TINYINT, Partner VARCHAR(3), Dependents VARCHAR(3),
    tenure INT, PhoneService VARCHAR(3), MultipleLines VARCHAR(24), InternetService VARCHAR(16),
    OnlineSecurity VARCHAR(24), OnlineBackup VARCHAR(24), DeviceProtection VARCHAR(24),
    TechSupport VARCHAR(24), StreamingTV VARCHAR(24), StreamingMovies VARCHAR(24),
    Contract VARCHAR(16), PaperlessBilling VARCHAR(3), PaymentMethod VARCHAR(32),
    MonthlyCharges DECIMAL(8,2), TotalCharges DECIMAL(10,2), Churn VARCHAR(3)
);

-- Stage the import so the empty trailing record is excluded before numeric conversion.
CREATE TEMPORARY TABLE incoming AS SELECT * FROM customers LIMIT 0;
LOAD DATA LOCAL INFILE 'Telco_Customer_Churn_Dataset.csv' INTO TABLE incoming
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customerID,gender,@senior,Partner,Dependents,@months,PhoneService,MultipleLines,
 InternetService,OnlineSecurity,OnlineBackup,DeviceProtection,TechSupport,StreamingTV,
 StreamingMovies,Contract,PaperlessBilling,PaymentMethod,@monthly,@total,@churn)
SET SeniorCitizen=NULLIF(@senior,''), tenure=NULLIF(@months,''),
    MonthlyCharges=NULLIF(@monthly,''), TotalCharges=NULLIF(TRIM(@total),''),
    Churn=TRIM(TRAILING '\r' FROM @churn);
INSERT INTO customers SELECT i.* FROM incoming i
WHERE i.customerID <> '' AND NOT EXISTS
    (SELECT 1 FROM customers c WHERE c.customerID=i.customerID);
DROP TEMPORARY TABLE incoming;

-- 1. Check customer IDs and missing lifetime charges.
SELECT COUNT(*) AS customers, COUNT(DISTINCT customerID) AS unique_ids,
       SUM(TotalCharges IS NULL) AS blank_total_charges,
       SUM(TotalCharges IS NULL AND tenure=0) AS blanks_at_zero_months
FROM customers;

-- 2. How many customers and how much monthly billing did churn represent?
SELECT COUNT(*) AS customers, SUM(Churn='Yes') AS customers_lost,
       ROUND(100*AVG(Churn='Yes'),1) AS churn_pct,
       SUM(MonthlyCharges) AS monthly_charges,
       SUM(IF(Churn='Yes',MonthlyCharges,0)) AS monthly_charges_lost,
       ROUND(100*SUM(IF(Churn='Yes',MonthlyCharges,0))/SUM(MonthlyCharges),1) AS charges_lost_pct
FROM customers;

-- 3. Compare contracts.
SELECT Contract, COUNT(*) AS customers, ROUND(100*AVG(Churn='Yes'),1) AS churn_pct
FROM customers GROUP BY Contract ORDER BY churn_pct DESC;

-- 4. Compare tenure bands.
SELECT CASE WHEN tenure<=12 THEN '0-12' WHEN tenure<=24 THEN '13-24'
            WHEN tenure<=48 THEN '25-48' ELSE '49-72' END AS tenure_band,
       COUNT(*) AS customers, ROUND(100*AVG(Churn='Yes'),1) AS churn_pct
FROM customers GROUP BY tenure_band ORDER BY MIN(tenure);

-- 5. Compare internet services.
SELECT InternetService, COUNT(*) AS customers, ROUND(100*AVG(Churn='Yes'),1) AS churn_pct
FROM customers GROUP BY InternetService ORDER BY churn_pct DESC;

-- 6. Compare payment methods.
SELECT PaymentMethod, COUNT(*) AS customers, ROUND(100*AVG(Churn='Yes'),1) AS churn_pct
FROM customers GROUP BY PaymentMethod ORDER BY churn_pct DESC;

-- 7. Compare support coverage among internet subscribers.
SELECT TechSupport, COUNT(*) AS customers, ROUND(100*AVG(Churn='Yes'),1) AS churn_pct
FROM customers WHERE TechSupport IN ('Yes','No') GROUP BY TechSupport;

-- 8. Compare gender groups.
SELECT gender, COUNT(*) AS customers, ROUND(100*AVG(Churn='Yes'),1) AS churn_pct
FROM customers GROUP BY gender;

-- 9. Rank contract and tenure groups with at least 100 customers.
WITH banded AS (
    SELECT Contract, Churn, CASE WHEN tenure<=12 THEN '0-12' WHEN tenure<=24 THEN '13-24'
        WHEN tenure<=48 THEN '25-48' ELSE '49-72' END AS tenure_band FROM customers
)
SELECT Contract, tenure_band, COUNT(*) AS customers,
       ROUND(100*AVG(Churn='Yes'),1) AS churn_pct
FROM banded GROUP BY Contract, tenure_band HAVING COUNT(*)>=100 ORDER BY churn_pct DESC;

-- 10. Size the first-year monthly segment and its active retention audience.
WITH segment AS (
    SELECT *, (Contract='Month-to-month' AND tenure<=12) AS first_year_monthly FROM customers
)
SELECT SUM(first_year_monthly) AS segment_customers,
       ROUND(100*AVG(first_year_monthly),1) AS share_of_base_pct,
       SUM(first_year_monthly AND Churn='Yes') AS segment_lost,
       ROUND(100*SUM(first_year_monthly AND Churn='Yes')/SUM(Churn='Yes'),1) AS share_of_churn_pct,
       SUM(first_year_monthly AND Churn='No') AS active_customers,
       SUM(IF(first_year_monthly AND Churn='No',MonthlyCharges,0)) AS active_monthly_charges
FROM segment;

