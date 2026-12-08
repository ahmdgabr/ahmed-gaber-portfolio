[Reading 187 lines from start (total: 187 lines, 0 remaining)]

USE EnterpriseSalesDB;
GO

/* ============================================================
   Procedure: inventory.usp_ProcessSalesStock
   Purpose:
     - Issues stock for a sales order after its COGS journal
       has been posted.
     - Uses available stock across warehouses.
     - Records each issue in inventory.StockMovements.
     - Prevents a second issue for the same sales order.
   Note: OrderID is INT because StockMovements.ReferenceID is INT.
   ============================================================ */

CREATE OR ALTER PROCEDURE inventory.usp_ProcessSalesStock
    @OrderID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE
            @OrderStatus VARCHAR(30),
            @ProductID INT,
            @RequiredQty INT,
            @StockID INT,
            @WarehouseQty INT,
            @IssueQty INT,
            @RemainingQty INT;

        SELECT @OrderStatus = OrderStatus
        FROM sales.Orders WITH (UPDLOCK, HOLDLOCK)
        WHERE OrderID = @OrderID;

        IF @OrderStatus IS NULL
            THROW 50100, 'Order not found.', 1;

        IF @OrderStatus NOT IN ('Confirmed', 'Shipped', 'Delivered')
            THROW 50101, 'Order status is not eligible for stock issue.', 1;

        IF NOT EXISTS
        (
            SELECT 1
            FROM finance.JournalEntries
            WHERE ReferenceType = 'SALES_COGS'
              AND ReferenceID = @OrderID
              AND EntryStatus = 'POSTED'
        )
            THROW 50102, 'Post sales COGS before processing stock.', 1;

        IF EXISTS
        (
            SELECT 1
            FROM inventory.StockMovements
            WHERE ReferenceType = 'SALES_ORDER'
              AND ReferenceID = @OrderID
              AND MovementType = 'OUT'
        )
            THROW 50103, 'Stock has already been issued for this order.', 1;

        /* Validate all products before making any stock changes. */
        IF EXISTS
        (
            SELECT 1
            FROM
            (
                SELECT ProductID, SUM(Quantity) AS RequiredQty
                FROM sales.OrderItems
                WHERE OrderID = @OrderID
                GROUP BY ProductID
            ) R
            OUTER APPLY
            (
                SELECT SUM(S.QuantityOnHand) AS AvailableQty
                FROM inventory.Stock S
                WHERE S.ProductID = R.ProductID
            ) A
            WHERE ISNULL(A.AvailableQty, 0) < R.RequiredQty
        )
            THROW 50104, 'Insufficient stock for one or more products.', 1;

        DECLARE ProductCursor CURSOR LOCAL FAST_FORWARD FOR
            SELECT ProductID, SUM(Quantity) AS RequiredQty
            FROM sales.OrderItems
            WHERE OrderID = @OrderID
            GROUP BY ProductID
            ORDER BY ProductID;

        OPEN ProductCursor;
        FETCH NEXT FROM ProductCursor INTO @ProductID, @RequiredQty;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            SET @RemainingQty = @RequiredQty;

            DECLARE StockCursor CURSOR LOCAL FAST_FORWARD FOR
                SELECT StockID, QuantityOnHand
                FROM inventory.Stock WITH (UPDLOCK, HOLDLOCK)
                WHERE ProductID = @ProductID
                  AND QuantityOnHand > 0
                ORDER BY WarehouseID, StockID;

            OPEN StockCursor;
            FETCH NEXT FROM StockCursor INTO @StockID, @WarehouseQty;

            WHILE @@FETCH_STATUS = 0 AND @RemainingQty > 0
            BEGIN
                SET @IssueQty =
                    CASE
                        WHEN @WarehouseQty >= @RemainingQty
                            THEN @RemainingQty
                        ELSE @WarehouseQty
                    END;

                UPDATE inventory.Stock
                SET QuantityOnHand = QuantityOnHand - @IssueQty,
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
                    @IssueQty,
                    'SALES_ORDER',
                    @OrderID,
                    SYSDATETIME(),
                    N'Sales order stock issue'
                );

                SET @RemainingQty = @RemainingQty - @IssueQty;

                FETCH NEXT FROM StockCursor INTO @StockID, @WarehouseQty;
            END;

            CLOSE StockCursor;
            DEALLOCATE StockCursor;

            IF @RemainingQty > 0
                THROW 50105, 'Stock changed during processing; issue was cancelled.', 1;

            FETCH NEXT FROM ProductCursor INTO @ProductID, @RequiredQty;
        END;

        CLOSE ProductCursor;
        DEALLOCATE ProductCursor;

        COMMIT TRANSACTION;

        SELECT
            'SUCCESS' AS Result,
            @OrderID AS OrderID,
            'Stock issued and movements recorded.' AS Message;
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

