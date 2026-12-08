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
