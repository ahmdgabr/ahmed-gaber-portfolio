/* ===== [finance].[usp_PostJournalEntry] | TYPE=SQL_STORED_PROCEDURE ===== */

CREATE   PROCEDURE finance.usp_PostJournalEntry
    @JournalEntryID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Status VARCHAR(20);
        DECLARE @Debit DECIMAL(19,4);
        DECLARE @Credit DECIMAL(19,4);
        DECLARE @LineCount INT;

        SELECT @Status = EntryStatus
        FROM finance.JournalEntries WITH (UPDLOCK, HOLDLOCK)
        WHERE JournalEntryID = @JournalEntryID;

        IF @Status IS NULL
            THROW 50001, 'Journal entry not found.', 1;

        IF @Status <> 'DRAFT'
            THROW 50002, 'Only DRAFT entries can be posted.', 1;

        SELECT
            @LineCount = COUNT(*),
            @Debit = COALESCE(SUM(DebitAmount), 0),
            @Credit = COALESCE(SUM(CreditAmount), 0)
        FROM finance.JournalEntryLines
        WHERE JournalEntryID = @JournalEntryID;

        IF @LineCount < 2
            THROW 50003, 'Journal entry must contain at least two lines.', 1;

        IF @Debit <= 0 OR @Debit <> @Credit
            THROW 50004, 'Journal entry is not balanced.', 1;

        IF EXISTS (
            SELECT 1
            FROM finance.JournalEntryLines L
            INNER JOIN finance.ChartOfAccounts A
                ON A.AccountID = L.AccountID
            WHERE L.JournalEntryID = @JournalEntryID
              AND (A.IsActive = 0 OR A.IsPostable = 0)
        )
            THROW 50005, 'Inactive or non-postable account detected.', 1;

        UPDATE finance.JournalEntries
        SET EntryStatus = 'POSTED',
            PostedAt = SYSDATETIME()
        WHERE JournalEntryID = @JournalEntryID;

        COMMIT TRANSACTION;

        SELECT
            'POSTED' AS Result,
            @JournalEntryID AS JournalEntryID,
            @Debit AS TotalDebit,
            @Credit AS TotalCredit;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;

GO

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

/* ===== [finance].[trg_Protect_JournalEntries] | TYPE=SQL_TRIGGER ===== */

CREATE   TRIGGER finance.trg_Protect_JournalEntries
ON finance.JournalEntries
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    -- Prevent deleting posted or reversed entries
    IF EXISTS (
        SELECT 1
        FROM deleted
        WHERE EntryStatus IN ('POSTED', 'REVERSED')
    )
    AND EXISTS (
        SELECT 1
        FROM deleted D
        LEFT JOIN inserted I
            ON I.JournalEntryID = D.JournalEntryID
        WHERE I.JournalEntryID IS NULL
          AND D.EntryStatus IN ('POSTED', 'REVERSED')
    )
        THROW 50020, 'Posted or reversed journal entries cannot be deleted.', 1;

    -- Validate updates to existing entries
    IF EXISTS (
        SELECT 1
        FROM deleted D
        INNER JOIN inserted I
            ON I.JournalEntryID = D.JournalEntryID
        WHERE
            -- Reversed entries are completely immutable
            D.EntryStatus = 'REVERSED'

            OR

            -- Posted entries may only transition to REVERSED
            (
                D.EntryStatus = 'POSTED'
                AND (
                    I.EntryStatus NOT IN ('POSTED', 'REVERSED')
                    OR I.EntryNumber <> D.EntryNumber
                    OR I.EntryDate <> D.EntryDate
                    OR I.Description <> D.Description
                    OR ISNULL(I.ReferenceType, '') <> ISNULL(D.ReferenceType, '')
                    OR ISNULL(I.ReferenceID, -1) <> ISNULL(D.ReferenceID, -1)
                    OR I.CreatedAt <> D.CreatedAt
                    OR I.PostedAt <> D.PostedAt
                    OR (I.EntryStatus = 'REVERSED' AND I.ReversedAt IS NULL)
                    OR (I.EntryStatus = 'POSTED' AND I.ReversedAt IS NOT NULL)
                )
            )

            OR

            -- Only DRAFT entries can be posted
            (
                D.EntryStatus = 'DRAFT'
                AND I.EntryStatus NOT IN ('DRAFT', 'POSTED')
            )
    )
        THROW 50021, 'Invalid modification or status transition for journal entry.', 1;
