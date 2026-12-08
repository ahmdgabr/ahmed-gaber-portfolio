/* ===== [finance].[vw_CashFlow] | TYPE=VIEW ===== */

CREATE   VIEW finance.vw_CashFlow
AS
SELECT
    JE.EntryDate,
    JE.EntryNumber,
    JE.Description,
    A.AccountCode,
    A.AccountName,

    CASE
        WHEN L.DebitAmount > 0 THEN L.DebitAmount
        ELSE 0
    END AS CashInflow,

    CASE
        WHEN L.CreditAmount > 0 THEN L.CreditAmount
        ELSE 0
    END AS CashOutflow,

    L.DebitAmount - L.CreditAmount AS NetCashMovement

FROM finance.JournalEntryLines L
INNER JOIN finance.JournalEntries JE
    ON JE.JournalEntryID = L.JournalEntryID
INNER JOIN finance.ChartOfAccounts A
    ON A.AccountID = L.AccountID
WHERE A.AccountCode IN ('1001', '1002')
  AND JE.EntryStatus IN ('POSTED', 'REVERSED');

GO
