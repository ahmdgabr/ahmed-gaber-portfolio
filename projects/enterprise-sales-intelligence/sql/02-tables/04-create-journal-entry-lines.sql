/*
    Project: EnterpriseSalesDB
    Object: finance.JournalEntryLines
    Purpose: Stores the debit/credit lines belonging to each journal entry.

    Design notes:
    - Each line belongs to one journal entry and one posting account.
    - A line must contain either a debit OR a credit amount, never both.
    - Both amounts are non-negative; the selected side must be greater than zero.
    - Journal-level balancing (total debits = total credits) is enforced
      by the posting stored procedure, because it is a cross-row rule.
*/

USE EnterpriseSalesDB;
GO

CREATE TABLE finance.JournalEntryLines
(
    JournalEntryLineID BIGINT IDENTITY(1,1) NOT NULL,
    JournalEntryID BIGINT NOT NULL,
    LineNumber SMALLINT NOT NULL,
    AccountID INT NOT NULL,
    LineDescription NVARCHAR(250) NULL,

    DebitAmount DECIMAL(19,4) NOT NULL
        CONSTRAINT DF_JournalEntryLines_DebitAmount DEFAULT (0),

    CreditAmount DECIMAL(19,4) NOT NULL
        CONSTRAINT DF_JournalEntryLines_CreditAmount DEFAULT (0),

    CreatedAt DATETIME2(0) NOT NULL
        CONSTRAINT DF_JournalEntryLines_CreatedAt DEFAULT (SYSDATETIME()),

    CONSTRAINT PK_JournalEntryLines
        PRIMARY KEY (JournalEntryLineID),

    CONSTRAINT FK_JournalEntryLines_JournalEntries
        FOREIGN KEY (JournalEntryID)
        REFERENCES finance.JournalEntries(JournalEntryID),

    CONSTRAINT FK_JournalEntryLines_ChartOfAccounts
        FOREIGN KEY (AccountID)
        REFERENCES finance.ChartOfAccounts(AccountID),

    CONSTRAINT UQ_JournalEntryLines_Entry_LineNumber
        UNIQUE (JournalEntryID, LineNumber),

    CONSTRAINT CK_JournalEntryLines_LineNumber
        CHECK (LineNumber > 0),

    CONSTRAINT CK_JournalEntryLines_Amounts
        CHECK
        (
            DebitAmount >= 0
            AND CreditAmount >= 0
            AND
            (
                (DebitAmount > 0 AND CreditAmount = 0)
                OR
                (CreditAmount > 0 AND DebitAmount = 0)
            )
        )
);
GO

CREATE NONCLUSTERED INDEX IX_JournalEntryLines_AccountID
    ON finance.JournalEntryLines (AccountID);
GO

CREATE NONCLUSTERED INDEX IX_JournalEntryLines_JournalEntryID_AccountID
    ON finance.JournalEntryLines (JournalEntryID, AccountID);
GO

-- Verify table creation and its columns.
SELECT
    c.name AS ColumnName,
    TYPE_NAME(c.user_type_id) AS DataType,
    c.max_length AS MaxLength,
    c.is_nullable AS IsNullable
FROM sys.columns AS c
WHERE c.object_id = OBJECT_ID('finance.JournalEntryLines')
ORDER BY c.column_id;
GO