END;

GO

/* ===== [finance].[trg_Protect_Posted_JournalEntryLines] | TYPE=SQL_TRIGGER ===== */

CREATE   TRIGGER finance.trg_Protect_Posted_JournalEntryLines
ON finance.JournalEntryLines
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM
        (
            SELECT JournalEntryID FROM inserted
            UNION
            SELECT JournalEntryID FROM deleted
        ) AS ChangedEntries
        INNER JOIN finance.JournalEntries AS JE
            ON JE.JournalEntryID = ChangedEntries.JournalEntryID
        WHERE JE.EntryStatus <> 'DRAFT'
    )
    BEGIN
        THROW 50010,
            'Journal entry lines cannot be changed unless the entry is DRAFT.',
            1;
    END
END;

GO

/* ===== [finance].[vw_BalanceSheet] | TYPE=VIEW ===== */

CREATE   VIEW finance.vw_BalanceSheet
AS
SELECT
    A.AccountCode,
    A.AccountName,
    A.AccountType,
    A.NormalBalance,

    SUM(
        CASE
            WHEN A.NormalBalance = 'DEBIT'
                THEN L.DebitAmount - L.CreditAmount
            ELSE L.CreditAmount - L.DebitAmount
        END
    ) AS AccountBalance

FROM finance.ChartOfAccounts A
INNER JOIN finance.JournalEntryLines L
    ON L.AccountID = A.AccountID
INNER JOIN finance.JournalEntries JE
    ON JE.JournalEntryID = L.JournalEntryID
WHERE A.AccountType IN ('ASSET', 'LIABILITY', 'EQUITY')
  AND JE.EntryStatus IN ('POSTED', 'REVERSED')
GROUP BY
    A.AccountCode,
    A.AccountName,
    A.AccountType,
    A.NormalBalance;

GO

/* ===== [finance].[vw_CashFlow] | TYPE=VIEW ===== */

CREATE   VIEW finance.vw_CashFlow
AS
SELECT
    JE.EntryDate,
    JE.EntryNumber,
    JE.Description,
    A.AccountCode,
    A.AccountName,

    CASE
        WHEN L.DebitAmount > 0 THEN L.DebitAmount
        ELSE 0
    END AS CashInflow,

    CASE
        WHEN L.CreditAmount > 0 THEN L.CreditAmount
        ELSE 0
    END AS CashOutflow,

    L.DebitAmount - L.CreditAmount AS NetCashMovement

FROM finance.JournalEntryLines L
INNER JOIN finance.JournalEntries JE
    ON JE.JournalEntryID = L.JournalEntryID
INNER JOIN finance.ChartOfAccounts A
    ON A.AccountID = L.AccountID
WHERE A.AccountCode IN ('1001', '1002')
  AND JE.EntryStatus IN ('POSTED', 'REVERSED');

GO

/* ===== [finance].[vw_GeneralLedger] | TYPE=VIEW ===== */

CREATE   VIEW finance.vw_GeneralLedger
AS
SELECT
    A.AccountID,
    A.AccountCode,
    A.AccountName,
    A.AccountType,
    JE.JournalEntryID,
    JE.EntryNumber,
    JE.EntryDate,
    JE.Description AS EntryDescription,
    JE.EntryStatus,
    L.LineNumber,
    L.LineDescription,
    L.DebitAmount,
    L.CreditAmount,

    SUM(
        CASE
            WHEN A.NormalBalance = 'DEBIT'
                THEN L.DebitAmount - L.CreditAmount
            ELSE L.CreditAmount - L.DebitAmount
        END
    ) OVER (
        PARTITION BY A.AccountID
        ORDER BY JE.EntryDate, JE.JournalEntryID, L.LineNumber
        ROWS UNBOUNDED PRECEDING
    ) AS RunningBalance

