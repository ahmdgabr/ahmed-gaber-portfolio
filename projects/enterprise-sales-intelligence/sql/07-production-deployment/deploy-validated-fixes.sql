USE [EnterpriseSalesDB];
GO
-- SOURCE: 02_SQL_Scripts\07_Test_Fixes_Validated\vw_TrialBalance.sql
/* Validated on disposable test DB EnterpriseSalesDB_TEST_TEMP; source definition extracted after patch. */
CREATE OR ALTER VIEW finance.vw_TrialBalance
AS
SELECT A.AccountID,A.AccountCode,A.AccountName,A.AccountType,A.NormalBalance,
 SUM(L.DebitAmount) AS TotalDebit,SUM(L.CreditAmount) AS TotalCredit,SUM(L.DebitAmount-L.CreditAmount) AS NetDebitBalance,
 CASE WHEN SUM(L.DebitAmount-L.CreditAmount)>0 THEN SUM(L.DebitAmount-L.CreditAmount) ELSE 0 END AS DebitBalance,
 CASE WHEN SUM(L.CreditAmount-L.DebitAmount)>0 THEN SUM(L.CreditAmount-L.DebitAmount) ELSE 0 END AS CreditBalance
FROM finance.ChartOfAccounts A LEFT JOIN finance.JournalEntryLines L ON L.AccountID=A.AccountID
 AND EXISTS(SELECT 1 FROM finance.JournalEntries JE WHERE JE.JournalEntryID=L.JournalEntryID AND JE.EntryStatus IN ('POSTED','REVERSED'))
WHERE A.IsPostable=1 GROUP BY A.AccountID,A.AccountCode,A.AccountName,A.AccountType,A.NormalBalance;
GO


GO
-- SOURCE: 02_SQL_Scripts\07_Test_Fixes_Validated\vw_CashFlow.sql
/* Validated on disposable test DB EnterpriseSalesDB_TEST_TEMP; source definition extracted after patch. */
CREATE OR ALTER VIEW finance.vw_CashFlow
AS
SELECT JE.EntryDate,JE.EntryNumber,JE.Description,A.AccountCode,A.AccountName,
 CASE WHEN L.DebitAmount>0 THEN L.DebitAmount ELSE 0 END AS CashInflow,
 CASE WHEN L.CreditAmount>0 THEN L.CreditAmount ELSE 0 END AS CashOutflow,
 L.DebitAmount-L.CreditAmount AS NetCashMovement
FROM finance.JournalEntryLines L JOIN finance.JournalEntries JE ON JE.JournalEntryID=L.JournalEntryID
JOIN finance.ChartOfAccounts A ON A.AccountID=L.AccountID
WHERE A.AccountCode IN ('1100','1110') AND JE.EntryStatus IN ('POSTED','REVERSED');
GO


