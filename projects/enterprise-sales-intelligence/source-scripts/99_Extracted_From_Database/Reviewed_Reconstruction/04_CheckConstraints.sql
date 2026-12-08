ALTER TABLE [catalog].[Products] WITH CHECK ADD CONSTRAINT [CK_Products_Name] CHECK (len(ltrim(rtrim([ProductName])))>(0));
GO

ALTER TABLE [catalog].[Products] WITH CHECK ADD CONSTRAINT [CK_Products_UnitPrice] CHECK ([UnitPrice]>=(0));
GO

ALTER TABLE [catalog].[Suppliers] WITH CHECK ADD CONSTRAINT [CK_Suppliers_Name] CHECK (len(ltrim(rtrim([SupplierName])))>(0));
GO

ALTER TABLE [customers].[Addresses] WITH CHECK ADD CONSTRAINT [CK_Addresses_AddressLine] CHECK (len(ltrim(rtrim([AddressLine])))>(0));
GO

ALTER TABLE [customers].[Customers] WITH CHECK ADD CONSTRAINT [CK_Customers_Email_NotEmpty] CHECK (len(ltrim(rtrim([Email])))>(0));
GO

ALTER TABLE [finance].[ChartOfAccounts] WITH CHECK ADD CONSTRAINT [CK_ChartOfAccounts_AccountCode] CHECK (len(ltrim(rtrim([AccountCode])))>(0));
GO

ALTER TABLE [finance].[ChartOfAccounts] WITH CHECK ADD CONSTRAINT [CK_ChartOfAccounts_AccountName] CHECK (len(ltrim(rtrim([AccountName])))>(0));
GO

ALTER TABLE [finance].[ChartOfAccounts] WITH CHECK ADD CONSTRAINT [CK_ChartOfAccounts_AccountType] CHECK ([AccountType]='EXPENSE' OR [AccountType]='REVENUE' OR [AccountType]='EQUITY' OR [AccountType]='LIABILITY' OR [AccountType]='ASSET');
GO

ALTER TABLE [finance].[ChartOfAccounts] WITH CHECK ADD CONSTRAINT [CK_ChartOfAccounts_NormalBalance] CHECK (([AccountType]='EXPENSE' OR [AccountType]='ASSET') AND [NormalBalance]='DEBIT' OR ([AccountType]='REVENUE' OR [AccountType]='EQUITY' OR [AccountType]='LIABILITY') AND [NormalBalance]='CREDIT');
GO

ALTER TABLE [finance].[ChartOfAccounts] WITH CHECK ADD CONSTRAINT [CK_ChartOfAccounts_NoSelfParent] CHECK ([ParentAccountID] IS NULL OR [ParentAccountID]<>[AccountID]);
GO

ALTER TABLE [finance].[JournalEntries] WITH CHECK ADD CONSTRAINT [CK_JournalEntries_Description] CHECK (len(ltrim(rtrim([Description])))>(0));
GO

ALTER TABLE [finance].[JournalEntries] WITH CHECK ADD CONSTRAINT [CK_JournalEntries_EntryStatus] CHECK ([EntryStatus]='REVERSED' OR [EntryStatus]='POSTED' OR [EntryStatus]='DRAFT');
GO

ALTER TABLE [finance].[JournalEntries] WITH CHECK ADD CONSTRAINT [CK_JournalEntries_ReferencePair] CHECK ([ReferenceType] IS NULL AND [ReferenceID] IS NULL OR [ReferenceType] IS NOT NULL AND [ReferenceID] IS NOT NULL);
GO

ALTER TABLE [finance].[JournalEntries] WITH CHECK ADD CONSTRAINT [CK_JournalEntries_StatusDates] CHECK ([EntryStatus]='DRAFT' AND [PostedAt] IS NULL AND [ReversedAt] IS NULL OR [EntryStatus]='POSTED' AND [PostedAt] IS NOT NULL AND [ReversedAt] IS NULL OR [EntryStatus]='REVERSED' AND [PostedAt] IS NOT NULL AND [ReversedAt] IS NOT NULL);
GO

ALTER TABLE [finance].[JournalEntryLines] WITH CHECK ADD CONSTRAINT [CK_JournalEntryLines_Amounts] CHECK ([DebitAmount]>=(0) AND [CreditAmount]>=(0) AND ([DebitAmount]>(0) AND [CreditAmount]=(0) OR [CreditAmount]>(0) AND [DebitAmount]=(0)));
GO

ALTER TABLE [finance].[JournalEntryLines] WITH CHECK ADD CONSTRAINT [CK_JournalEntryLines_LineNumber] CHECK ([LineNumber]>(0));
GO

ALTER TABLE [finance].[Payments] WITH CHECK ADD CONSTRAINT [CK_Payments_Amount] CHECK ([Amount]>(0));
GO

ALTER TABLE [finance].[Payments] WITH CHECK ADD CONSTRAINT [CK_Payments_Method] CHECK ([PaymentMethod]='BankTransfer' OR [PaymentMethod]='Wallet' OR [PaymentMethod]='Cash' OR [PaymentMethod]='DebitCard' OR [PaymentMethod]='CreditCard');
GO

