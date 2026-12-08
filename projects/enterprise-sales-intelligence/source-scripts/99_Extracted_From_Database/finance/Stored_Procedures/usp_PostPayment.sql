/* ===== [finance].[usp_PostPayment] | TYPE=SQL_STORED_PROCEDURE ===== */

CREATE PROCEDURE finance.usp_PostPayment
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
            @OrderID BIGINT,
            @SalesAmount DECIMAL(19,4),
            @PaidAmount DECIMAL(19,4),
            @CashAccountID INT,
            @ARAccountID INT,
            @JournalEntryID BIGINT,
            @EntryNumber VARCHAR(30);

        SELECT
            @Status = PaymentStatus,
            @Method = PaymentMethod,
            @Amount = Amount,
            @PaymentDate = CAST(PaymentDate AS DATE),
            @OrderID = OrderID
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

        SELECT @SalesAmount =
            SUM(JL.CreditAmount)
        FROM finance.JournalEntries JE
        JOIN finance.JournalEntryLines JL
            ON JE.JournalEntryID = JL.JournalEntryID
        JOIN finance.ChartOfAccounts CA
            ON JL.AccountID = CA.AccountID
        WHERE JE.ReferenceType = 'SALES_ORDER'
          AND JE.ReferenceID = @OrderID
          AND JE.EntryStatus = 'POSTED'
          AND CA.AccountCode = '4100';

        IF @SalesAmount IS NULL
            THROW 50044, 'Order has no posted sales entry.', 1;

        SELECT @PaidAmount = ISNULL(SUM(P.Amount), 0)
        FROM finance.Payments P
        JOIN finance.JournalEntries JE
            ON JE.ReferenceType = 'PAYMENT'
           AND JE.ReferenceID = P.PaymentID
           AND JE.EntryStatus = 'POSTED'
        WHERE P.OrderID = @OrderID;

        IF @Amount > (@SalesAmount - @PaidAmount)
            THROW 50045, 'Payment exceeds remaining order balance.', 1;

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
            EntryNumber, EntryDate, Description,
            ReferenceType, ReferenceID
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

        INSERT INTO finance.JournalEntryLines
        (
            JournalEntryID, LineNumber, AccountID,
            LineDescription, DebitAmount, CreditAmount
        )
        VALUES
        (
            @JournalEntryID, 1, @CashAccountID,
            N'Payment received', @Amount, 0
        ),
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
