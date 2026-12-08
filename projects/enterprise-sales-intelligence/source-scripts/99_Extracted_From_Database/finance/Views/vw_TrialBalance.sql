/* ===== [finance].[vw_TrialBalance] | TYPE=VIEW ===== */

CREATE   VIEW finance.vw_TrialBalance
AS
SELECT
    A.AccountID,
    A.AccountCode,
    A.AccountName,
    A.AccountType,
    A.NormalBalance,

    SUM(L.DebitAmount) AS TotalDebit,
    SUM(L.CreditAmount) AS TotalCredit,

    SUM(L.DebitAmount - L.CreditAmount) AS NetDebitBalance,

    CASE
        WHEN SUM(L.DebitAmount - L.CreditAmount) > 0
            THEN SUM(L.DebitAmount - L.CreditAmount)
        ELSE 0
    END AS DebitBalance,

    CASE
        WHEN SUM(L.CreditAmount - L.DebitAmount) > 0
            THEN SUM(L.CreditAmount - L.DebitAmount)
        ELSE 0
    END AS CreditBalance

FROM finance.ChartOfAccounts A
LEFT JOIN finance.JournalEntryLines L
    ON L.AccountID = A.AccountID
LEFT JOIN finance.JournalEntries JE
    ON JE.JournalEntryID = L.JournalEntryID
    AND JE.EntryStatus IN ('POSTED', 'REVERSED')
WHERE A.IsPostable = 1
GROUP BY
    A.AccountID,
    A.AccountCode,
    A.AccountName,
    A.AccountType,
    A.NormalBalance;

GO
