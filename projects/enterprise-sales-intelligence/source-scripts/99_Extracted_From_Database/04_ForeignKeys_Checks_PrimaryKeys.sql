ALTER TABLE [sales].[Returns] WITH CHECK ADD CONSTRAINT [FK_Returns_Orders] FOREIGN KEY ([OrderID]) REFERENCES [sales].[Orders] ([OrderID]);
GO

ALTER TABLE [sales].[ReturnItems] WITH CHECK ADD CONSTRAINT [FK_ReturnItems_Returns] FOREIGN KEY ([ReturnID]) REFERENCES [sales].[Returns] ([ReturnID]);
GO

ALTER TABLE [sales].[ReturnItems] WITH CHECK ADD CONSTRAINT [FK_ReturnItems_OrderItems] FOREIGN KEY ([OrderItemID]) REFERENCES [sales].[OrderItems] ([OrderItemID]);
GO

ALTER TABLE [inventory].[Stock] WITH CHECK ADD CONSTRAINT [FK_Stock_Warehouses] FOREIGN KEY ([WarehouseID]) REFERENCES [inventory].[Warehouses] ([WarehouseID]);
GO

ALTER TABLE [inventory].[Stock] WITH CHECK ADD CONSTRAINT [FK_Stock_Products] FOREIGN KEY ([ProductID]) REFERENCES [catalog].[Products] ([ProductID]);
GO

ALTER TABLE [inventory].[StockMovements] WITH CHECK ADD CONSTRAINT [FK_StockMovements_Stock] FOREIGN KEY ([StockID]) REFERENCES [inventory].[Stock] ([StockID]);
GO

ALTER TABLE [finance].[Payments] WITH CHECK ADD CONSTRAINT [FK_Payments_Orders] FOREIGN KEY ([OrderID]) REFERENCES [sales].[Orders] ([OrderID]);
GO

ALTER TABLE [finance].[Refunds] WITH CHECK ADD CONSTRAINT [FK_Refunds_Payments] FOREIGN KEY ([PaymentID]) REFERENCES [finance].[Payments] ([PaymentID]);
GO

ALTER TABLE [shipping].[Shipments] WITH CHECK ADD CONSTRAINT [FK_Shipments_Orders] FOREIGN KEY ([OrderID]) REFERENCES [sales].[Orders] ([OrderID]);
GO

ALTER TABLE [shipping].[DeliveryStatus] WITH CHECK ADD CONSTRAINT [FK_DeliveryStatus_Shipments] FOREIGN KEY ([ShipmentID]) REFERENCES [shipping].[Shipments] ([ShipmentID]);
GO

ALTER TABLE [reporting].[FactSales] WITH CHECK ADD CONSTRAINT [FK_FactSales_DimDate] FOREIGN KEY ([DateKey]) REFERENCES [reporting].[DimDate] ([DateKey]);
GO

ALTER TABLE [reporting].[FactSales] WITH CHECK ADD CONSTRAINT [FK_FactSales_DimCustomer] FOREIGN KEY ([CustomerKey]) REFERENCES [reporting].[DimCustomer] ([CustomerKey]);
GO

ALTER TABLE [reporting].[FactSales] WITH CHECK ADD CONSTRAINT [FK_FactSales_DimProduct] FOREIGN KEY ([ProductKey]) REFERENCES [reporting].[DimProduct] ([ProductKey]);
GO

ALTER TABLE [customers].[Addresses] WITH CHECK ADD CONSTRAINT [FK_Addresses_Customers] FOREIGN KEY ([CustomerID]) REFERENCES [customers].[Customers] ([CustomerID]);
GO

ALTER TABLE [catalog].[Products] WITH CHECK ADD CONSTRAINT [FK_Products_Categories] FOREIGN KEY ([CategoryID]) REFERENCES [catalog].[Categories] ([CategoryID]);
GO

ALTER TABLE [catalog].[Products] WITH CHECK ADD CONSTRAINT [FK_Products_Suppliers] FOREIGN KEY ([SupplierID]) REFERENCES [catalog].[Suppliers] ([SupplierID]);
GO

ALTER TABLE [sales].[Orders] WITH CHECK ADD CONSTRAINT [FK_Orders_Customers] FOREIGN KEY ([CustomerID]) REFERENCES [customers].[Customers] ([CustomerID]);
GO

