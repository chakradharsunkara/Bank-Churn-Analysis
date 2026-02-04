-- ============================================================================
-- BANK CUSTOMER CHURN ANALYSIS - SQL QUERIES
-- Author: Chakradhar Sunkara
-- Date: February 2026
-- Description: Business intelligence queries for customer churn analysis
-- Database: SQLite
-- ============================================================================

-- ============================================================================
-- OVERVIEW QUERIES
-- ============================================================================

-- Query 1: Overall Churn Metrics
-- Purpose: Get high-level overview of customer base and churn rate
SELECT 
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned_Customers,
    COUNT(*) - SUM(Exited) as Retained_Customers,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent,
    ROUND(AVG(Balance), 2) as Avg_Balance,
    ROUND(AVG(EstimatedSalary), 2) as Avg_Salary
FROM customers;


-- Query 2: Churn by Geography
-- Purpose: Identify which countries have the highest churn rates
SELECT 
    Geography,
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent,
    ROUND(AVG(Balance), 2) as Avg_Balance
FROM customers
GROUP BY Geography
ORDER BY Churn_Rate_Percent DESC;


-- Query 3: Gender Analysis
-- Purpose: Compare churn patterns between male and female customers
SELECT 
    Gender,
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent,
    ROUND(AVG(Age), 1) as Avg_Age,
    ROUND(AVG(CreditScore), 0) as Avg_Credit_Score,
    ROUND(AVG(Balance), 2) as Avg_Balance
FROM customers
GROUP BY Gender
ORDER BY Churn_Rate_Percent DESC;


-- ============================================================================
-- PRODUCT ANALYSIS
-- ============================================================================

-- Query 4: Product Analysis - High Risk Products
-- Purpose: Analyze churn by product category and identify problematic patterns
SELECT 
    Product_Category,
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent,
    ROUND(AVG(Complain) * 100, 2) as Complaint_Rate_Percent,
    ROUND(AVG("Satisfaction Score"), 2) as Avg_Satisfaction,
    ROUND(AVG(IsActiveMember) * 100, 2) as Active_Member_Percent
FROM customers
GROUP BY Product_Category
ORDER BY Churn_Rate_Percent DESC;


-- Query 5: Number of Products Detailed Breakdown
-- Purpose: Deep dive into churn by number of products
SELECT 
    NumOfProducts,
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned,
    COUNT(*) - SUM(Exited) as Retained,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent,
    ROUND(AVG(Balance), 2) as Avg_Balance
FROM customers
GROUP BY NumOfProducts
ORDER BY NumOfProducts;


-- ============================================================================
-- DEMOGRAPHIC SEGMENTATION
-- ============================================================================

-- Query 6: Age Group Churn Analysis
-- Purpose: Identify which age groups are most at risk
SELECT 
    Age_Group,
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent,
    ROUND(AVG(Balance), 2) as Avg_Balance,
    ROUND(AVG(NumOfProducts), 2) as Avg_Num_Products
FROM customers
GROUP BY Age_Group
ORDER BY 
    CASE Age_Group
        WHEN '<30' THEN 1
        WHEN '30-40' THEN 2
        WHEN '40-50' THEN 3
        WHEN '50-60' THEN 4
        WHEN '60+' THEN 5
    END;


-- Query 7: Combined Demographics Analysis
-- Purpose: Segment analysis by geography, gender, and age
SELECT 
    Geography,
    Gender,
    Age_Group,
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent
FROM customers
GROUP BY Geography, Gender, Age_Group
HAVING COUNT(*) >= 10
ORDER BY Churn_Rate_Percent DESC
LIMIT 20;


-- ============================================================================
-- BEHAVIORAL ANALYSIS
-- ============================================================================

-- Query 8: Complaint Impact on Churn
-- Purpose: Measure the impact of complaints on customer retention
SELECT 
    CASE 
        WHEN Complain = 1 THEN 'Has Complaint'
        ELSE 'No Complaint'
    END as Complaint_Status,
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent,
    ROUND(AVG("Satisfaction Score"), 2) as Avg_Satisfaction,
    ROUND(AVG(Balance), 2) as Avg_Balance
FROM customers
GROUP BY Complain
ORDER BY Churn_Rate_Percent DESC;


-- Query 9: Active vs Inactive Members
-- Purpose: Compare churn between active and inactive members
SELECT 
    CASE 
        WHEN IsActiveMember = 1 THEN 'Active Member'
        ELSE 'Inactive Member'
    END as Member_Status,
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent,
    ROUND(AVG(Tenure), 1) as Avg_Tenure_Years,
    ROUND(AVG(Balance), 2) as Avg_Balance
FROM customers
GROUP BY IsActiveMember
ORDER BY Churn_Rate_Percent DESC;


-- Query 10: Balance Category Analysis
-- Purpose: Analyze churn by customer balance levels
SELECT 
    Balance_Category,
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent,
    ROUND(AVG(Balance), 2) as Avg_Balance
FROM customers
GROUP BY Balance_Category
ORDER BY 
    CASE Balance_Category
        WHEN 'Zero' THEN 1
        WHEN 'Low' THEN 2
        WHEN 'Medium' THEN 3
        WHEN 'High' THEN 4
    END;


