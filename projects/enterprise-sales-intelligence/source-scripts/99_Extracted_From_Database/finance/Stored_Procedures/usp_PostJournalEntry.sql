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