ALTER TABLE [sales].[Orders] WITH CHECK ADD CONSTRAINT [FK_Orders_ShippingAddress] FOREIGN KEY ([CustomerID],[ShippingAddressID]) REFERENCES [customers].[Addresses] ([CustomerID],[AddressID]);
GO

ALTER TABLE [sales].[OrderItems] WITH CHECK ADD CONSTRAINT [FK_OrderItems_Products] FOREIGN KEY ([ProductID]) REFERENCES [catalog].[Products] ([ProductID]);
GO

ALTER TABLE [sales].[OrderItems] WITH CHECK ADD CONSTRAINT [FK_OrderItems_Orders] FOREIGN KEY ([OrderID]) REFERENCES [sales].[Orders] ([OrderID]);
GO

ALTER TABLE [finance].[JournalEntryLines] WITH CHECK ADD CONSTRAINT [FK_JournalEntryLines_ChartOfAccounts] FOREIGN KEY ([AccountID]) REFERENCES [finance].[ChartOfAccounts] ([AccountID]);
GO

ALTER TABLE [finance].[JournalEntryLines] WITH CHECK ADD CONSTRAINT [FK_JournalEntryLines_JournalEntries] FOREIGN KEY ([JournalEntryID]) REFERENCES [finance].[JournalEntries] ([JournalEntryID]);
GO

ALTER TABLE [sales].[Returns] ADD CONSTRAINT [CK_Returns_Status] CHECK ([ReturnStatus]='Completed' OR [ReturnStatus]='Received' OR [ReturnStatus]='Rejected' OR [ReturnStatus]='Approved' OR [ReturnStatus]='Requested');
GO

ALTER TABLE [sales].[ReturnItems] ADD CONSTRAINT [CK_ReturnItems_Quantity] CHECK ([Quantity]>(0));
GO

ALTER TABLE [inventory].[Stock] ADD CONSTRAINT [CK_Stock_Quantity] CHECK ([QuantityOnHand]>=(0));
GO

ALTER TABLE [inventory].[Stock] ADD CONSTRAINT [CK_Stock_ReorderLevel] CHECK ([ReorderLevel]>=(0));
GO

ALTER TABLE [inventory].[StockMovements] ADD CONSTRAINT [CK_StockMovements_Type] CHECK ([MovementType]='ADJUSTMENT' OR [MovementType]='OUT' OR [MovementType]='IN');
GO

ALTER TABLE [inventory].[StockMovements] ADD CONSTRAINT [CK_StockMovements_Quantity] CHECK ([Quantity]>(0));
GO

ALTER TABLE [finance].[Payments] ADD CONSTRAINT [CK_Payments_Method] CHECK ([PaymentMethod]='BankTransfer' OR [PaymentMethod]='Wallet' OR [PaymentMethod]='Cash' OR [PaymentMethod]='DebitCard' OR [PaymentMethod]='CreditCard');
GO

ALTER TABLE [finance].[Payments] ADD CONSTRAINT [CK_Payments_Status] CHECK ([PaymentStatus]='Cancelled' OR [PaymentStatus]='Failed' OR [PaymentStatus]='Successful' OR [PaymentStatus]='Pending');
GO

ALTER TABLE [finance].[Payments] ADD CONSTRAINT [CK_Payments_Amount] CHECK ([Amount]>(0));
GO

ALTER TABLE [finance].[Refunds] ADD CONSTRAINT [CK_Refunds_Amount] CHECK ([RefundAmount]>(0));
GO

ALTER TABLE [finance].[Refunds] ADD CONSTRAINT [CK_Refunds_Status] CHECK ([RefundStatus]='Completed' OR [RefundStatus]='Rejected' OR [RefundStatus]='Approved' OR [RefundStatus]='Pending');
GO

ALTER TABLE [shipping].[Shipments] ADD CONSTRAINT [CK_Shipments_Status] CHECK ([ShipmentStatus]='Returned' OR [ShipmentStatus]='Failed' OR [ShipmentStatus]='Delivered' OR [ShipmentStatus]='OutForDelivery' OR [ShipmentStatus]='InTransit' OR [ShipmentStatus]='Shipped' OR [ShipmentStatus]='Preparing');
GO

ALTER TABLE [shipping].[Shipments] ADD CONSTRAINT [CK_Shipments_Cost] CHECK ([ShippingCost]>=(0));
GO

ALTER TABLE [shipping].[Shipments] ADD CONSTRAINT [CK_Shipments_DeliveryDates] CHECK ([DeliveredAt] IS NULL OR [ShippedAt] IS NULL OR [DeliveredAt]>=[ShippedAt]);
GO

