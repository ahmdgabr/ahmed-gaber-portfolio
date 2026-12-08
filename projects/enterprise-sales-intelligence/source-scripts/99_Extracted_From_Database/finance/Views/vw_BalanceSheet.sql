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