GO
-- SOURCE: 02_SQL_Scripts\07_Test_Fixes_Validated\usp_PostPayment.sql
/* Validated on disposable test DB EnterpriseSalesDB_TEST_TEMP; source definition extracted after patch. */
CREATE OR ALTER PROCEDURE finance.usp_PostPayment @PaymentID BIGINT
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @Status VARCHAR(20),@Method VARCHAR(30),@Amount DECIMAL(19,4),@PaymentDate DATE,@OrderID BIGINT,@SalesAmount DECIMAL(19,4),@PaidAmount DECIMAL(19,4),@CashAccountID INT,@ARAccountID INT,@JournalEntryID BIGINT,@EntryNumber VARCHAR(30),@LockedOrderID BIGINT;
  SELECT @Status=PaymentStatus,@Method=PaymentMethod,@Amount=Amount,@PaymentDate=CAST(PaymentDate AS DATE),@OrderID=OrderID FROM finance.Payments WITH (UPDLOCK,HOLDLOCK) WHERE PaymentID=@PaymentID;
  IF @Status IS NULL THROW 50040,'Payment not found.',1;
  IF @Status<>'Successful' THROW 50041,'Only successful payments can be posted.',1;
  IF EXISTS(SELECT 1 FROM finance.JournalEntries WHERE ReferenceType='PAYMENT' AND ReferenceID=@PaymentID) THROW 50042,'This payment has already been posted.',1;
  SELECT @LockedOrderID=OrderID FROM sales.Orders WITH (UPDLOCK,HOLDLOCK) WHERE OrderID=@OrderID;
  IF @LockedOrderID IS NULL THROW 50046,'Related order not found.',1;
  SELECT @SalesAmount=SUM(JL.CreditAmount) FROM finance.JournalEntries JE JOIN finance.JournalEntryLines JL ON JE.JournalEntryID=JL.JournalEntryID JOIN finance.ChartOfAccounts CA ON JL.AccountID=CA.AccountID WHERE JE.ReferenceType='SALES_ORDER' AND JE.ReferenceID=@OrderID AND JE.EntryStatus='POSTED' AND CA.AccountCode='4100';
  IF @SalesAmount IS NULL THROW 50044,'Order has no posted sales entry.',1;
  SELECT @PaidAmount=ISNULL(SUM(P.Amount),0) FROM finance.Payments P JOIN finance.JournalEntries JE ON JE.ReferenceType='PAYMENT' AND JE.ReferenceID=P.PaymentID AND JE.EntryStatus='POSTED' WHERE P.OrderID=@OrderID;
  IF @Amount>(@SalesAmount-@PaidAmount) THROW 50045,'Payment exceeds remaining order balance.',1;
  SELECT @CashAccountID=AccountID FROM finance.ChartOfAccounts WHERE AccountCode=CASE WHEN @Method='Cash' THEN '1100' ELSE '1110' END AND IsActive=1 AND IsPostable=1;
  SELECT @ARAccountID=AccountID FROM finance.ChartOfAccounts WHERE AccountCode='1200' AND IsActive=1 AND IsPostable=1;
  IF @CashAccountID IS NULL OR @ARAccountID IS NULL THROW 50043,'Required financial accounts are unavailable.',1;
  SET @EntryNumber='PAY-'+CONVERT(VARCHAR(20),@PaymentID);
  INSERT finance.JournalEntries(EntryNumber,EntryDate,Description,ReferenceType,ReferenceID) VALUES(@EntryNumber,COALESCE(@PaymentDate,CAST(SYSDATETIME() AS DATE)),N'Payment received - ID '+CONVERT(NVARCHAR(20),@PaymentID),'PAYMENT',@PaymentID);
  SET @JournalEntryID=SCOPE_IDENTITY();
  INSERT finance.JournalEntryLines(JournalEntryID,LineNumber,AccountID,LineDescription,DebitAmount,CreditAmount) VALUES(@JournalEntryID,1,@CashAccountID,N'Payment received',@Amount,0),(@JournalEntryID,2,@ARAccountID,N'Receivable settlement',0,@Amount);
  EXEC finance.usp_PostJournalEntry @JournalEntryID=@JournalEntryID;
  COMMIT TRANSACTION; SELECT 'SUCCESS' Result,@PaymentID PaymentID,@JournalEntryID JournalEntryID,@EntryNumber EntryNumber,@Amount PostedAmount;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK TRANSACTION; THROW; END CATCH
END;
GO


