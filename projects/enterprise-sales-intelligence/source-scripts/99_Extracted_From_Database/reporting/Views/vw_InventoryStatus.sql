/* ===== [reporting].[vw_InventoryStatus] | TYPE=VIEW ===== */

-- 4. Inventory Status
CREATE   VIEW reporting.vw_InventoryStatus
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
