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
