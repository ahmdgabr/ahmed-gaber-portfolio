/* ===== [finance].[usp_PostRefund] | TYPE=SQL_STORED_PROCEDURE ===== */

CREATE PROCEDURE finance.usp_PostRefund
    @RefundID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE
            @PaymentID BIGINT,
            @RefundStatus VARCHAR(20),
            @RefundAmount DECIMAL(19,4),
            @RefundDate DATE,
            @PaymentStatus VARCHAR(20),
            @PaymentMethod VARCHAR(30),
            @PaymentAmount DECIMAL(19,4),
            @TotalRefunded DECIMAL(19,4),
            @RevenueAccountID INT,
            @CashAccountID INT,
            @JournalEntryID BIGINT,
            @EntryNumber VARCHAR(30);

        SELECT
            @PaymentID = PaymentID,
            @RefundStatus = RefundStatus,
            @RefundAmount = RefundAmount,
            @RefundDate = CAST(RefundDate AS DATE)
        FROM finance.Refunds WITH (UPDLOCK, HOLDLOCK)
        WHERE RefundID = @RefundID;

        IF @PaymentID IS NULL
            THROW 50050, 'Refund not found.', 1;

        IF @RefundStatus <> 'Completed'
            THROW 50051, 'Only completed refunds can be posted.', 1;

        IF EXISTS (
            SELECT 1
            FROM finance.JournalEntries
            WHERE ReferenceType = 'REFUND'
              AND ReferenceID = @RefundID
        )
            THROW 50052, 'This refund has already been posted.', 1;

        SELECT
            @PaymentStatus = PaymentStatus,
            @PaymentMethod = PaymentMethod,
            @PaymentAmount = Amount
        FROM finance.Payments WITH (UPDLOCK, HOLDLOCK)
        WHERE PaymentID = @PaymentID;

        IF @PaymentStatus <> 'Successful'
            THROW 50053, 'Original payment is not successful.', 1;

        SELECT @TotalRefunded = ISNULL(SUM(R.RefundAmount), 0)
        FROM finance.Refunds R
        JOIN finance.JournalEntries JE
            ON JE.ReferenceType = 'REFUND'
           AND JE.ReferenceID = R.RefundID
           AND JE.EntryStatus = 'POSTED'
        WHERE R.PaymentID = @PaymentID;

        IF @TotalRefunded + @RefundAmount > @PaymentAmount
            THROW 50054, 'Total refunds exceed original payment.', 1;

        SELECT @RevenueAccountID = AccountID
        FROM finance.ChartOfAccounts
        WHERE AccountCode = '4100'
          AND IsActive = 1 AND IsPostable = 1;

        SELECT @CashAccountID = AccountID
        FROM finance.ChartOfAccounts
        WHERE AccountCode =
            CASE WHEN @PaymentMethod = 'Cash' THEN '1100' ELSE '1110' END
          AND IsActive = 1 AND IsPostable = 1;

        IF @RevenueAccountID IS NULL OR @CashAccountID IS NULL
            THROW 50055, 'Required accounts are unavailable.', 1;

        SET @EntryNumber = 'RFD-' + CONVERT(VARCHAR(20), @RefundID);

        INSERT INTO finance.JournalEntries
        (
            EntryNumber, EntryDate, Description,
            ReferenceType, ReferenceID
        )
        VALUES
        (
            @EntryNumber,
            COALESCE(@RefundDate, CAST(SYSDATETIME() AS DATE)),
            N'Refund issued - ID ' + CONVERT(NVARCHAR(20), @RefundID),
            'REFUND',
            @RefundID
        );

        SET @JournalEntryID = SCOPE_IDENTITY();

        INSERT INTO finance.JournalEntryLines
        (
            JournalEntryID, LineNumber, AccountID,
            LineDescription, DebitAmount, CreditAmount
        )
        VALUES
        (
            @JournalEntryID, 1, @RevenueAccountID,
            N'Sales refund', @RefundAmount, 0
        ),
        (
            @JournalEntryID, 2, @CashAccountID,
            N'Refund paid', 0, @RefundAmount
        );

        EXEC finance.usp_PostJournalEntry
            @JournalEntryID = @JournalEntryID;

        COMMIT TRANSACTION;

        SELECT
            'SUCCESS' AS Result,
            @RefundID AS RefundID,
            @JournalEntryID AS JournalEntryID,
            @EntryNumber AS EntryNumber,
            @RefundAmount AS RefundAmount;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;

GO
