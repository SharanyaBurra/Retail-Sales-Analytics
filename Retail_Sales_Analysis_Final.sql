-- Overall Business KPI Analysis
USE RetailSalesAnalytics;

SELECT
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    COUNT(DISTINCT Customer_ID) AS Total_Customers
FROM Superstore;
--------------------------------------------------------------------------
-- Category-wise Sales and Profit Analysis
SELECT
    Category,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0), 2) AS Profit_Margin
FROM Superstore
GROUP BY Category
ORDER BY Total_Sales DESC;
--------------------------------------------------------------------------------------
-- Regional Sales and Profit Analysis
SELECT
    Region,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    ROUND(SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0), 2) AS Profit_Margin
FROM Superstore
GROUP BY Region
ORDER BY Total_Sales DESC;
--------------------------------------------------------------------------------------------
-- Year-over-Year Sales Growth
WITH YearlySales AS (
    SELECT
        YEAR(Order_Date) AS Sales_Year,
        SUM(Sales) AS Total_Sales,
        SUM(Profit) AS Total_Profit
    FROM Superstore
    GROUP BY YEAR(Order_Date)
)
SELECT
    Sales_Year,
    ROUND(Total_Sales, 2) AS Total_Sales,
    ROUND(Total_Profit, 2) AS Total_Profit,
    ROUND(
        (Total_Sales - LAG(Total_Sales) OVER
        (ORDER BY Sales_Year)) * 100.0 /
        NULLIF(LAG(Total_Sales) OVER
        (ORDER BY Sales_Year), 0), 2
    ) AS YoY_Growth_Percent
FROM YearlySales
ORDER BY Sales_Year;
---------------------------------------------------------------------------------------------
-- Loss-Making Subcategories
SELECT
    Category,
    Sub_Category,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0), 2) AS Profit_Margin
FROM Superstore
GROUP BY Category, Sub_Category
HAVING SUM(Profit) < 0
ORDER BY Total_Profit ASC;
------------------------------------------------------------------------------------------------
-- Discount Impact on Profitability
SELECT
    CASE
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.20 THEN 'Low Discount'
        WHEN Discount <= 0.40 THEN 'Medium Discount'
        ELSE 'High Discount'
    END AS Discount_Level,
    COUNT(*) AS Total_Order_Lines,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0), 2) AS Profit_Margin
FROM Superstore
GROUP BY
    CASE
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.20 THEN 'Low Discount'
        WHEN Discount <= 0.40 THEN 'Medium Discount'
        ELSE 'High Discount'
    END
ORDER BY Total_Profit DESC;
----------------------------------------------------------------------------------------------
-- Customer Segment Analysis
SELECT
    Segment,
    COUNT(DISTINCT Customer_ID) AS Total_Customers,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND(SUM(Sales) /
        NULLIF(COUNT(DISTINCT Order_ID), 0), 2)
        AS Average_Order_Value
FROM Superstore
GROUP BY Segment
ORDER BY Total_Sales DESC;
-----------------------------------------------------------------------------------------------
-- Top 5 Products by Sales
SELECT TOP 5
    Product_Name,
    Category,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0), 2) AS Profit_Margin
FROM Superstore
GROUP BY Product_Name, Category
ORDER BY Total_Sales DESC;