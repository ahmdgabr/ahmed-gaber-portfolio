
USE EnterpriseSalesDB;
GO

CREATE OR ALTER PROCEDURE finance.usp_PostPayment
    @PaymentID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE
            @Status VARCHAR(20),
            @Method VARCHAR(30),
            @Amount DECIMAL(19,4),
            @PaymentDate DATE,
            @CashAccountID INT,
            @ARAccountID INT,
            @JournalEntryID BIGINT,
            @EntryNumber VARCHAR(30);

        -- Lock payment to prevent duplicate processing
        SELECT
            @Status = PaymentStatus,
            @Method = PaymentMethod,
            @Amount = Amount,
            @PaymentDate = CAST(PaymentDate AS DATE)
        FROM finance.Payments WITH (UPDLOCK, HOLDLOCK)
        WHERE PaymentID = @PaymentID;

        IF @Status IS NULL
            THROW 50040, 'Payment not found.', 1;

        IF @Status <> 'Successful'
            THROW 50041, 'Only successful payments can be posted.', 1;

        IF EXISTS (
            SELECT 1
            FROM finance.JournalEntries
            WHERE ReferenceType = 'PAYMENT'
              AND ReferenceID = @PaymentID
        )
            THROW 50042, 'This payment has already been posted.', 1;

        -- Select cash or bank account
        SELECT @CashAccountID = AccountID
        FROM finance.ChartOfAccounts
        WHERE AccountCode =
            CASE WHEN @Method = 'Cash' THEN '1100' ELSE '1110' END
          AND IsActive = 1
          AND IsPostable = 1;

        SELECT @ARAccountID = AccountID
        FROM finance.ChartOfAccounts
        WHERE AccountCode = '1200'
          AND IsActive = 1
          AND IsPostable = 1;

        IF @CashAccountID IS NULL OR @ARAccountID IS NULL
            THROW 50043, 'Required financial accounts are unavailable.', 1;

        SET @EntryNumber = 'PAY-' + CONVERT(VARCHAR(20), @PaymentID);

        INSERT INTO finance.JournalEntries
        (
            EntryNumber,
            EntryDate,
            Description,
            ReferenceType,
            ReferenceID
        )
        VALUES
        (
            @EntryNumber,
            COALESCE(@PaymentDate, CAST(SYSDATETIME() AS DATE)),
            N'Payment received - ID ' + CONVERT(NVARCHAR(20), @PaymentID),
            'PAYMENT',
            @PaymentID
        );

        SET @JournalEntryID = SCOPE_IDENTITY();

        -- Debit cash/bank
        INSERT INTO finance.JournalEntryLines
        (
            JournalEntryID, LineNumber, AccountID,
            LineDescription, DebitAmount, CreditAmount
        )
        VALUES
        (
            @JournalEntryID, 1, @CashAccountID,
            N'Payment received', @Amount, 0
        );

        -- Credit accounts receivable
        INSERT INTO finance.JournalEntryLines
        (
            JournalEntryID, LineNumber, AccountID,
            LineDescription, DebitAmount, CreditAmount
        )
        VALUES
        (
            @JournalEntryID, 2, @ARAccountID,
            N'Receivable settlement', 0, @Amount
        );

        EXEC finance.usp_PostJournalEntry
            @JournalEntryID = @JournalEntryID;

        COMMIT TRANSACTION;

        SELECT
            'SUCCESS' AS Result,
            @PaymentID AS PaymentID,
            @JournalEntryID AS JournalEntryID,
            @EntryNumber AS EntryNumber,
            @Amount AS PostedAmount;

    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
