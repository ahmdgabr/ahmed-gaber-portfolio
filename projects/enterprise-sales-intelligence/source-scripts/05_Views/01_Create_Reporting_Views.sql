
USE EnterpriseSalesDB;
GO

-- 1. Sales Details
CREATE OR ALTER VIEW reporting.vw_SalesDetails
AS
SELECT
    O.OrderID,
    O.OrderNumber,
    O.OrderDate,
    O.OrderStatus,
    C.CustomerID,
    CONCAT(C.FirstName, ' ', C.LastName) AS CustomerName,
    P.ProductID,
    P.SKU,
    P.ProductName,
    CAT.CategoryName,
    SUP.SupplierName,
    OI.Quantity,
    OI.UnitPrice,
    OI.DiscountAmount,
    CAST(OI.Quantity * OI.UnitPrice AS DECIMAL(19,4)) AS GrossSales,
    CAST(OI.Quantity * OI.UnitPrice - OI.DiscountAmount
         AS DECIMAL(19,4)) AS NetSales
FROM sales.Orders O
INNER JOIN sales.OrderItems OI ON O.OrderID = OI.OrderID
INNER JOIN customers.Customers C ON O.CustomerID = C.CustomerID
INNER JOIN catalog.Products P ON OI.ProductID = P.ProductID
LEFT JOIN catalog.Categories CAT ON P.CategoryID = CAT.CategoryID
LEFT JOIN catalog.Suppliers SUP ON P.SupplierID = SUP.SupplierID;
GO

-- 2. Customer Performance
CREATE OR ALTER VIEW reporting.vw_CustomerPerformance
AS
SELECT
    C.CustomerID,
    CONCAT(C.FirstName, ' ', C.LastName) AS CustomerName,
    C.Email,
    C.IsActive,
    COUNT(DISTINCT O.OrderID) AS TotalOrders,
    ISNULL(SUM(OI.Quantity), 0) AS TotalUnits,
    CAST(ISNULL(SUM(
        OI.Quantity * OI.UnitPrice - OI.DiscountAmount
    ), 0) AS DECIMAL(19,4)) AS TotalSales
FROM customers.Customers C
LEFT JOIN sales.Orders O ON C.CustomerID = O.CustomerID
LEFT JOIN sales.OrderItems OI ON O.OrderID = OI.OrderID
GROUP BY
    C.CustomerID, C.FirstName, C.LastName,
    C.Email, C.IsActive;
GO

-- 3. Product Performance
CREATE OR ALTER VIEW reporting.vw_ProductPerformance
AS
SELECT
    P.ProductID,
    P.SKU,
    P.ProductName,
    CAT.CategoryName,
    SUP.SupplierName,
    P.UnitPrice AS CurrentUnitPrice,
    P.IsActive,
    COUNT(DISTINCT OI.OrderID) AS TotalOrders,
    ISNULL(SUM(OI.Quantity), 0) AS UnitsSold,
    CAST(ISNULL(SUM(
        OI.Quantity * OI.UnitPrice - OI.DiscountAmount
    ), 0) AS DECIMAL(19,4)) AS TotalSales
FROM catalog.Products P
LEFT JOIN catalog.Categories CAT ON P.CategoryID = CAT.CategoryID
LEFT JOIN catalog.Suppliers SUP ON P.SupplierID = SUP.SupplierID
LEFT JOIN sales.OrderItems OI ON P.ProductID = OI.ProductID
GROUP BY
    P.ProductID, P.SKU, P.ProductName,
    CAT.CategoryName, SUP.SupplierName,
    P.UnitPrice, P.IsActive;
GO

-- 4. Inventory Status
CREATE OR ALTER VIEW reporting.vw_InventoryStatus
AS
SELECT
    P.ProductID,
    P.SKU,
    P.ProductName,
    CAT.CategoryName,
    COUNT(S.StockID) AS WarehouseCount,
    SUM(S.QuantityOnHand) AS TotalQuantity,
    SUM(S.ReorderLevel) AS TotalReorderLevel,
    CAST(SUM(S.QuantityOnHand * S.UnitCost)
         AS DECIMAL(19,4)) AS InventoryValue,
    CASE
        WHEN SUM(S.QuantityOnHand) <= SUM(S.ReorderLevel)
            THEN 'LOW STOCK'
        ELSE 'AVAILABLE'
    END AS StockStatus
