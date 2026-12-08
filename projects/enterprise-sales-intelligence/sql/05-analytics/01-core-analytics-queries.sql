USE EnterpriseSalesDB;
GO

/* Reusable analysis queries for SSMS and downstream Power BI work.
   These queries read from the reporting views created by the project. */

-- 1. Monthly sales, COGS and gross profit
SELECT
    SalesYear,
    SalesMonth,
    MonthStart,
    TotalOrders,
    UnitsSold,
    NetSales,
    COGS,
    GrossProfit,
    GrossProfitMargin
FROM reporting.vw_MonthlySalesPerformance
ORDER BY MonthStart;
GO

-- 2. Top 10 customers by net sales
SELECT TOP (10)
    CustomerID,
    CustomerName,
    TotalOrders,
    TotalUnits,
    TotalSales
FROM reporting.vw_CustomerPerformance
ORDER BY TotalSales DESC;
GO

-- 3. Top 10 products by sales
SELECT TOP (10)
    ProductID,
    SKU,
    ProductName,
    CategoryName,
    TotalOrders,
    UnitsSold,
    TotalSales
FROM reporting.vw_ProductPerformance
ORDER BY TotalSales DESC;
GO

-- 4. Orders ranked by gross profit
SELECT TOP (20)
    OrderID,
    OrderNumber,
    OrderDate,
    CustomerName,
    NetSales,
    COGS,
    GrossProfit,
    GrossProfitMargin
FROM reporting.vw_OrderProfitability
ORDER BY GrossProfit DESC;
GO

-- 5. Inventory requiring replenishment
SELECT
    ProductID,
    SKU,
    ProductName,
    CategoryName,
    WarehouseCount,
    TotalQuantity,
    TotalReorderLevel,
    InventoryValue,
    StockStatus
FROM reporting.vw_InventoryStatus
WHERE StockStatus = 'LOW STOCK'
ORDER BY TotalQuantity;
GO

-- 6. Payment and refund reconciliation by order
SELECT
    OrderID,
    OrderNumber,
    PaymentCount,
    TotalPayments,
    SuccessfulPayments,
    PendingPayments,
    FailedPayments,
    CancelledPayments,
    CompletedRefunds,
    NetCollected
FROM reporting.vw_PaymentSummary
ORDER BY OrderID;
GO

-- 7. General ledger activity by account
SELECT
    AccountCode,
    AccountName,
    EntryDate,
    EntryNumber,
    Description,
    DebitAmount,
    CreditAmount,
    RunningBalance
FROM finance.vw_GeneralLedger
ORDER BY AccountCode, EntryDate, EntryNumber;
GO

-- 8. Trial balance
SELECT *
FROM finance.vw_TrialBalance
ORDER BY AccountCode;
GO

-- 9. Income statement
SELECT *
FROM finance.vw_IncomeStatement;
GO

-- 10. Balance sheet
SELECT *
FROM finance.vw_BalanceSheet;
GO

-- 11. Cash movement report
SELECT *
FROM finance.vw_CashFlow
ORDER BY EntryDate, EntryNumber;
GO

-- 12. Final processing coverage / integrity check
SELECT
    (SELECT COUNT(*)
     FROM finance.JournalEntries
     WHERE ReferenceType = 'SALES_ORDER'
       AND EntryStatus = 'POSTED') AS PostedSalesOrders,
    (SELECT COUNT(*)
     FROM finance.JournalEntries
     WHERE ReferenceType = 'SALES_COGS'
       AND EntryStatus = 'POSTED') AS PostedCOGSOrders,
    (SELECT COUNT(DISTINCT ReferenceID)
     FROM inventory.StockMovements
     WHERE ReferenceType = 'SALES_ORDER'
       AND MovementType = 'OUT') AS StockIssuedOrders,
    (SELECT COUNT(*)
     FROM inventory.Stock
     WHERE QuantityOnHand < 0) AS NegativeStockRows;
GO
