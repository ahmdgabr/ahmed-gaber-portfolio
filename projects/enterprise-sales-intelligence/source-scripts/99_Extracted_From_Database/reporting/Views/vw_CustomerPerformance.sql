/* ===== [reporting].[vw_CustomerPerformance] | TYPE=VIEW ===== */

-- 2. Customer Performance
CREATE   VIEW reporting.vw_CustomerPerformance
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
