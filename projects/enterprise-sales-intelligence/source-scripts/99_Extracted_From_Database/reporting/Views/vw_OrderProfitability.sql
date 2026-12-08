/* ===== [reporting].[vw_OrderProfitability] | TYPE=VIEW ===== */

-- 6. Order Profitability
CREATE   VIEW reporting.vw_OrderProfitability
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
