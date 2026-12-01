-- ============================================================================
-- DAY 28: RETAIL SALES & CUSTOMER PERFORMANCE ANALYSIS (20 SQL QUERIES - MySQL)
-- Author: Ayush Satishrao Chakole
-- Table: transformed_retail_sales
-- ============================================================================

-- BASIC KPIs (Queries 1-5)
-- 1. Total Sales
SELECT ROUND(SUM(Sales), 2) AS Total_Revenue FROM transformed_retail_sales;

-- 2. Total Profit
SELECT ROUND(SUM(Profit), 2) AS Total_Profit FROM transformed_retail_sales;

-- 3. Total Orders
SELECT COUNT(DISTINCT `Order ID`) AS Total_Orders FROM transformed_retail_sales;

-- 4. Total Customers
SELECT COUNT(DISTINCT `Customer ID`) AS Total_Customers FROM transformed_retail_sales;

-- 5. Average Order Value (AOV)
SELECT ROUND(SUM(Sales) / COUNT(DISTINCT `Order ID`), 2) AS Average_Order_Value FROM transformed_retail_sales;

-- GROUPING ANALYSIS (Queries 6-10)
-- 6. Sales by Category
SELECT Category, ROUND(SUM(Sales), 2) AS Category_Sales,
       ROUND(SUM(Sales) * 100.0 / (SELECT SUM(Sales) FROM transformed_retail_sales), 2) AS Revenue_Share_Pct
FROM transformed_retail_sales GROUP BY Category ORDER BY Category_Sales DESC;

-- 7. Sales by Region
SELECT Region, ROUND(SUM(Sales), 2) AS Regional_Sales
FROM transformed_retail_sales GROUP BY Region ORDER BY Regional_Sales DESC;

-- 8. Profit & Margin by Category
SELECT Category, ROUND(SUM(Profit), 2) AS Category_Profit,
       ROUND(SUM(Profit) * 100.0 / SUM(Sales), 2) AS Profit_Margin_Pct
FROM transformed_retail_sales GROUP BY Category ORDER BY Category_Profit DESC;

-- 9. Profit & Margin by Region
SELECT Region, ROUND(SUM(Profit), 2) AS Regional_Profit,
       ROUND(SUM(Profit) * 100.0 / SUM(Sales), 2) AS Profit_Margin_Pct
FROM transformed_retail_sales GROUP BY Region ORDER BY Regional_Profit DESC;

-- 10. Sales by Month
SELECT Month, Month_Name, ROUND(SUM(Sales), 2) AS Monthly_Sales, ROUND(SUM(Profit), 2) AS Monthly_Profit
FROM transformed_retail_sales GROUP BY Month, Month_Name ORDER BY Month;

-- CUSTOMER ANALYSIS (Queries 11-13)
-- 11. Top 10 Customers by Revenue
SELECT `Customer ID`, ROUND(SUM(Sales), 2) AS Total_Spend, COUNT(DISTINCT `Order ID`) AS Orders
FROM transformed_retail_sales GROUP BY `Customer ID` ORDER BY Total_Spend DESC LIMIT 10;

-- 12. Repeat Customers (> 1 Order)
SELECT `Customer ID`, COUNT(DISTINCT `Order ID`) AS Order_Count, ROUND(SUM(Sales), 2) AS Total_Spend
FROM transformed_retail_sales GROUP BY `Customer ID` HAVING COUNT(DISTINCT `Order ID`) > 1 ORDER BY Order_Count DESC, Total_Spend DESC;

-- 13. Average Customer Spending
SELECT ROUND(SUM(Sales) / COUNT(DISTINCT `Customer ID`), 2) AS Avg_Customer_Spending FROM transformed_retail_sales;

-- PRODUCT ANALYSIS (Queries 14-16)
-- 14. Top 10 Products by Sales
SELECT `Product ID`, ROUND(SUM(Sales), 2) AS Product_Sales, ROUND(SUM(Profit), 2) AS Product_Profit
FROM transformed_retail_sales GROUP BY `Product ID` ORDER BY Product_Sales DESC LIMIT 10;

-- 15. Bottom 10 Products by Sales
SELECT `Product ID`, ROUND(SUM(Sales), 2) AS Product_Sales, ROUND(SUM(Profit), 2) AS Product_Profit
FROM transformed_retail_sales GROUP BY `Product ID` ORDER BY Product_Sales ASC LIMIT 10;

-- 16. Most Profitable Products
SELECT `Product ID`, ROUND(SUM(Profit), 2) AS Product_Profit,
       ROUND(SUM(Profit) * 100.0 / SUM(Sales), 2) AS Profit_Margin_Pct
FROM transformed_retail_sales GROUP BY `Product ID` ORDER BY Product_Profit DESC LIMIT 10;

-- ADVANCED WINDOW FUNCTIONS & CTEs (Queries 17-20)
-- 17. Customer Ranking using DENSE_RANK
WITH CustomerTotals AS (
    SELECT `Customer ID`, ROUND(SUM(Sales), 2) AS Total_Spend, COUNT(DISTINCT `Order ID`) AS Total_Orders
    FROM transformed_retail_sales GROUP BY `Customer ID`
)
SELECT `Customer ID`, Total_Spend, Total_Orders,
       DENSE_RANK() OVER (ORDER BY Total_Spend DESC) AS Customer_Rank
FROM CustomerTotals LIMIT 20;

-- 18. Product Ranking by Revenue and Profit
WITH ProductTotals AS (
    SELECT `Product ID`, ROUND(SUM(Sales), 2) AS Total_Sales, ROUND(SUM(Profit), 2) AS Total_Profit
    FROM transformed_retail_sales GROUP BY `Product ID`
)
SELECT `Product ID`, Total_Sales, Total_Profit,
       RANK() OVER (ORDER BY Total_Sales DESC) AS Sales_Rank,
       RANK() OVER (ORDER BY Total_Profit DESC) AS Profit_Rank
FROM ProductTotals;

-- 19. Monthly Sales & Month-over-Month (MoM) Growth %
WITH MonthlyRev AS (
    SELECT Year, Month, Month_Name, ROUND(SUM(Sales), 2) AS Revenue
    FROM transformed_retail_sales GROUP BY Year, Month, Month_Name
)
SELECT Year, Month, Month_Name, Revenue,
       LAG(Revenue) OVER (ORDER BY Year, Month) AS Prev_Month_Revenue,
       ROUND((Revenue - LAG(Revenue) OVER (ORDER BY Year, Month)) * 100.0 /
             NULLIF(LAG(Revenue) OVER (ORDER BY Year, Month), 0), 2) AS MoM_Growth_Pct
FROM MonthlyRev ORDER BY Year, Month;

-- 20. Category Ranking by Profit Margin
WITH CategoryStats AS (
    SELECT Category, ROUND(SUM(Sales), 2) AS Sales, ROUND(SUM(Profit), 2) AS Profit,
           ROUND(SUM(Profit) * 100.0 / SUM(Sales), 2) AS Profit_Margin_Pct
    FROM transformed_retail_sales GROUP BY Category
)
SELECT Category, Sales, Profit, Profit_Margin_Pct,
       RANK() OVER (ORDER BY Profit_Margin_Pct DESC) AS Margin_Rank
FROM CategoryStats;
