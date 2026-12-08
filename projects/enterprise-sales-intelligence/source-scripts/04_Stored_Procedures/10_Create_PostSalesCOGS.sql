
USE EnterpriseSalesDB;
GO

CREATE OR ALTER PROCEDURE finance.usp_PostSalesCOGS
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

        IF @OrderStatus <> 'Confirmed'
            THROW 50071, 'Only confirmed orders can be posted.', 1;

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
            THROW 50073, 'COGS for this order has already been posted.', 1;

        SELECT @COGSAmount =
            SUM(oi.Quantity * s.UnitCost)
        FROM sales.OrderItems oi
        INNER JOIN catalog.Products p
            ON p.ProductID = oi.ProductID
        INNER JOIN inventory.Stock s
            ON s.ProductID = p.ProductID
        WHERE oi.OrderID = @OrderID;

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