FROM finance.JournalEntryLines L
INNER JOIN finance.JournalEntries JE
    ON JE.JournalEntryID = L.JournalEntryID
INNER JOIN finance.ChartOfAccounts A
    ON A.AccountID = L.AccountID
WHERE JE.EntryStatus IN ('POSTED', 'REVERSED');

GO

/* ===== [finance].[vw_IncomeStatement] | TYPE=VIEW ===== */

CREATE   VIEW finance.vw_IncomeStatement
AS
SELECT
    A.AccountCode,
    A.AccountName,
    A.AccountType,

    SUM(L.DebitAmount) AS TotalDebit,
    SUM(L.CreditAmount) AS TotalCredit,

    CASE
        WHEN A.AccountType = 'REVENUE'
            THEN SUM(L.CreditAmount - L.DebitAmount)
        WHEN A.AccountType = 'EXPENSE'
            THEN SUM(L.DebitAmount - L.CreditAmount)
    END AS AccountBalance

FROM finance.ChartOfAccounts A
INNER JOIN finance.JournalEntryLines L
    ON L.AccountID = A.AccountID
INNER JOIN finance.JournalEntries JE
    ON JE.JournalEntryID = L.JournalEntryID
WHERE A.AccountType IN ('REVENUE', 'EXPENSE')
  AND JE.EntryStatus IN ('POSTED', 'REVERSED')
GROUP BY
    A.AccountCode,
    A.AccountName,
    A.AccountType;

GO

/* ===== [finance].[vw_TrialBalance] | TYPE=VIEW ===== */

CREATE   VIEW finance.vw_TrialBalance
AS
SELECT
    A.AccountID,
    A.AccountCode,
    A.AccountName,
    A.AccountType,
    A.NormalBalance,

    SUM(L.DebitAmount) AS TotalDebit,
    SUM(L.CreditAmount) AS TotalCredit,

    SUM(L.DebitAmount - L.CreditAmount) AS NetDebitBalance,

    CASE
        WHEN SUM(L.DebitAmount - L.CreditAmount) > 0
            THEN SUM(L.DebitAmount - L.CreditAmount)
        ELSE 0
    END AS DebitBalance,

    CASE
        WHEN SUM(L.CreditAmount - L.DebitAmount) > 0
            THEN SUM(L.CreditAmount - L.DebitAmount)
        ELSE 0
    END AS CreditBalance

FROM finance.ChartOfAccounts A
LEFT JOIN finance.JournalEntryLines L
    ON L.AccountID = A.AccountID
LEFT JOIN finance.JournalEntries JE
    ON JE.JournalEntryID = L.JournalEntryID
    AND JE.EntryStatus IN ('POSTED', 'REVERSED')
WHERE A.IsPostable = 1
GROUP BY
    A.AccountID,
    A.AccountCode,
    A.AccountName,
    A.AccountType,
    A.NormalBalance;

GO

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

/* ===== [reporting].[vw_InventoryStatus] | TYPE=VIEW ===== */

-- 4. Inventory Status
CREATE   VIEW reporting.vw_InventoryStatus
AS
SELECT
    P.ProductID,
    P.SKU,
    P.ProductName,
    CAT.CategoryName,
    COUNT(S.StockID) AS WarehouseCount,
    SUM(S.QuantityOnHand) AS TotalQuantity,
    SUM(S.ReorderLevel) AS TotalReorderLevel,
    CAST(SUM(S.QuantityOnHand * S.UnitCost)
         AS DECIMAL(19,4)) AS InventoryValue,
    CASE
        WHEN SUM(S.QuantityOnHand) <= SUM(S.ReorderLevel)
            THEN 'LOW STOCK'
        ELSE 'AVAILABLE'
    END AS StockStatus
