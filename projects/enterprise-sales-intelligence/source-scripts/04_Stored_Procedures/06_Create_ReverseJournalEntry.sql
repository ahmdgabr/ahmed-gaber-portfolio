USE EnterpriseSalesDB;
GO

CREATE OR ALTER PROCEDURE finance.usp_ReverseJournalEntry
    @JournalEntryID BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Status VARCHAR(15);
        DECLARE @EntryNumber VARCHAR(30);
        DECLARE @ReversalID BIGINT;
        DECLARE @NewEntryNumber VARCHAR(30);

        SELECT
            @Status = EntryStatus,
            @EntryNumber = EntryNumber
        FROM finance.JournalEntries WITH (UPDLOCK, HOLDLOCK)
        WHERE JournalEntryID = @JournalEntryID;

        IF @Status IS NULL
            THROW 50030, 'Original journal entry not found.', 1;

        IF @Status <> 'POSTED'
            THROW 50031, 'Only POSTED entries can be reversed.', 1;

        SET @NewEntryNumber =
            'REV-' + RIGHT(REPLICATE('0', 20) +
            CONVERT(VARCHAR(20), @JournalEntryID), 20);

        INSERT INTO finance.JournalEntries
        (
            EntryNumber, EntryDate, Description,
            ReferenceType, ReferenceID
        )
        VALUES
        (
            @NewEntryNumber, CAST(SYSDATETIME() AS DATE),
            N'Reversal of ' + @EntryNumber,
            'REVERSAL', @JournalEntryID
        );

        SET @ReversalID = CONVERT(BIGINT, SCOPE_IDENTITY());

        INSERT INTO finance.JournalEntryLines
        (
            JournalEntryID, LineNumber, AccountID,
            LineDescription, DebitAmount, CreditAmount
        )
        SELECT
            @ReversalID,
            LineNumber,
            AccountID,
            N'Reversal: ' + COALESCE(LineDescription, N''),
            CreditAmount,
            DebitAmount
        FROM finance.JournalEntryLines
        WHERE JournalEntryID = @JournalEntryID;

        EXEC finance.usp_PostJournalEntry
            @JournalEntryID = @ReversalID;

        UPDATE finance.JournalEntries
        SET EntryStatus = 'REVERSED',
            ReversedAt = SYSDATETIME()
        WHERE JournalEntryID = @JournalEntryID;

        COMMIT TRANSACTION;

        SELECT
            'REVERSED' AS Result,
            @JournalEntryID AS OriginalJournalEntryID,
            @ReversalID AS ReversalJournalEntryID,
            @NewEntryNumber AS ReversalEntryNumber;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
