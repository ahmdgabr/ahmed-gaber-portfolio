USE EnterpriseSalesDB;
GO

SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    -- Level 1: Main account groups (non-postable)
    INSERT INTO finance.ChartOfAccounts
        (AccountCode, AccountName, AccountType, ParentAccountID,
         NormalBalance, IsActive, IsPostable, Description)
    SELECT v.AccountCode, v.AccountName, v.AccountType, NULL,
           v.NormalBalance, 1, 0, v.Description
    FROM (VALUES
        ('1000', N'Assets',      'ASSET',     'DEBIT',  N'Main assets group'),
        ('2000', N'Liabilities', 'LIABILITY', 'CREDIT', N'Main liabilities group'),
        ('3000', N'Equity',      'EQUITY',    'CREDIT', N'Main equity group'),
        ('4000', N'Revenue',     'REVENUE',   'CREDIT', N'Main revenue group'),
        ('5000', N'Expenses',    'EXPENSE',   'DEBIT',  N'Main expenses group')
    ) AS v(AccountCode, AccountName, AccountType, NormalBalance, Description)
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM finance.ChartOfAccounts AS existing
        WHERE existing.AccountCode = v.AccountCode
    );

    -- Level 2: Posting accounts
    INSERT INTO finance.ChartOfAccounts
        (AccountCode, AccountName, AccountType, ParentAccountID,
         NormalBalance, IsActive, IsPostable, Description)
    SELECT
        v.AccountCode,
        v.AccountName,
        v.AccountType,
        parent.AccountID,
        v.NormalBalance,
        1,
        1,
        v.Description
    FROM (VALUES
        ('1100', N'Cash on Hand',       'ASSET',     '1000', 'DEBIT',  N'Physical cash held by the business'),
        ('1110', N'Bank Account',       'ASSET',     '1000', 'DEBIT',  N'Business bank balance'),
        ('1200', N'Accounts Receivable','ASSET',     '1000', 'DEBIT',  N'Amounts due from customers'),
        ('1300', N'Inventory',          'ASSET',     '1000', 'DEBIT',  N'Goods held for resale'),

        ('2100', N'Accounts Payable',   'LIABILITY', '2000', 'CREDIT', N'Amounts owed to suppliers'),
        ('2200', N'Tax Payable',        'LIABILITY', '2000', 'CREDIT', N'Taxes payable'),

        ('3100', N'Owner Capital',      'EQUITY',    '3000', 'CREDIT', N'Capital contributed by the owner'),
        ('3200', N'Retained Earnings',  'EQUITY',    '3000', 'CREDIT', N'Accumulated retained profits'),

        ('4100', N'Sales Revenue',      'REVENUE',   '4000', 'CREDIT', N'Revenue earned from product sales'),

        ('5100', N'Cost of Goods Sold', 'EXPENSE',   '5000', 'DEBIT',  N'Cost of inventory sold'),
        ('5200', N'Salaries Expense',   'EXPENSE',   '5000', 'DEBIT',  N'Employee salary costs'),
        ('5300', N'Rent Expense',      'EXPENSE',   '5000', 'DEBIT',  N'Rent and premises costs'),
        ('5400', N'Utilities Expense', 'EXPENSE',   '5000', 'DEBIT',  N'Electricity, water and other utilities')
    ) AS v(AccountCode, AccountName, AccountType, ParentCode, NormalBalance, Description)
    INNER JOIN finance.ChartOfAccounts AS parent
        ON parent.AccountCode = v.ParentCode
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM finance.ChartOfAccounts AS existing
        WHERE existing.AccountCode = v.AccountCode
    );

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

-- Verify account hierarchy
SELECT
    child.AccountCode,
    child.AccountName,
    child.AccountType,
    parent.AccountCode AS ParentAccountCode,
    parent.AccountName AS ParentAccountName,
    child.NormalBalance,
    child.IsPostable,
    child.IsActive
FROM finance.ChartOfAccounts AS child
LEFT JOIN finance.ChartOfAccounts AS parent
    ON parent.AccountID = child.ParentAccountID
ORDER BY child.AccountCode;
GO
