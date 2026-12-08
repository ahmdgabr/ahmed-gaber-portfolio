/* ===== [finance].[usp_PostSalesCOGS] | TYPE=SQL_STORED_PROCEDURE ===== */

CREATE PROCEDURE finance.usp_PostSalesCOGS
    @OrderID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE
            @OrderStatus VARCHAR(30),
            @COGSAmount DECIMAL(19,4),
            @InventoryAccountID INT,
            @COGSAccountID INT,
            @JournalEntryID BIGINT,
            @EntryNumber VARCHAR(30);

        SELECT @OrderStatus = OrderStatus
        FROM sales.Orders WITH (UPDLOCK, HOLDLOCK)
        WHERE OrderID = @OrderID;

        IF @OrderStatus IS NULL
            THROW 50070, 'Order not found.', 1;

        IF @OrderStatus NOT IN ('Confirmed', 'Shipped', 'Delivered')
            THROW 50071, 'Order status is not eligible for COGS posting.', 1;

        IF NOT EXISTS (
            SELECT 1
            FROM finance.JournalEntries
            WHERE ReferenceType = 'SALES_ORDER'
              AND ReferenceID = @OrderID
              AND EntryStatus = 'POSTED'
        )
            THROW 50072, 'Post the sales order first.', 1;

        IF EXISTS (
            SELECT 1
            FROM finance.JournalEntries
            WHERE ReferenceType = 'SALES_COGS'
              AND ReferenceID = @OrderID
        )
            THROW 50073, 'COGS already posted.', 1;

        IF EXISTS (
            SELECT 1
            FROM sales.OrderItems OI
            OUTER APPLY (
                SELECT SUM(S.QuantityOnHand) AS AvailableQty
                FROM inventory.Stock S
                WHERE S.ProductID = OI.ProductID
            ) ST
            WHERE OI.OrderID = @OrderID
              AND ISNULL(ST.AvailableQty, 0) < OI.Quantity
        )
            THROW 50076, 'Insufficient stock for this order.', 1;

        ;WITH ProductCost AS
        (
            SELECT
                ProductID,
                SUM(QuantityOnHand * UnitCost) /
                NULLIF(SUM(QuantityOnHand), 0) AS AverageCost
            FROM inventory.Stock
            GROUP BY ProductID
        )
        SELECT @COGSAmount =
            SUM(OI.Quantity * PC.AverageCost)
        FROM sales.OrderItems OI
        INNER JOIN ProductCost PC
            ON PC.ProductID = OI.ProductID
        WHERE OI.OrderID = @OrderID;

        IF @COGSAmount IS NULL OR @COGSAmount <= 0
            THROW 50074, 'Invalid COGS amount. Check stock costs.', 1;

        SELECT @InventoryAccountID = AccountID
        FROM finance.ChartOfAccounts
        WHERE AccountCode = '1300'
          AND IsActive = 1 AND IsPostable = 1;

        SELECT @COGSAccountID = AccountID
        FROM finance.ChartOfAccounts
        WHERE AccountCode = '5100'
          AND IsActive = 1 AND IsPostable = 1;

        IF @InventoryAccountID IS NULL OR @COGSAccountID IS NULL
            THROW 50075, 'Required accounts are unavailable.', 1;

        SET @EntryNumber = 'COGS-' + CONVERT(VARCHAR(20), @OrderID);

        INSERT INTO finance.JournalEntries
        (
            EntryNumber, EntryDate, Description,
            ReferenceType, ReferenceID
        )
        VALUES
        (
            @EntryNumber,
            CAST(SYSDATETIME() AS DATE),
            N'Cost of goods sold - Order ' + CONVERT(NVARCHAR(20), @OrderID),
            'SALES_COGS',
            @OrderID
        );

        SET @JournalEntryID = SCOPE_IDENTITY();

        INSERT INTO finance.JournalEntryLines
        (
            JournalEntryID, LineNumber, AccountID,
            LineDescription, DebitAmount, CreditAmount
        )
        VALUES
        (
            @JournalEntryID, 1, @COGSAccountID,
            N'Cost of goods sold', @COGSAmount, 0
        ),
        (
            @JournalEntryID, 2, @InventoryAccountID,
            N'Inventory reduction', 0, @COGSAmount
        );

        EXEC finance.usp_PostJournalEntry
            @JournalEntryID = @JournalEntryID;

        COMMIT TRANSACTION;

        SELECT
            'SUCCESS' AS Result,
            @OrderID AS OrderID,
            @JournalEntryID AS JournalEntryID,
            @COGSAmount AS COGSAmount;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;

GO