-- ============================================================================
-- REVENUE IMPACT ANALYSIS
-- ============================================================================

-- Query 11: Revenue Impact by Geography
-- Purpose: Calculate financial impact of churn in each country
SELECT 
    Geography,
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned_Customers,
    ROUND(SUM(CASE WHEN Exited = 1 THEN Balance ELSE 0 END), 2) as Total_Lost_Balance,
    ROUND(AVG(CASE WHEN Exited = 1 THEN Balance ELSE 0 END), 2) as Avg_Churned_Balance
FROM customers
GROUP BY Geography
ORDER BY Total_Lost_Balance DESC;


-- Query 12: High-Value Customer Churn
-- Purpose: Identify churn among high-balance customers
SELECT 
    CASE 
        WHEN Balance >= 200000 THEN 'Very High (200K+)'
        WHEN Balance >= 150000 THEN 'High (150K-200K)'
        WHEN Balance >= 100000 THEN 'Medium-High (100K-150K)'
        WHEN Balance > 0 THEN 'Low-Medium (<100K)'
        ELSE 'Zero Balance'
    END as Balance_Segment,
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent,
    ROUND(SUM(CASE WHEN Exited = 1 THEN Balance ELSE 0 END), 2) as Revenue_Lost
FROM customers
GROUP BY Balance_Segment
ORDER BY Revenue_Lost DESC;


-- ============================================================================
-- RISK IDENTIFICATION
-- ============================================================================

-- Query 13: High Risk Customer Identification (Advanced)
-- Purpose: Identify high-risk customer segments for targeted retention
SELECT 
    Geography,
    Gender,
    Age_Group,
    Product_Category,
    COUNT(*) as High_Risk_Count,
    SUM(Exited) as Already_Churned,
    COUNT(*) - SUM(Exited) as At_Risk_Now,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent
FROM customers
WHERE Is_High_Risk = 1
GROUP BY Geography, Gender, Age_Group, Product_Category
HAVING COUNT(*) >= 10
ORDER BY Churn_Rate_Percent DESC
LIMIT 15;


-- Query 14: Multi-Factor Risk Analysis (Advanced CTE)
-- Purpose: Segment customers by combined risk factors for targeted retention
WITH RiskSegments AS (
    SELECT 
        *,
        CASE 
            WHEN Geography = 'Germany' AND Gender = 'Female' AND Age_Group IN ('40-50', '50-60')
            THEN 'Critical Risk'
            WHEN Complain = 1 OR NumOfProducts >= 3
            THEN 'High Risk'
            WHEN IsActiveMember = 0 OR Balance = 0
            THEN 'Medium Risk'
            ELSE 'Low Risk'
        END as Risk_Segment
    FROM customers
)
SELECT 
    Risk_Segment,
    COUNT(*) as Total_Customers,
    SUM(Exited) as Churned,
    ROUND(AVG(Exited) * 100, 2) as Churn_Rate_Percent,
    ROUND(AVG(Balance), 2) as Avg_Balance
FROM RiskSegments
GROUP BY Risk_Segment
ORDER BY Churn_Rate_Percent DESC;


-- Query 15: At-Risk Customers Still Active (Action List)
-- Purpose: Generate actionable list of current high-risk customers
SELECT 
    Geography,
    Gender,
    Age,
    Tenure,
    Balance,
    NumOfProducts,
    IsActiveMember,
    Complain,
    "Satisfaction Score"
FROM customers
WHERE Exited = 0 
    AND Is_High_Risk = 1
    AND Balance > 0
ORDER BY Balance DESC
LIMIT 100;


-- ============================================================================
-- SUMMARY STATISTICS
-- ============================================================================

-- Query 16: Executive Summary Dashboard Query
-- Purpose: One-stop query for executive dashboard
SELECT 
    'Total Customers' as Metric, 
    CAST(COUNT(*) as TEXT) as Value
FROM customers
UNION ALL
SELECT 
    'Churned Customers', 
    CAST(SUM(Exited) as TEXT)
FROM customers
UNION ALL
SELECT 
    'Churn Rate (%)', 
    CAST(ROUND(AVG(Exited) * 100, 2) as TEXT)
FROM customers
UNION ALL
SELECT 
    'Avg Customer Balance ($)', 
    CAST(ROUND(AVG(Balance), 2) as TEXT)
FROM customers
UNION ALL
SELECT 
    'Total Revenue at Risk ($)', 
    CAST(ROUND(SUM(CASE WHEN Exited = 1 THEN Balance ELSE 0 END), 2) as TEXT)
FROM customers
UNION ALL
SELECT 
    'High Risk Customers', 
    CAST(SUM(CASE WHEN Is_High_Risk = 1 AND Exited = 0 THEN 1 ELSE 0 END) as TEXT)
FROM customers;


-- ============================================================================
-- END OF QUERIES
-- ============================================================================

-- Notes:
-- - All queries assume the table name is 'customers'
-- - Queries use engineered features like Age_Group, Product_Category, Is_High_Risk
-- - Churn_Rate_Percent is calculated as AVG(Exited) * 100
-- - Currency amounts are in the original dataset currency (assumed USD)
