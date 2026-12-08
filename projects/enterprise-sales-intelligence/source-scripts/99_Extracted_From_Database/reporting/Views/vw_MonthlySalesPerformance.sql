/* ===== [reporting].[vw_MonthlySalesPerformance] | TYPE=VIEW ===== */

CREATE   VIEW reporting.vw_MonthlySalesPerformance
AS
WITH SalesData AS
(
    SELECT
        YEAR(O.OrderDate) AS SalesYear,
        MONTH(O.OrderDate) AS SalesMonth,
        COUNT(DISTINCT O.OrderID) AS TotalOrders,
        SUM(OI.Quantity) AS UnitsSold,
        SUM(OI.Quantity * OI.UnitPrice - OI.DiscountAmount)
            AS NetSales
    FROM sales.Orders O
    INNER JOIN sales.OrderItems OI
        ON O.OrderID = OI.OrderID
    WHERE O.OrderStatus <> 'Cancelled'
    GROUP BY YEAR(O.OrderDate), MONTH(O.OrderDate)
),
COGSData AS
(
    SELECT
        YEAR(O.OrderDate) AS SalesYear,
        MONTH(O.OrderDate) AS SalesMonth,
        SUM(JL.DebitAmount) AS COGS
    FROM finance.JournalEntries JE
    INNER JOIN finance.JournalEntryLines JL
        ON JE.JournalEntryID = JL.JournalEntryID
    INNER JOIN sales.Orders O
        ON O.OrderID = JE.ReferenceID
    WHERE JE.ReferenceType = 'SALES_COGS'
      AND JE.EntryStatus = 'POSTED'
    GROUP BY YEAR(O.OrderDate), MONTH(O.OrderDate)
)
SELECT
    S.SalesYear,
    S.SalesMonth,
    DATEFROMPARTS(S.SalesYear, S.SalesMonth, 1) AS MonthStart,
    S.TotalOrders,
    S.UnitsSold,
    CAST(S.NetSales AS DECIMAL(19,4)) AS NetSales,
    CAST(ISNULL(C.COGS, 0) AS DECIMAL(19,4)) AS COGS,
    CAST(S.NetSales - ISNULL(C.COGS, 0)
         AS DECIMAL(19,4)) AS GrossProfit,
    CAST(
        CASE WHEN S.NetSales = 0 THEN 0
        ELSE (S.NetSales - ISNULL(C.COGS, 0))
             * 100.0 / S.NetSales
        END AS DECIMAL(10,2)
    ) AS GrossProfitMargin
FROM SalesData S
LEFT JOIN COGSData C
    ON S.SalesYear = C.SalesYear
   AND S.SalesMonth = C.SalesMonth;

GO