ALTER TABLE [shipping].[DeliveryStatus] ADD CONSTRAINT [CK_DeliveryStatus_Status] CHECK ([Status]='Returned' OR [Status]='Failed' OR [Status]='Delivered' OR [Status]='OutForDelivery' OR [Status]='InTransit' OR [Status]='Shipped' OR [Status]='Preparing');
GO

ALTER TABLE [reporting].[DimDate] ADD CONSTRAINT [CK_DimDate_DateKey] CHECK ([DateKey]>=(19000101) AND [DateKey]<=(99991231));
GO

ALTER TABLE [customers].[Customers] ADD CONSTRAINT [CK_Customers_Email_NotEmpty] CHECK (len(ltrim(rtrim([Email])))>(0));
GO

ALTER TABLE [reporting].[FactSales] ADD CONSTRAINT [CK_FactSales_Quantity] CHECK ([Quantity]>(0));
GO

ALTER TABLE [reporting].[FactSales] ADD CONSTRAINT [CK_FactSales_Amounts] CHECK ([GrossAmount]>=(0) AND [DiscountAmount]>=(0) AND [DiscountAmount]<=[GrossAmount] AND [NetAmount]=([GrossAmount]-[DiscountAmount]));
GO

ALTER TABLE [customers].[Addresses] ADD CONSTRAINT [CK_Addresses_AddressLine] CHECK (len(ltrim(rtrim([AddressLine])))>(0));
GO

ALTER TABLE [catalog].[Suppliers] ADD CONSTRAINT [CK_Suppliers_Name] CHECK (len(ltrim(rtrim([SupplierName])))>(0));
GO

ALTER TABLE [catalog].[Products] ADD CONSTRAINT [CK_Products_UnitPrice] CHECK ([UnitPrice]>=(0));
GO

ALTER TABLE [catalog].[Products] ADD CONSTRAINT [CK_Products_Name] CHECK (len(ltrim(rtrim([ProductName])))>(0));
GO

ALTER TABLE [finance].[ChartOfAccounts] ADD CONSTRAINT [CK_ChartOfAccounts_AccountType] CHECK ([AccountType]='EXPENSE' OR [AccountType]='REVENUE' OR [AccountType]='EQUITY' OR [AccountType]='LIABILITY' OR [AccountType]='ASSET');
GO

ALTER TABLE [finance].[ChartOfAccounts] ADD CONSTRAINT [CK_ChartOfAccounts_NormalBalance] CHECK (([AccountType]='EXPENSE' OR [AccountType]='ASSET') AND [NormalBalance]='DEBIT' OR ([AccountType]='REVENUE' OR [AccountType]='EQUITY' OR [AccountType]='LIABILITY') AND [NormalBalance]='CREDIT');
GO

ALTER TABLE [finance].[ChartOfAccounts] ADD CONSTRAINT [CK_ChartOfAccounts_AccountName] CHECK (len(ltrim(rtrim([AccountName])))>(0));
GO

ALTER TABLE [finance].[ChartOfAccounts] ADD CONSTRAINT [CK_ChartOfAccounts_AccountCode] CHECK (len(ltrim(rtrim([AccountCode])))>(0));
GO

ALTER TABLE [finance].[ChartOfAccounts] ADD CONSTRAINT [CK_ChartOfAccounts_NoSelfParent] CHECK ([ParentAccountID] IS NULL OR [ParentAccountID]<>[AccountID]);
GO

ALTER TABLE [sales].[Orders] ADD CONSTRAINT [CK_Orders_Status] CHECK ([OrderStatus]='Cancelled' OR [OrderStatus]='Delivered' OR [OrderStatus]='Shipped' OR [OrderStatus]='Processing' OR [OrderStatus]='Confirmed' OR [OrderStatus]='Pending');
GO

ALTER TABLE [finance].[JournalEntries] ADD CONSTRAINT [CK_JournalEntries_EntryStatus] CHECK ([EntryStatus]='REVERSED' OR [EntryStatus]='POSTED' OR [EntryStatus]='DRAFT');
GO

ALTER TABLE [finance].[JournalEntries] ADD CONSTRAINT [CK_JournalEntries_StatusDates] CHECK ([EntryStatus]='DRAFT' AND [PostedAt] IS NULL AND [ReversedAt] IS NULL OR [EntryStatus]='POSTED' AND [PostedAt] IS NOT NULL AND [ReversedAt] IS NULL OR [EntryStatus]='REVERSED' AND [PostedAt] IS NOT NULL AND [ReversedAt] IS NOT NULL);
GO

