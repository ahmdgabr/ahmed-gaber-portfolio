/* ===== [reporting].[vw_PaymentSummary] | TYPE=VIEW ===== */

-- 5. Payment Summary
CREATE   VIEW reporting.vw_PaymentSummary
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