GO
-- SOURCE: 02_SQL_Scripts\07_Test_Fixes_Validated\usp_PostSalesCOGS.sql
/* Validated on disposable test DB EnterpriseSalesDB_TEST_TEMP; source definition extracted after patch. */
CREATE OR ALTER PROCEDURE finance.usp_PostSalesCOGS @OrderID BIGINT
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @OrderStatus VARCHAR(30),@COGSAmount DECIMAL(19,4),@InventoryAccountID INT,@COGSAccountID INT,@JournalEntryID BIGINT,@EntryNumber VARCHAR(30);
  SELECT @OrderStatus=OrderStatus FROM sales.Orders WITH (UPDLOCK,HOLDLOCK) WHERE OrderID=@OrderID;
  IF @OrderStatus IS NULL THROW 50070,'Order not found.',1;
  IF @OrderStatus NOT IN ('Confirmed','Shipped','Delivered') THROW 50071,'Order status is not eligible for COGS posting.',1;
  IF NOT EXISTS(SELECT 1 FROM finance.JournalEntries WHERE ReferenceType='SALES_ORDER' AND ReferenceID=@OrderID AND EntryStatus='POSTED') THROW 50072,'Post the sales order first.',1;
  IF EXISTS(SELECT 1 FROM finance.JournalEntries WHERE ReferenceType='SALES_COGS' AND ReferenceID=@OrderID) THROW 50073,'COGS already posted.',1;
  IF EXISTS(SELECT OI.ProductID FROM sales.OrderItems OI LEFT JOIN (SELECT ProductID,SUM(QuantityOnHand) AvailableQty FROM inventory.Stock GROUP BY ProductID) ST ON ST.ProductID=OI.ProductID WHERE OI.OrderID=@OrderID GROUP BY OI.ProductID HAVING SUM(OI.Quantity)>ISNULL(MAX(ST.AvailableQty),0)) THROW 50076,'Insufficient stock for this order.',1;
  ;WITH ProductCost AS (SELECT ProductID,SUM(QuantityOnHand*UnitCost)/NULLIF(SUM(QuantityOnHand),0) AverageCost FROM inventory.Stock GROUP BY ProductID)
  SELECT @COGSAmount=SUM(OI.Quantity*PC.AverageCost) FROM sales.OrderItems OI JOIN ProductCost PC ON PC.ProductID=OI.ProductID WHERE OI.OrderID=@OrderID;
  IF @COGSAmount IS NULL OR @COGSAmount<=0 THROW 50074,'Invalid COGS amount. Check stock costs.',1;
  SELECT @InventoryAccountID=AccountID FROM finance.ChartOfAccounts WHERE AccountCode='1300' AND IsActive=1 AND IsPostable=1;
  SELECT @COGSAccountID=AccountID FROM finance.ChartOfAccounts WHERE AccountCode='5100' AND IsActive=1 AND IsPostable=1;
  IF @InventoryAccountID IS NULL OR @COGSAccountID IS NULL THROW 50075,'Required accounts are unavailable.',1;
  SET @EntryNumber='COGS-'+CONVERT(VARCHAR(20),@OrderID);
  INSERT finance.JournalEntries(EntryNumber,EntryDate,Description,ReferenceType,ReferenceID) VALUES(@EntryNumber,CAST(SYSDATETIME() AS DATE),N'Cost of goods sold - Order '+CONVERT(NVARCHAR(20),@OrderID),'SALES_COGS',@OrderID);
  SET @JournalEntryID=SCOPE_IDENTITY();
  INSERT finance.JournalEntryLines(JournalEntryID,LineNumber,AccountID,LineDescription,DebitAmount,CreditAmount) VALUES(@JournalEntryID,1,@COGSAccountID,N'Cost of goods sold',@COGSAmount,0),(@JournalEntryID,2,@InventoryAccountID,N'Inventory reduction',0,@COGSAmount);
  EXEC finance.usp_PostJournalEntry @JournalEntryID=@JournalEntryID;
  COMMIT TRANSACTION; SELECT 'SUCCESS' Result,@OrderID OrderID,@JournalEntryID JournalEntryID,@COGSAmount COGSAmount;
 END TRY BEGIN CATCH IF @@TRANCOUNT>0 ROLLBACK TRANSACTION; THROW; END CATCH
END;
GO


GO
-- SOURCE: 02_SQL_Scripts\07_Test_Fixes_Validated\trg_Protect_JournalEntries.sql
/* Validated on disposable test DB EnterpriseSalesDB_TEST_TEMP; source definition extracted after patch. */
CREATE OR ALTER TRIGGER finance.trg_Protect_JournalEntries ON finance.JournalEntries AFTER UPDATE,DELETE
AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM deleted WHERE EntryStatus IN ('POSTED','REVERSED')) AND EXISTS(SELECT 1 FROM deleted D LEFT JOIN inserted I ON I.JournalEntryID=D.JournalEntryID WHERE I.JournalEntryID IS NULL AND D.EntryStatus IN ('POSTED','REVERSED')) THROW 50020,'Posted or reversed journal entries cannot be deleted.',1;
 IF EXISTS(SELECT 1 FROM deleted D JOIN inserted I ON I.JournalEntryID=D.JournalEntryID WHERE D.EntryStatus='REVERSED'
 OR (D.EntryStatus='POSTED' AND (I.EntryStatus NOT IN ('POSTED','REVERSED') OR I.EntryNumber<>D.EntryNumber OR I.EntryDate<>D.EntryDate OR I.Description<>D.Description OR ISNULL(I.ReferenceType,'')<>ISNULL(D.ReferenceType,'') OR ISNULL(I.ReferenceID,-1)<>ISNULL(D.ReferenceID,-1) OR I.CreatedAt<>D.CreatedAt OR (I.PostedAt<>D.PostedAt OR (I.PostedAt IS NULL AND D.PostedAt IS NOT NULL) OR (I.PostedAt IS NOT NULL AND D.PostedAt IS NULL)) OR (I.EntryStatus='REVERSED' AND I.ReversedAt IS NULL) OR (I.EntryStatus='POSTED' AND I.ReversedAt IS NOT NULL))) OR (D.EntryStatus='DRAFT' AND I.EntryStatus NOT IN ('DRAFT','POSTED'))) THROW 50021,'Invalid modification or status transition for journal entry.',1;
END;
GO


GO