ALTER TABLE [finance].[JournalEntries] ADD CONSTRAINT [CK_JournalEntries_ReferencePair] CHECK ([ReferenceType] IS NULL AND [ReferenceID] IS NULL OR [ReferenceType] IS NOT NULL AND [ReferenceID] IS NOT NULL);
GO

ALTER TABLE [finance].[JournalEntries] ADD CONSTRAINT [CK_JournalEntries_Description] CHECK (len(ltrim(rtrim([Description])))>(0));
GO

ALTER TABLE [sales].[OrderItems] ADD CONSTRAINT [CK_OrderItems_Quantity] CHECK ([Quantity]>(0));
GO

ALTER TABLE [sales].[OrderItems] ADD CONSTRAINT [CK_OrderItems_UnitPrice] CHECK ([UnitPrice]>=(0));
GO

ALTER TABLE [sales].[OrderItems] ADD CONSTRAINT [CK_OrderItems_Discount] CHECK ([DiscountAmount]>=(0) AND [DiscountAmount]<=[Quantity]*[UnitPrice]);
GO

ALTER TABLE [finance].[JournalEntryLines] ADD CONSTRAINT [CK_JournalEntryLines_LineNumber] CHECK ([LineNumber]>(0));
GO

ALTER TABLE [finance].[JournalEntryLines] ADD CONSTRAINT [CK_JournalEntryLines_Amounts] CHECK ([DebitAmount]>=(0) AND [CreditAmount]>=(0) AND ([DebitAmount]>(0) AND [CreditAmount]=(0) OR [CreditAmount]>(0) AND [DebitAmount]=(0)));
GO

ALTER TABLE [sales].[Returns] ADD CONSTRAINT [PK_Returns] PRIMARY KEY CLUSTERED ([ReturnID]);
GO

ALTER TABLE [sales].[ReturnItems] ADD CONSTRAINT [PK_ReturnItems] PRIMARY KEY CLUSTERED ([ReturnItemID]);
GO

ALTER TABLE [inventory].[Warehouses] ADD CONSTRAINT [PK_Warehouses] PRIMARY KEY CLUSTERED ([WarehouseID]);
GO

ALTER TABLE [inventory].[Warehouses] ADD CONSTRAINT [UQ_Warehouses_Name] UNIQUE NONCLUSTERED ([WarehouseName]);
GO

ALTER TABLE [inventory].[Stock] ADD CONSTRAINT [PK_Stock] PRIMARY KEY CLUSTERED ([StockID]);
GO

ALTER TABLE [inventory].[Stock] ADD CONSTRAINT [UQ_Stock_Warehouse_Product] UNIQUE NONCLUSTERED ([WarehouseID],[ProductID]);
GO

ALTER TABLE [inventory].[StockMovements] ADD CONSTRAINT [PK_StockMovements] PRIMARY KEY CLUSTERED ([MovementID]);
GO

ALTER TABLE [finance].[Payments] ADD CONSTRAINT [PK_Payments] PRIMARY KEY CLUSTERED ([PaymentID]);
GO

ALTER TABLE [finance].[Refunds] ADD CONSTRAINT [PK_Refunds] PRIMARY KEY CLUSTERED ([RefundID]);
GO

ALTER TABLE [shipping].[Shipments] ADD CONSTRAINT [PK_Shipments] PRIMARY KEY CLUSTERED ([ShipmentID]);
GO

ALTER TABLE [shipping].[DeliveryStatus] ADD CONSTRAINT [PK_DeliveryStatus] PRIMARY KEY CLUSTERED ([DeliveryStatusID]);
GO

ALTER TABLE [reporting].[DimDate] ADD CONSTRAINT [PK_DimDate] PRIMARY KEY CLUSTERED ([DateKey]);
GO

ALTER TABLE [reporting].[DimDate] ADD CONSTRAINT [UQ_DimDate_FullDate] UNIQUE NONCLUSTERED ([FullDate]);
GO

ALTER TABLE [reporting].[DimCustomer] ADD CONSTRAINT [PK_DimCustomer] PRIMARY KEY CLUSTERED ([CustomerKey]);
GO

ALTER TABLE [reporting].[DimCustomer] ADD CONSTRAINT [UQ_DimCustomer_SourceID] UNIQUE NONCLUSTERED ([CustomerID]);
GO

