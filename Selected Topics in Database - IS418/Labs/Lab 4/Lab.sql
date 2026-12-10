/* ==============================================================================
CAIRO UNIVERSITY - FACULTY OF COMPUTING AND ARTIFICIAL INTELLIGENCE (FCAI)
Information Systems Department
SIS418: Selected Topics in Data Engineering - Spring 2026
Lab 4: Window Functions in SQL Server
============================================================================== */

-- Check if the database already exists; if not, create it
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'FCAI_DB')
BEGIN
    CREATE DATABASE FCAI_DB;
END
GO

-- Switch to the database
USE FCAI_DB;
GO

-- 1. Dataset Setup
-- Drop the table if it already exists to ensure a clean setup
IF OBJECT_ID('dbo.SalesDB', 'U') IS NOT NULL
    DROP TABLE dbo.SalesDB;
GO

CREATE TABLE dbo.SalesDB (
    SaleID INT PRIMARY KEY,
    Region NVARCHAR(50),
    Salesperson NVARCHAR(50),
    SaleDate DATE,
    SalesAmount DECIMAL(10, 2)
);
GO

-- Insert sample sales records
INSERT INTO dbo.SalesDB (SaleID, Region, Salesperson, SaleDate, SalesAmount)
VALUES
(1, 'Cairo', 'Mona Ali', '2024-01-10', 900),
(2, 'Cairo', 'Ahmed Khaled', '2024-01-15', 900),
(3, 'Alexandria', 'Sara Mostafa', '2024-01-20', 600),
(4, 'Giza', 'Omar Hany', '2024-02-02', 400),
(5, 'Cairo', 'Mona Ali', '2024-02-08', 300),
(6, 'Alexandria', 'Youssef Adel', '2024-02-10', 450),
(7, 'Cairo', 'Nour Tarek', '2024-03-01', 200),
(8, 'Giza', 'Ali Hassan', '2024-03-05', 400);
GO

-- Verify inserted data ordered by SaleDate
SELECT * 
FROM dbo.SalesDB 
ORDER BY SaleDate;
GO

-- 2. The Problem With GROUP BY
-- Collapses multiple rows into one summary row per region (loses row-level detail)
SELECT 
    Region, 
    SUM(SalesAmount) AS TotalSales
FROM dbo.SalesDB
GROUP BY Region;
GO

-- 3. Aggregate Window Functions

-- Example 1: Total sales per region alongside every row
SELECT
    Salesperson,
    Region,
    SalesAmount,
    SUM(SalesAmount) OVER (PARTITION BY Region) AS TotalSalesInRegion
FROM dbo.SalesDB;
GO

-- Example 2: Running total per region ordered chronologically by SaleDate
SELECT
    Salesperson,
    Region,
    SalesAmount,
    SaleDate,
    SUM(SalesAmount) OVER (PARTITION BY Region ORDER BY SaleDate) AS RunningTotalInRegion
FROM dbo.SalesDB;
GO

-- Example 3: Multiple window calculations with different partitions in one query
SELECT
    Salesperson,
    Region,
    SaleDate,
    SalesAmount,
    SUM(SalesAmount) OVER (PARTITION BY Region) AS SumInRegion,
    SUM(SalesAmount) OVER (PARTITION BY Region, Salesperson) AS SumPerSalesperson,
    SUM(SalesAmount) OVER () AS TotalAllRegions
FROM dbo.SalesDB;
GO

-- 4. Ranking Functions

-- Comparing ROW_NUMBER, RANK, and DENSE_RANK
SELECT
    Salesperson,
    Region,
    SalesAmount,
    ROW_NUMBER() OVER (ORDER BY SalesAmount DESC) AS RowNum,
    RANK()       OVER (ORDER BY SalesAmount DESC) AS RankNo,
    DENSE_RANK() OVER (ORDER BY SalesAmount DESC) AS DenseRankNo
FROM dbo.SalesDB;
GO

-- NTILE: Divide ordered rows within each region into 4 performance buckets
SELECT
    Salesperson,
    Region,
    SalesAmount,
    NTILE(4) OVER (PARTITION BY Region ORDER BY SalesAmount DESC) AS PerformanceQuartile
FROM dbo.SalesDB;
GO

-- 5. Value (Analytic) Functions

-- Example 1: LAG (fetch previous sale amount ordered by SaleDate)
SELECT
    Region,
    Salesperson,
    SaleDate,
    SalesAmount,
    LAG(SalesAmount) OVER (ORDER BY SaleDate) AS Prev_Sale_Amount
FROM dbo.SalesDB;
GO

-- Example 2: LEAD (fetch next sale amount ordered by SaleDate)
SELECT
    Region,
    Salesperson,
    SaleDate,
    SalesAmount,
    LEAD(SalesAmount) OVER (ORDER BY SaleDate) AS Next_Sale_Amount
FROM dbo.SalesDB;
GO

-- 6. Exercises & Solutions

-- Exercise 1: Running Total per Salesperson
SELECT
    Salesperson,
    SaleDate,
    SalesAmount,
    SUM(SalesAmount) OVER (
        PARTITION BY Salesperson
        ORDER BY SaleDate
    ) AS RunningTotalPerSalesperson
FROM dbo.SalesDB
ORDER BY Salesperson, SaleDate;
GO

-- Exercise 2: Top 2 Sales in Each Region
SELECT *
FROM (
    SELECT
        Salesperson,
        Region,
        SaleDate,
        SalesAmount,
        ROW_NUMBER() OVER (
            PARTITION BY Region
            ORDER BY SalesAmount DESC
        ) AS RowNum
    FROM dbo.SalesDB
) AS RankedSales
WHERE RowNum <= 2;
GO

-- Exercise 3: Compare Each Sale to Previous Sale
SELECT
    Salesperson,
    Region,
    SaleDate,
    SalesAmount,
    LAG(SalesAmount) OVER (ORDER BY SaleDate) AS Prev_Sale,
    SalesAmount - LAG(SalesAmount) OVER (ORDER BY SaleDate) AS Difference
FROM dbo.SalesDB
ORDER BY SaleDate;
GO

-- 7. Cleanup (Optional drop operations)
/*
DROP TABLE dbo.SalesDB;
*/