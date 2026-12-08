
USE EnterpriseSalesDB;
GO

CREATE TABLE finance.ChartOfAccounts
(
    AccountID INT IDENTITY(1,1) NOT NULL,

    AccountCode VARCHAR(20) NOT NULL,
    AccountName NVARCHAR(100) NOT NULL,

    AccountType VARCHAR(20) NOT NULL,

    ParentAccountID INT NULL,

    NormalBalance VARCHAR(6) NOT NULL,

    IsActive BIT NOT NULL
        CONSTRAINT DF_ChartOfAccounts_IsActive DEFAULT (1),

    IsPostable BIT NOT NULL
        CONSTRAINT DF_ChartOfAccounts_IsPostable DEFAULT (1),

    CreatedAt DATETIME2(0) NOT NULL
        CONSTRAINT DF_ChartOfAccounts_CreatedAt DEFAULT (SYSDATETIME()),

    Description NVARCHAR(250) NULL,

    CONSTRAINT PK_ChartOfAccounts
        PRIMARY KEY (AccountID),

    CONSTRAINT UQ_ChartOfAccounts_AccountCode
        UNIQUE (AccountCode),

    CONSTRAINT FK_ChartOfAccounts_Parent
        FOREIGN KEY (ParentAccountID)
        REFERENCES finance.ChartOfAccounts(AccountID),

    CONSTRAINT CK_ChartOfAccounts_AccountType
        CHECK
        (
            AccountType IN
            ('ASSET', 'LIABILITY', 'EQUITY', 'REVENUE', 'EXPENSE')
        ),

    CONSTRAINT CK_ChartOfAccounts_NormalBalance
        CHECK
        (
            (AccountType IN ('ASSET', 'EXPENSE')
                AND NormalBalance = 'DEBIT')
            OR
            (AccountType IN ('LIABILITY', 'EQUITY', 'REVENUE')
                AND NormalBalance = 'CREDIT')
        ),

    CONSTRAINT CK_ChartOfAccounts_AccountName
        CHECK (LEN(LTRIM(RTRIM(AccountName))) > 0),

    CONSTRAINT CK_ChartOfAccounts_AccountCode
        CHECK (LEN(LTRIM(RTRIM(AccountCode))) > 0),

    CONSTRAINT CK_ChartOfAccounts_NoSelfParent
        CHECK
        (
            ParentAccountID IS NULL
            OR ParentAccountID <> AccountID
        )
);
GO

CREATE NONCLUSTERED INDEX IX_ChartOfAccounts_ParentAccountID
ON finance.ChartOfAccounts(ParentAccountID);
GO
