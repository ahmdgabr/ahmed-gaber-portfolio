/*
    Project: EnterpriseSalesDB
    Object: finance.JournalEntries
    Purpose: Journal entry header (accounting transaction metadata).

    Notes:
    - This table stores the header only. Debit/credit lines will be stored separately.
    - Cross-row balancing (total debit = total credit) will be enforced
      by a posting stored procedure, not by a row-level CHECK constraint.
    - ReferenceType + ReferenceID are a polymorphic reference, not a real FK.
*/

USE EnterpriseSalesDB;
GO

CREATE TABLE finance.JournalEntries
(
    JournalEntryID BIGINT IDENTITY(1,1) NOT NULL,
    EntryNumber VARCHAR(30) NOT NULL,
    EntryDate DATE NOT NULL,
    [Description] NVARCHAR(250) NOT NULL,

    ReferenceType VARCHAR(30) NULL,
    ReferenceID BIGINT NULL,

    EntryStatus VARCHAR(15) NOT NULL
        CONSTRAINT DF_JournalEntries_EntryStatus DEFAULT ('DRAFT'),

    CreatedAt DATETIME2(0) NOT NULL
        CONSTRAINT DF_JournalEntries_CreatedAt DEFAULT (SYSDATETIME()),

    PostedAt DATETIME2(0) NULL,
    ReversedAt DATETIME2(0) NULL,

    CONSTRAINT PK_JournalEntries
        PRIMARY KEY (JournalEntryID),

    CONSTRAINT UQ_JournalEntries_EntryNumber
        UNIQUE (EntryNumber),

    CONSTRAINT CK_JournalEntries_EntryStatus
        CHECK (EntryStatus IN ('DRAFT', 'POSTED', 'REVERSED')),

    CONSTRAINT CK_JournalEntries_StatusDates
        CHECK
        (
            (EntryStatus = 'DRAFT'
                AND PostedAt IS NULL
                AND ReversedAt IS NULL)
            OR
            (EntryStatus = 'POSTED'
                AND PostedAt IS NOT NULL
                AND ReversedAt IS NULL)
            OR
            (EntryStatus = 'REVERSED'
                AND PostedAt IS NOT NULL
                AND ReversedAt IS NOT NULL)
        ),

    CONSTRAINT CK_JournalEntries_ReferencePair
        CHECK
        (
            (ReferenceType IS NULL AND ReferenceID IS NULL)
            OR
            (ReferenceType IS NOT NULL AND ReferenceID IS NOT NULL)
        ),

    CONSTRAINT CK_JournalEntries_Description
        CHECK (LEN(LTRIM(RTRIM([Description]))) > 0)
);
GO

CREATE INDEX IX_JournalEntries_EntryDate
    ON finance.JournalEntries (EntryDate);
GO

CREATE INDEX IX_JournalEntries_EntryStatus_EntryDate
    ON finance.JournalEntries (EntryStatus, EntryDate);
GO
