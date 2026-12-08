/* ===== [finance].[vw_IncomeStatement] | TYPE=VIEW ===== */

CREATE   VIEW finance.vw_IncomeStatement
AS
SELECT
    A.AccountCode,
    A.AccountName,
    A.AccountType,

    SUM(L.DebitAmount) AS TotalDebit,
    SUM(L.CreditAmount) AS TotalCredit,

    CASE
        WHEN A.AccountType = 'REVENUE'
            THEN SUM(L.CreditAmount - L.DebitAmount)
        WHEN A.AccountType = 'EXPENSE'
            THEN SUM(L.DebitAmount - L.CreditAmount)
    END AS AccountBalance

FROM finance.ChartOfAccounts A
INNER JOIN finance.JournalEntryLines L
    ON L.AccountID = A.AccountID
INNER JOIN finance.JournalEntries JE
    ON JE.JournalEntryID = L.JournalEntryID
WHERE A.AccountType IN ('REVENUE', 'EXPENSE')
  AND JE.EntryStatus IN ('POSTED', 'REVERSED')
GROUP BY
    A.AccountCode,
    A.AccountName,
    A.AccountType;

GO