FROM catalog.Products P
LEFT JOIN catalog.Categories CAT ON P.CategoryID = CAT.CategoryID
LEFT JOIN inventory.Stock S ON P.ProductID = S.ProductID
GROUP BY
    P.ProductID, P.SKU, P.ProductName, CAT.CategoryName;

GO

/* ===== [reporting].[vw_MonthlySalesPerformance] | TYPE=VIEW ===== */

CREATE   VIEW reporting.vw_MonthlySalesPerformance
AS
WITH SalesData AS
(
    SELECT
        YEAR(O.OrderDate) AS SalesYear,
        MONTH(O.OrderDate) AS SalesMonth,
        COUNT(DISTINCT O.OrderID) AS TotalOrders,
        SUM(OI.Quantity) AS UnitsSold,
        SUM(OI.Quantity * OI.UnitPrice - OI.DiscountAmount)
            AS NetSales
    FROM sales.Orders O
    INNER JOIN sales.OrderItems OI
        ON O.OrderID = OI.OrderID
    WHERE O.OrderStatus <> 'Cancelled'
    GROUP BY YEAR(O.OrderDate), MONTH(O.OrderDate)
),
COGSData AS
(
    SELECT
        YEAR(O.OrderDate) AS SalesYear,
        MONTH(O.OrderDate) AS SalesMonth,
        SUM(JL.DebitAmount) AS COGS
    FROM finance.JournalEntries JE
    INNER JOIN finance.JournalEntryLines JL
        ON JE.JournalEntryID = JL.JournalEntryID
    INNER JOIN sales.Orders O
        ON O.OrderID = JE.ReferenceID
    WHERE JE.ReferenceType = 'SALES_COGS'
      AND JE.EntryStatus = 'POSTED'
    GROUP BY YEAR(O.OrderDate), MONTH(O.OrderDate)
)
SELECT
    S.SalesYear,
    S.SalesMonth,
    DATEFROMPARTS(S.SalesYear, S.SalesMonth, 1) AS MonthStart,
    S.TotalOrders,
    S.UnitsSold,
    CAST(S.NetSales AS DECIMAL(19,4)) AS NetSales,
    CAST(ISNULL(C.COGS, 0) AS DECIMAL(19,4)) AS COGS,
    CAST(S.NetSales - ISNULL(C.COGS, 0)
         AS DECIMAL(19,4)) AS GrossProfit,
    CAST(
        CASE WHEN S.NetSales = 0 THEN 0
        ELSE (S.NetSales - ISNULL(C.COGS, 0))
             * 100.0 / S.NetSales
        END AS DECIMAL(10,2)
    ) AS GrossProfitMargin
FROM SalesData S
LEFT JOIN COGSData C
    ON S.SalesYear = C.SalesYear
   AND S.SalesMonth = C.SalesMonth;

GO

/* ===== [reporting].[vw_OrderProfitability] | TYPE=VIEW ===== */

