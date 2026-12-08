/* ===== [reporting].[vw_SalesDetails] | TYPE=VIEW ===== */

-- 1. Sales Details
CREATE   VIEW reporting.vw_SalesDetails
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