ALTER TABLE [reporting].[DimProduct] ADD CONSTRAINT [PK_DimProduct] PRIMARY KEY CLUSTERED ([ProductKey]);
GO

ALTER TABLE [reporting].[DimProduct] ADD CONSTRAINT [UQ_DimProduct_SourceID] UNIQUE NONCLUSTERED ([ProductID]);
GO

ALTER TABLE [reporting].[FactSales] ADD CONSTRAINT [PK_FactSales] PRIMARY KEY CLUSTERED ([SalesKey]);
GO

ALTER TABLE [reporting].[FactSales] ADD CONSTRAINT [UQ_FactSales_OrderItem] UNIQUE NONCLUSTERED ([OrderItemID]);
GO

ALTER TABLE [customers].[Customers] ADD CONSTRAINT [PK_Customers] PRIMARY KEY CLUSTERED ([CustomerID]);
GO

ALTER TABLE [customers].[Customers] ADD CONSTRAINT [UQ_Customers_Email] UNIQUE NONCLUSTERED ([Email]);
GO

ALTER TABLE [customers].[Addresses] ADD CONSTRAINT [PK_Addresses] PRIMARY KEY CLUSTERED ([AddressID]);
GO

ALTER TABLE [customers].[Addresses] ADD CONSTRAINT [UQ_Addresses_Customer_Address] UNIQUE NONCLUSTERED ([CustomerID],[AddressID]);
GO

ALTER TABLE [catalog].[Categories] ADD CONSTRAINT [PK_Categories] PRIMARY KEY CLUSTERED ([CategoryID]);
GO

ALTER TABLE [catalog].[Categories] ADD CONSTRAINT [UQ_Categories_CategoryName] UNIQUE NONCLUSTERED ([CategoryName]);
GO

ALTER TABLE [catalog].[Suppliers] ADD CONSTRAINT [PK_Suppliers] PRIMARY KEY CLUSTERED ([SupplierID]);
GO

ALTER TABLE [catalog].[Products] ADD CONSTRAINT [PK_Products] PRIMARY KEY CLUSTERED ([ProductID]);
GO

ALTER TABLE [catalog].[Products] ADD CONSTRAINT [UQ_Products_SKU] UNIQUE NONCLUSTERED ([SKU]);
GO

ALTER TABLE [finance].[ChartOfAccounts] ADD CONSTRAINT [PK_ChartOfAccounts] PRIMARY KEY CLUSTERED ([AccountID]);
GO

ALTER TABLE [finance].[ChartOfAccounts] ADD CONSTRAINT [UQ_ChartOfAccounts_AccountCode] UNIQUE NONCLUSTERED ([AccountCode]);
GO

ALTER TABLE [sales].[Orders] ADD CONSTRAINT [PK_Orders] PRIMARY KEY CLUSTERED ([OrderID]);
GO

ALTER TABLE [sales].[Orders] ADD CONSTRAINT [UQ_Orders_OrderNumber] UNIQUE NONCLUSTERED ([OrderNumber]);
GO

ALTER TABLE [finance].[JournalEntries] ADD CONSTRAINT [PK_JournalEntries] PRIMARY KEY CLUSTERED ([JournalEntryID]);
GO

ALTER TABLE [finance].[JournalEntries] ADD CONSTRAINT [UQ_JournalEntries_EntryNumber] UNIQUE NONCLUSTERED ([EntryNumber]);
GO

ALTER TABLE [sales].[OrderItems] ADD CONSTRAINT [PK_OrderItems] PRIMARY KEY CLUSTERED ([OrderItemID]);
GO

ALTER TABLE [finance].[JournalEntryLines] ADD CONSTRAINT [PK_JournalEntryLines] PRIMARY KEY CLUSTERED ([JournalEntryLineID]);
GO

ALTER TABLE [finance].[JournalEntryLines] ADD CONSTRAINT [UQ_JournalEntryLines_Entry_LineNumber] UNIQUE NONCLUSTERED ([JournalEntryID],[LineNumber]);
GO

ALTER TABLE [dbo].[sysdiagrams] ADD CONSTRAINT [PK__sysdiagr__C2B05B61C906E7AD] PRIMARY KEY CLUSTERED ([diagram_id]);
GO

ALTER TABLE [dbo].[sysdiagrams] ADD CONSTRAINT [UK_principal_name] UNIQUE NONCLUSTERED ([principal_id],[name]);
GO