-- 6. Order Profitability
CREATE   VIEW reporting.vw_OrderProfitability
AS
WITH SalesTotals AS
(
    SELECT
        OrderID,
        SUM(Quantity * UnitPrice - DiscountAmount) AS NetSales
    FROM sales.OrderItems
    GROUP BY OrderID
),
COGSTotals AS
(
    SELECT
        JE.ReferenceID AS OrderID,
        SUM(JL.DebitAmount) AS COGS
    FROM finance.JournalEntries JE
    INNER JOIN finance.JournalEntryLines JL
        ON JE.JournalEntryID = JL.JournalEntryID
    WHERE JE.ReferenceType = 'SALES_COGS'
      AND JE.EntryStatus = 'POSTED'
    GROUP BY JE.ReferenceID
)
SELECT
    O.OrderID,
    O.OrderNumber,
    O.OrderDate,
    O.OrderStatus,
    C.CustomerID,
    CONCAT(C.FirstName, ' ', C.LastName) AS CustomerName,
    CAST(ISNULL(ST.NetSales, 0) AS DECIMAL(19,4)) AS NetSales,
    CAST(ISNULL(CT.COGS, 0) AS DECIMAL(19,4)) AS COGS,
    CAST(ISNULL(ST.NetSales, 0) - ISNULL(CT.COGS, 0)
         AS DECIMAL(19,4)) AS GrossProfit,
    CASE
        WHEN ISNULL(ST.NetSales, 0) = 0 THEN 0
        ELSE CAST(
            (ISNULL(ST.NetSales, 0) - ISNULL(CT.COGS, 0))
            * 100.0 / ST.NetSales
            AS DECIMAL(10,2)
        )
    END AS GrossProfitMargin
FROM sales.Orders O
INNER JOIN customers.Customers C ON O.CustomerID = C.CustomerID
LEFT JOIN SalesTotals ST ON O.OrderID = ST.OrderID
LEFT JOIN COGSTotals CT ON O.OrderID = CT.OrderID;

GO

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

/* ===== [reporting].[vw_ProductPerformance] | TYPE=VIEW ===== */

-- 3. Product Performance
CREATE   VIEW reporting.vw_ProductPerformance
AS
SELECT
    P.ProductID,
    P.SKU,
    P.ProductName,
    CAT.CategoryName,
    SUP.SupplierName,
    P.UnitPrice AS CurrentUnitPrice,
    P.IsActive,
    COUNT(DISTINCT OI.OrderID) AS TotalOrders,
    ISNULL(SUM(OI.Quantity), 0) AS UnitsSold,
    CAST(ISNULL(SUM(
        OI.Quantity * OI.UnitPrice - OI.DiscountAmount
    ), 0) AS DECIMAL(19,4)) AS TotalSales
FROM catalog.Products P
LEFT JOIN catalog.Categories CAT ON P.CategoryID = CAT.CategoryID
LEFT JOIN catalog.Suppliers SUP ON P.SupplierID = SUP.SupplierID
LEFT JOIN sales.OrderItems OI ON P.ProductID = OI.ProductID
GROUP BY
    P.ProductID, P.SKU, P.ProductName,
    CAT.CategoryName, SUP.SupplierName,
    P.UnitPrice, P.IsActive;

GO

/* ===== [reporting].[vw_SalesDetails] | TYPE=VIEW ===== */

-- 1. Sales Details
CREATE   VIEW reporting.vw_SalesDetails
AS
SELECT
    O.OrderID,
    O.OrderNumber,
    O.OrderDate,
    O.OrderStatus,
    C.CustomerID,
    CONCAT(C.FirstName, ' ', C.LastName) AS CustomerName,
    P.ProductID,
    P.SKU,
    P.ProductName,
    CAT.CategoryName,
    SUP.SupplierName,
    OI.Quantity,
    OI.UnitPrice,
    OI.DiscountAmount,
    CAST(OI.Quantity * OI.UnitPrice AS DECIMAL(19,4)) AS GrossSales,
    CAST(OI.Quantity * OI.UnitPrice - OI.DiscountAmount
         AS DECIMAL(19,4)) AS NetSales
FROM sales.Orders O
INNER JOIN sales.OrderItems OI ON O.OrderID = OI.OrderID
INNER JOIN customers.Customers C ON O.CustomerID = C.CustomerID
INNER JOIN catalog.Products P ON OI.ProductID = P.ProductID
LEFT JOIN catalog.Categories CAT ON P.CategoryID = CAT.CategoryID
LEFT JOIN catalog.Suppliers SUP ON P.SupplierID = SUP.SupplierID;

GO