ALTER TABLE [finance].[Payments] WITH CHECK ADD CONSTRAINT [CK_Payments_Status] CHECK ([PaymentStatus]='Cancelled' OR [PaymentStatus]='Failed' OR [PaymentStatus]='Successful' OR [PaymentStatus]='Pending');
GO

ALTER TABLE [finance].[Refunds] WITH CHECK ADD CONSTRAINT [CK_Refunds_Amount] CHECK ([RefundAmount]>(0));
GO

ALTER TABLE [finance].[Refunds] WITH CHECK ADD CONSTRAINT [CK_Refunds_Status] CHECK ([RefundStatus]='Completed' OR [RefundStatus]='Rejected' OR [RefundStatus]='Approved' OR [RefundStatus]='Pending');
GO

ALTER TABLE [inventory].[Stock] WITH CHECK ADD CONSTRAINT [CK_Stock_Quantity] CHECK ([QuantityOnHand]>=(0));
GO

ALTER TABLE [inventory].[Stock] WITH CHECK ADD CONSTRAINT [CK_Stock_ReorderLevel] CHECK ([ReorderLevel]>=(0));
GO

ALTER TABLE [inventory].[StockMovements] WITH CHECK ADD CONSTRAINT [CK_StockMovements_Quantity] CHECK ([Quantity]>(0));
GO

ALTER TABLE [inventory].[StockMovements] WITH CHECK ADD CONSTRAINT [CK_StockMovements_Type] CHECK ([MovementType]='ADJUSTMENT' OR [MovementType]='OUT' OR [MovementType]='IN');
GO

ALTER TABLE [reporting].[DimDate] WITH CHECK ADD CONSTRAINT [CK_DimDate_DateKey] CHECK ([DateKey]>=(19000101) AND [DateKey]<=(99991231));
GO

ALTER TABLE [reporting].[FactSales] WITH CHECK ADD CONSTRAINT [CK_FactSales_Amounts] CHECK ([GrossAmount]>=(0) AND [DiscountAmount]>=(0) AND [DiscountAmount]<=[GrossAmount] AND [NetAmount]=([GrossAmount]-[DiscountAmount]));
GO

ALTER TABLE [reporting].[FactSales] WITH CHECK ADD CONSTRAINT [CK_FactSales_Quantity] CHECK ([Quantity]>(0));
GO

ALTER TABLE [sales].[OrderItems] WITH CHECK ADD CONSTRAINT [CK_OrderItems_Discount] CHECK ([DiscountAmount]>=(0) AND [DiscountAmount]<=[Quantity]*[UnitPrice]);
GO

ALTER TABLE [sales].[OrderItems] WITH CHECK ADD CONSTRAINT [CK_OrderItems_Quantity] CHECK ([Quantity]>(0));
GO

ALTER TABLE [sales].[OrderItems] WITH CHECK ADD CONSTRAINT [CK_OrderItems_UnitPrice] CHECK ([UnitPrice]>=(0));
GO

ALTER TABLE [sales].[Orders] WITH CHECK ADD CONSTRAINT [CK_Orders_Status] CHECK ([OrderStatus]='Cancelled' OR [OrderStatus]='Delivered' OR [OrderStatus]='Shipped' OR [OrderStatus]='Processing' OR [OrderStatus]='Confirmed' OR [OrderStatus]='Pending');
GO

ALTER TABLE [sales].[ReturnItems] WITH CHECK ADD CONSTRAINT [CK_ReturnItems_Quantity] CHECK ([Quantity]>(0));
GO

ALTER TABLE [sales].[Returns] WITH CHECK ADD CONSTRAINT [CK_Returns_Status] CHECK ([ReturnStatus]='Completed' OR [ReturnStatus]='Received' OR [ReturnStatus]='Rejected' OR [ReturnStatus]='Approved' OR [ReturnStatus]='Requested');
GO

ALTER TABLE [shipping].[DeliveryStatus] WITH CHECK ADD CONSTRAINT [CK_DeliveryStatus_Status] CHECK ([Status]='Returned' OR [Status]='Failed' OR [Status]='Delivered' OR [Status]='OutForDelivery' OR [Status]='InTransit' OR [Status]='Shipped' OR [Status]='Preparing');
GO

ALTER TABLE [shipping].[Shipments] WITH CHECK ADD CONSTRAINT [CK_Shipments_Cost] CHECK ([ShippingCost]>=(0));
GO

ALTER TABLE [shipping].[Shipments] WITH CHECK ADD CONSTRAINT [CK_Shipments_DeliveryDates] CHECK ([DeliveredAt] IS NULL OR [ShippedAt] IS NULL OR [DeliveredAt]>=[ShippedAt]);
GO

ALTER TABLE [shipping].[Shipments] WITH CHECK ADD CONSTRAINT [CK_Shipments_Status] CHECK ([ShipmentStatus]='Returned' OR [ShipmentStatus]='Failed' OR [ShipmentStatus]='Delivered' OR [ShipmentStatus]='OutForDelivery' OR [ShipmentStatus]='InTransit' OR [ShipmentStatus]='Shipped' OR [ShipmentStatus]='Preparing');
GO
