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
