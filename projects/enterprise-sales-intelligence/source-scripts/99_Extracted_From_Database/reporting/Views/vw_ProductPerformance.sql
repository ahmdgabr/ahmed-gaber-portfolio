/* ===== [reporting].[vw_ProductPerformance] | TYPE=VIEW ===== */

-- 3. Product Performance
CREATE   VIEW reporting.vw_ProductPerformance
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
