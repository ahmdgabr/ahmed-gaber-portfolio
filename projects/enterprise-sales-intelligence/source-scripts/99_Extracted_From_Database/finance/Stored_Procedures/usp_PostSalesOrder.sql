/* ===== [finance].[usp_PostSalesOrder] | TYPE=SQL_STORED_PROCEDURE ===== */

CREATE PROCEDURE finance.usp_PostSalesOrder
    @OrderID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE
            @OrderStatus VARCHAR(30),
            @OrderDate DATE,
            @TotalAmount DECIMAL(19,4),
            @CustomerAccountID INT,
            @RevenueAccountID INT,
            @JournalEntryID BIGINT,
            @EntryNumber VARCHAR(30);

        SELECT
            @OrderStatus = OrderStatus,
            @OrderDate = CAST(OrderDate AS DATE)
        FROM sales.Orders WITH (UPDLOCK, HOLDLOCK)
        WHERE OrderID = @OrderID;

        IF @OrderStatus IS NULL
            THROW 50060, 'Order not found.', 1;

        IF @OrderStatus NOT IN ('Confirmed', 'Shipped', 'Delivered')
            THROW 50061, 'Order status is not eligible for posting.', 1;

        IF EXISTS (
            SELECT 1
            FROM finance.JournalEntries
            WHERE ReferenceType = 'SALES_ORDER'
              AND ReferenceID = @OrderID
        )
            THROW 50062, 'This order has already been posted.', 1;

        SELECT @TotalAmount =
            SUM((Quantity * UnitPrice) - DiscountAmount)
        FROM sales.OrderItems
        WHERE OrderID = @OrderID;

        IF @TotalAmount IS NULL OR @TotalAmount <= 0
            THROW 50063, 'Order has no valid positive total.', 1;

        SELECT @CustomerAccountID = AccountID
        FROM finance.ChartOfAccounts
        WHERE AccountCode = '1200'
          AND IsActive = 1 AND IsPostable = 1;

        SELECT @RevenueAccountID = AccountID
        FROM finance.ChartOfAccounts
        WHERE AccountCode = '4100'
          AND IsActive = 1 AND IsPostable = 1;

        IF @CustomerAccountID IS NULL OR @RevenueAccountID IS NULL
            THROW 50064, 'Required accounts are unavailable.', 1;

        SET @EntryNumber = 'SAL-' + CONVERT(VARCHAR(20), @OrderID);

        INSERT INTO finance.JournalEntries
        (
            EntryNumber, EntryDate, Description,
            ReferenceType, ReferenceID
        )
        VALUES
        (
            @EntryNumber,
            COALESCE(@OrderDate, CAST(SYSDATETIME() AS DATE)),
            N'Sales order - ID ' + CONVERT(NVARCHAR(20), @OrderID),
            'SALES_ORDER',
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
            @JournalEntryID, 1, @CustomerAccountID,
            N'Customer receivable', @TotalAmount, 0
        ),
        (
            @JournalEntryID, 2, @RevenueAccountID,
            N'Sales revenue', 0, @TotalAmount
        );

        EXEC finance.usp_PostJournalEntry
            @JournalEntryID = @JournalEntryID;

        COMMIT TRANSACTION;

        SELECT
            'SUCCESS' AS Result,
            @OrderID AS OrderID,
            @JournalEntryID AS JournalEntryID,
            @EntryNumber AS EntryNumber,
            @TotalAmount AS SalesAmount;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;

GO