FROM catalog.Products P
LEFT JOIN catalog.Categories CAT ON P.CategoryID = CAT.CategoryID
LEFT JOIN inventory.Stock S ON P.ProductID = S.ProductID
GROUP BY
    P.ProductID, P.SKU, P.ProductName, CAT.CategoryName;
GO

-- 5. Payment Summary
CREATE OR ALTER VIEW reporting.vw_PaymentSummary
AS
WITH PaymentTotals AS
(
    SELECT
        OrderID,
        COUNT(*) AS PaymentCount,
        SUM(Amount) AS TotalPayments,
        SUM(CASE WHEN PaymentStatus = 'Successful'
                 THEN Amount ELSE 0 END) AS SuccessfulPayments,
        SUM(CASE WHEN PaymentStatus = 'Pending'
                 THEN Amount ELSE 0 END) AS PendingPayments,
        SUM(CASE WHEN PaymentStatus = 'Failed'
                 THEN Amount ELSE 0 END) AS FailedPayments,
        SUM(CASE WHEN PaymentStatus = 'Cancelled'
                 THEN Amount ELSE 0 END) AS CancelledPayments
    FROM finance.Payments
    GROUP BY OrderID
),
RefundTotals AS
(
    SELECT
        P.OrderID,
        SUM(CASE WHEN R.RefundStatus = 'Completed'
                 THEN R.RefundAmount ELSE 0 END) AS CompletedRefunds
    FROM finance.Payments P
    INNER JOIN finance.Refunds R ON P.PaymentID = R.PaymentID
    GROUP BY P.OrderID
)
SELECT
    O.OrderID,
    O.OrderNumber,
    ISNULL(PT.PaymentCount, 0) AS PaymentCount,
    ISNULL(PT.TotalPayments, 0) AS TotalPayments,
    ISNULL(PT.SuccessfulPayments, 0) AS SuccessfulPayments,
    ISNULL(PT.PendingPayments, 0) AS PendingPayments,
    ISNULL(PT.FailedPayments, 0) AS FailedPayments,
    ISNULL(PT.CancelledPayments, 0) AS CancelledPayments,
    ISNULL(RT.CompletedRefunds, 0) AS CompletedRefunds,
    ISNULL(PT.SuccessfulPayments, 0)
        - ISNULL(RT.CompletedRefunds, 0) AS NetCollected
FROM sales.Orders O
LEFT JOIN PaymentTotals PT ON O.OrderID = PT.OrderID
LEFT JOIN RefundTotals RT ON O.OrderID = RT.OrderID;
GO

-- 6. Order Profitability
CREATE OR ALTER VIEW reporting.vw_OrderProfitability
AS
WITH SalesTotals AS
(
    SELECT
        OrderID,
        SUM(Quantity * UnitPrice - DiscountAmount) AS NetSales
    FROM sales.OrderItems
    GROUP BY OrderID
),
COGSTotals AS
(
    SELECT
        JE.ReferenceID AS OrderID,
        SUM(JL.DebitAmount) AS COGS
    FROM finance.JournalEntries JE
    INNER JOIN finance.JournalEntryLines JL
        ON JE.JournalEntryID = JL.JournalEntryID
    WHERE JE.ReferenceType = 'SALES_COGS'
      AND JE.EntryStatus = 'POSTED'
    GROUP BY JE.ReferenceID
)
SELECT
    O.OrderID,
    O.OrderNumber,
    O.OrderDate,
    O.OrderStatus,
    C.CustomerID,
    CONCAT(C.FirstName, ' ', C.LastName) AS CustomerName,
    CAST(ISNULL(ST.NetSales, 0) AS DECIMAL(19,4)) AS NetSales,
    CAST(ISNULL(CT.COGS, 0) AS DECIMAL(19,4)) AS COGS,
    CAST(ISNULL(ST.NetSales, 0) - ISNULL(CT.COGS, 0)
         AS DECIMAL(19,4)) AS GrossProfit,
    CASE
        WHEN ISNULL(ST.NetSales, 0) = 0 THEN 0
        ELSE CAST(
            (ISNULL(ST.NetSales, 0) - ISNULL(CT.COGS, 0))
            * 100.0 / ST.NetSales
            AS DECIMAL(10,2)
        )
    END AS GrossProfitMargin
FROM sales.Orders O
INNER JOIN customers.Customers C ON O.CustomerID = C.CustomerID
LEFT JOIN SalesTotals ST ON O.OrderID = ST.OrderID
LEFT JOIN COGSTotals CT ON O.OrderID = CT.OrderID;
GO
