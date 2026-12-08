/* ===== [inventory].[usp_ProcessSalesStock] | TYPE=SQL_STORED_PROCEDURE ===== */

CREATE   PROCEDURE inventory.usp_ProcessSalesStock
    @OrderID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (
            SELECT 1
            FROM sales.Orders
            WHERE OrderID = @OrderID
              AND OrderStatus IN ('Confirmed', 'Shipped', 'Delivered')
        )
            THROW 50100, 'Order not found or status is not eligible.', 1;

        IF NOT EXISTS (
            SELECT 1
            FROM finance.JournalEntries
            WHERE ReferenceType = 'SALES_COGS'
              AND ReferenceID = @OrderID
              AND EntryStatus = 'POSTED'
        )
            THROW 50101, 'Post COGS before processing stock.', 1;

        IF EXISTS (
            SELECT 1
            FROM inventory.StockMovements
            WHERE ReferenceType = 'SALES_ORDER'
              AND ReferenceID = @OrderID
              AND MovementType = 'OUT'
        )
            THROW 50102, 'Stock already processed for this order.', 1;

        DECLARE @Required TABLE
        (
            ProductID INT PRIMARY KEY,
            RequiredQty INT
        );

        INSERT INTO @Required (ProductID, RequiredQty)
        SELECT ProductID, SUM(Quantity)
        FROM sales.OrderItems
        WHERE OrderID = @OrderID
        GROUP BY ProductID;

        IF EXISTS (
            SELECT 1
            FROM @Required R
            OUTER APPLY (
                SELECT SUM(S.QuantityOnHand) AS AvailableQty
                FROM inventory.Stock S WITH (UPDLOCK, HOLDLOCK)
                WHERE S.ProductID = R.ProductID
            ) A
            WHERE ISNULL(A.AvailableQty, 0) < R.RequiredQty
        )
            THROW 50103, 'Insufficient stock quantity.', 1;

        DECLARE
            @ProductID INT,
            @RemainingQty INT,
            @StockID INT,
            @AvailableQty INT,
            @TakeQty INT;

        DECLARE ProductCursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT ProductID, RequiredQty
            FROM @Required;

        OPEN ProductCursor;

        FETCH NEXT FROM ProductCursor
        INTO @ProductID, @RemainingQty;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            DECLARE StockCursor CURSOR LOCAL FAST_FORWARD FOR
                SELECT StockID, QuantityOnHand
                FROM inventory.Stock
                WHERE ProductID = @ProductID
                  AND QuantityOnHand > 0
                ORDER BY WarehouseID, StockID;

            OPEN StockCursor;

            FETCH NEXT FROM StockCursor
            INTO @StockID, @AvailableQty;

            WHILE @@FETCH_STATUS = 0
              AND @RemainingQty > 0
            BEGIN
                SET @TakeQty =
                    CASE
                        WHEN @AvailableQty >= @RemainingQty
                            THEN @RemainingQty
                        ELSE @AvailableQty
                    END;

                UPDATE inventory.Stock
                SET QuantityOnHand = QuantityOnHand - @TakeQty,
                    LastUpdated = SYSDATETIME()
                WHERE StockID = @StockID;

                INSERT INTO inventory.StockMovements
                (
                    StockID,
                    MovementType,
                    Quantity,
                    ReferenceType,
                    ReferenceID,
                    MovementDate,
                    Notes
                )
                VALUES
                (
                    @StockID,
                    'OUT',
                    @TakeQty,
                    'SALES_ORDER',
                    @OrderID,
                    SYSDATETIME(),
                    N'Sales stock issue - Order ' +
                    CONVERT(NVARCHAR(20), @OrderID)
                );

                SET @RemainingQty = @RemainingQty - @TakeQty;

                FETCH NEXT FROM StockCursor
                INTO @StockID, @AvailableQty;
            END;

            CLOSE StockCursor;
            DEALLOCATE StockCursor;

            FETCH NEXT FROM ProductCursor
            INTO @ProductID, @RemainingQty;
        END;

        CLOSE ProductCursor;
        DEALLOCATE ProductCursor;

        COMMIT TRANSACTION;

        SELECT
            'SUCCESS' AS Result,
            @OrderID AS OrderID,
            'Stock deducted successfully' AS Message;

    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'StockCursor') >= 0
            CLOSE StockCursor;

        IF CURSOR_STATUS('local', 'StockCursor') > -3
            DEALLOCATE StockCursor;

        IF CURSOR_STATUS('local', 'ProductCursor') >= 0
            CLOSE ProductCursor;

        IF CURSOR_STATUS('local', 'ProductCursor') > -3
            DEALLOCATE ProductCursor;

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;

GO
