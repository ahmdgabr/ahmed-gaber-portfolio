/* ===== SOURCE: 01_Create_Project_Tables_Ordered.sql ===== */
CREATE TABLE [catalog].[Categories] (
    [CategoryID] int IDENTITY(1,1) NOT NULL,
    [CategoryName] nvarchar(100) NOT NULL,
    [Description] nvarchar(500) NULL,
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

CREATE TABLE [catalog].[Products] (
    [ProductID] int IDENTITY(1,1) NOT NULL,
    [CategoryID] int NOT NULL,
    [SupplierID] int NOT NULL,
    [SKU] varchar(50) NOT NULL,
    [ProductName] nvarchar(150) NOT NULL,
    [UnitPrice] decimal(12,2) NOT NULL,
    [IsActive] bit NOT NULL DEFAULT ((1)),
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

CREATE TABLE [catalog].[Suppliers] (
    [SupplierID] int IDENTITY(1,1) NOT NULL,
    [SupplierName] nvarchar(150) NOT NULL,
    [ContactEmail] nvarchar(255) NULL,
    [Phone] varchar(20) NULL,
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

CREATE TABLE [customers].[Addresses] (
    [AddressID] int IDENTITY(1,1) NOT NULL,
    [CustomerID] int NOT NULL,
    [AddressLine] nvarchar(200) NOT NULL,
    [City] nvarchar(100) NOT NULL,
    [StateProvince] nvarchar(100) NULL,
    [PostalCode] nvarchar(20) NULL,
    [Country] nvarchar(100) NOT NULL,
    [IsDefault] bit NOT NULL DEFAULT ((0)),
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

CREATE TABLE [customers].[Customers] (
    [CustomerID] int IDENTITY(1,1) NOT NULL,
    [FirstName] nvarchar(50) NOT NULL,
    [LastName] nvarchar(50) NOT NULL,
    [Email] nvarchar(255) NOT NULL,
    [Phone] varchar(20) NULL,
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime()),
    [IsActive] bit NOT NULL DEFAULT ((1))
);
GO

CREATE TABLE [finance].[ChartOfAccounts] (
    [AccountID] int IDENTITY(1,1) NOT NULL,
    [AccountCode] varchar(20) NOT NULL,
    [AccountName] nvarchar(100) NOT NULL,
    [AccountType] varchar(20) NOT NULL,
    [ParentAccountID] int NULL,
    [NormalBalance] varchar(6) NOT NULL,
    [IsActive] bit NOT NULL DEFAULT ((1)),
    [IsPostable] bit NOT NULL DEFAULT ((1)),
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime()),
    [Description] nvarchar(250) NULL
);
GO

CREATE TABLE [finance].[JournalEntries] (
    [JournalEntryID] bigint IDENTITY(1,1) NOT NULL,
    [EntryNumber] varchar(30) NOT NULL,
    [EntryDate] date NOT NULL,
    [Description] nvarchar(250) NOT NULL,
    [ReferenceType] varchar(30) NULL,
    [ReferenceID] bigint NULL,
    [EntryStatus] varchar(15) NOT NULL DEFAULT ('DRAFT'),
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime()),
    [PostedAt] datetime2(0) NULL,
    [ReversedAt] datetime2(0) NULL
);
GO

CREATE TABLE [finance].[JournalEntryLines] (
    [JournalEntryLineID] bigint IDENTITY(1,1) NOT NULL,
    [JournalEntryID] bigint NOT NULL,
    [LineNumber] smallint NOT NULL,
    [AccountID] int NOT NULL,
    [LineDescription] nvarchar(250) NULL,
    [DebitAmount] decimal(19,4) NOT NULL DEFAULT ((0)),
    [CreditAmount] decimal(19,4) NOT NULL DEFAULT ((0)),
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

CREATE TABLE [finance].[Payments] (
    [PaymentID] bigint IDENTITY(1,1) NOT NULL,
    [OrderID] int NOT NULL,
    [PaymentMethod] varchar(30) NOT NULL,
    [PaymentStatus] varchar(20) NOT NULL DEFAULT ('Pending'),
    [Amount] decimal(12,2) NOT NULL,
    [TransactionReference] varchar(100) NULL,
    [PaymentDate] datetime2(0) NOT NULL DEFAULT (sysdatetime()),
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

CREATE TABLE [finance].[Refunds] (
    [RefundID] bigint IDENTITY(1,1) NOT NULL,
    [PaymentID] bigint NOT NULL,
    [RefundAmount] decimal(12,2) NOT NULL,
    [RefundStatus] varchar(20) NOT NULL DEFAULT ('Pending'),
    [RefundDate] datetime2(0) NOT NULL DEFAULT (sysdatetime()),
    [RefundReason] nvarchar(300) NULL,
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

CREATE TABLE [inventory].[Stock] (
    [StockID] int IDENTITY(1,1) NOT NULL,
    [WarehouseID] int NOT NULL,
    [ProductID] int NOT NULL,
    [QuantityOnHand] int NOT NULL DEFAULT ((0)),
    [ReorderLevel] int NOT NULL DEFAULT ((10)),
    [LastUpdated] datetime2(0) NOT NULL DEFAULT (sysdatetime()),
    [UnitCost] decimal(19,4) NOT NULL DEFAULT ((0))
);
GO

CREATE TABLE [inventory].[StockMovements] (
    [MovementID] bigint IDENTITY(1,1) NOT NULL,
    [StockID] int NOT NULL,
    [MovementType] varchar(20) NOT NULL,
    [Quantity] int NOT NULL,
    [ReferenceType] varchar(30) NULL,
    [ReferenceID] int NULL,
    [MovementDate] datetime2(0) NOT NULL DEFAULT (sysdatetime()),
    [Notes] nvarchar(300) NULL
);
GO

CREATE TABLE [inventory].[Warehouses] (
    [WarehouseID] int IDENTITY(1,1) NOT NULL,
    [WarehouseName] nvarchar(150) NOT NULL,
    [City] nvarchar(100) NOT NULL,
    [Country] nvarchar(100) NOT NULL,
    [IsActive] bit NOT NULL DEFAULT ((1)),
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

CREATE TABLE [reporting].[DimCustomer] (
    [CustomerKey] int IDENTITY(1,1) NOT NULL,
    [CustomerID] int NOT NULL,
    [CustomerName] nvarchar(120) NOT NULL,
    [Email] nvarchar(255) NULL,
    [City] nvarchar(100) NULL,
    [Country] nvarchar(100) NULL
);
GO

CREATE TABLE [reporting].[DimDate] (
    [DateKey] int NOT NULL,
    [FullDate] date NOT NULL,
    [DayNumber] tinyint NOT NULL,
    [DayName] nvarchar(15) NOT NULL,
    [MonthNumber] tinyint NOT NULL,
    [MonthName] nvarchar(15) NOT NULL,
    [QuarterNumber] tinyint NOT NULL,
    [YearNumber] smallint NOT NULL,
    [IsWeekend] bit NOT NULL
);
GO

CREATE TABLE [reporting].[DimProduct] (
    [ProductKey] int IDENTITY(1,1) NOT NULL,
    [ProductID] int NOT NULL,
    [SKU] varchar(50) NOT NULL,
    [ProductName] nvarchar(150) NOT NULL,
    [CategoryName] nvarchar(100) NOT NULL,
    [SupplierName] nvarchar(150) NOT NULL
);
GO

CREATE TABLE [reporting].[FactSales] (
    [SalesKey] bigint IDENTITY(1,1) NOT NULL,
    [DateKey] int NOT NULL,
    [CustomerKey] int NOT NULL,
    [ProductKey] int NOT NULL,
    [OrderID] int NOT NULL,
    [OrderItemID] int NOT NULL,
    [Quantity] int NOT NULL,
    [GrossAmount] decimal(14,2) NOT NULL,
    [DiscountAmount] decimal(14,2) NOT NULL,
    [NetAmount] decimal(14,2) NOT NULL
);
GO

CREATE TABLE [sales].[OrderItems] (
    [OrderItemID] int IDENTITY(1,1) NOT NULL,
    [OrderID] int NOT NULL,
    [ProductID] int NOT NULL,
    [Quantity] int NOT NULL,
    [UnitPrice] decimal(12,2) NOT NULL,
    [DiscountAmount] decimal(12,2) NOT NULL DEFAULT ((0)),
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

CREATE TABLE [sales].[Orders] (
    [OrderID] int IDENTITY(1,1) NOT NULL,
    [OrderNumber] varchar(30) NOT NULL,
    [CustomerID] int NOT NULL,
    [ShippingAddressID] int NOT NULL,
    [OrderDate] datetime2(0) NOT NULL DEFAULT (sysdatetime()),
    [OrderStatus] varchar(20) NOT NULL DEFAULT ('Pending'),
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

CREATE TABLE [sales].[ReturnItems] (
    [ReturnItemID] int IDENTITY(1,1) NOT NULL,
    [ReturnID] int NOT NULL,
    [OrderItemID] int NOT NULL,
    [Quantity] int NOT NULL,
    [ReturnReason] nvarchar(200) NOT NULL,
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

CREATE TABLE [sales].[Returns] (
    [ReturnID] int IDENTITY(1,1) NOT NULL,
    [OrderID] int NOT NULL,
    [ReturnDate] datetime2(0) NOT NULL DEFAULT (sysdatetime()),
    [ReturnStatus] varchar(20) NOT NULL DEFAULT ('Requested'),
    [ReturnNotes] nvarchar(500) NULL,
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

CREATE TABLE [shipping].[DeliveryStatus] (
    [DeliveryStatusID] bigint IDENTITY(1,1) NOT NULL,
    [ShipmentID] bigint NOT NULL,
    [Status] varchar(30) NOT NULL,
    [StatusDate] datetime2(0) NOT NULL DEFAULT (sysdatetime()),
    [Location] nvarchar(200) NULL,
    [Notes] nvarchar(500) NULL
);
GO

CREATE TABLE [shipping].[Shipments] (
    [ShipmentID] bigint IDENTITY(1,1) NOT NULL,
    [OrderID] int NOT NULL,
    [TrackingNumber] varchar(100) NULL,
    [CarrierName] nvarchar(100) NULL,
    [ShipmentStatus] varchar(20) NOT NULL DEFAULT ('Preparing'),
    [ShippingCost] decimal(12,2) NOT NULL DEFAULT ((0)),
    [ShippedAt] datetime2(0) NULL,
    [EstimatedDeliveryDate] date NULL,
    [DeliveredAt] datetime2(0) NULL,
    [CreatedAt] datetime2(0) NOT NULL DEFAULT (sysdatetime())
);
GO

/* ===== SOURCE: 02_PrimaryKeys_UniqueConstraints.sql ===== */
ALTER TABLE [catalog].[Categories] ADD CONSTRAINT [PK_Categories] PRIMARY KEY CLUSTERED ([CategoryID] ASC);
GO

ALTER TABLE [catalog].[Categories] ADD CONSTRAINT [UQ_Categories_CategoryName] UNIQUE NONCLUSTERED ([CategoryName] ASC);
GO

ALTER TABLE [catalog].[Products] ADD CONSTRAINT [PK_Products] PRIMARY KEY CLUSTERED ([ProductID] ASC);
GO

ALTER TABLE [catalog].[Products] ADD CONSTRAINT [UQ_Products_SKU] UNIQUE NONCLUSTERED ([SKU] ASC);
GO

ALTER TABLE [catalog].[Suppliers] ADD CONSTRAINT [PK_Suppliers] PRIMARY KEY CLUSTERED ([SupplierID] ASC);
GO

ALTER TABLE [customers].[Addresses] ADD CONSTRAINT [PK_Addresses] PRIMARY KEY CLUSTERED ([AddressID] ASC);
GO

ALTER TABLE [customers].[Addresses] ADD CONSTRAINT [UQ_Addresses_Customer_Address] UNIQUE NONCLUSTERED ([CustomerID] ASC,[AddressID] ASC);
GO

ALTER TABLE [customers].[Customers] ADD CONSTRAINT [PK_Customers] PRIMARY KEY CLUSTERED ([CustomerID] ASC);
GO

ALTER TABLE [customers].[Customers] ADD CONSTRAINT [UQ_Customers_Email] UNIQUE NONCLUSTERED ([Email] ASC);
GO

ALTER TABLE [finance].[ChartOfAccounts] ADD CONSTRAINT [PK_ChartOfAccounts] PRIMARY KEY CLUSTERED ([AccountID] ASC);
GO

ALTER TABLE [finance].[ChartOfAccounts] ADD CONSTRAINT [UQ_ChartOfAccounts_AccountCode] UNIQUE NONCLUSTERED ([AccountCode] ASC);
GO

ALTER TABLE [finance].[JournalEntries] ADD CONSTRAINT [PK_JournalEntries] PRIMARY KEY CLUSTERED ([JournalEntryID] ASC);
GO

ALTER TABLE [finance].[JournalEntries] ADD CONSTRAINT [UQ_JournalEntries_EntryNumber] UNIQUE NONCLUSTERED ([EntryNumber] ASC);
GO

ALTER TABLE [finance].[JournalEntryLines] ADD CONSTRAINT [PK_JournalEntryLines] PRIMARY KEY CLUSTERED ([JournalEntryLineID] ASC);
GO

ALTER TABLE [finance].[JournalEntryLines] ADD CONSTRAINT [UQ_JournalEntryLines_Entry_LineNumber] UNIQUE NONCLUSTERED ([JournalEntryID] ASC,[LineNumber] ASC);
GO

ALTER TABLE [finance].[Payments] ADD CONSTRAINT [PK_Payments] PRIMARY KEY CLUSTERED ([PaymentID] ASC);
GO

ALTER TABLE [finance].[Refunds] ADD CONSTRAINT [PK_Refunds] PRIMARY KEY CLUSTERED ([RefundID] ASC);
GO

ALTER TABLE [inventory].[Stock] ADD CONSTRAINT [PK_Stock] PRIMARY KEY CLUSTERED ([StockID] ASC);
GO

ALTER TABLE [inventory].[Stock] ADD CONSTRAINT [UQ_Stock_Warehouse_Product] UNIQUE NONCLUSTERED ([WarehouseID] ASC,[ProductID] ASC);
GO

ALTER TABLE [inventory].[StockMovements] ADD CONSTRAINT [PK_StockMovements] PRIMARY KEY CLUSTERED ([MovementID] ASC);
GO

ALTER TABLE [inventory].[Warehouses] ADD CONSTRAINT [PK_Warehouses] PRIMARY KEY CLUSTERED ([WarehouseID] ASC);
GO

ALTER TABLE [inventory].[Warehouses] ADD CONSTRAINT [UQ_Warehouses_Name] UNIQUE NONCLUSTERED ([WarehouseName] ASC);
GO

ALTER TABLE [reporting].[DimCustomer] ADD CONSTRAINT [PK_DimCustomer] PRIMARY KEY CLUSTERED ([CustomerKey] ASC);
GO

ALTER TABLE [reporting].[DimCustomer] ADD CONSTRAINT [UQ_DimCustomer_SourceID] UNIQUE NONCLUSTERED ([CustomerID] ASC);
GO

ALTER TABLE [reporting].[DimDate] ADD CONSTRAINT [PK_DimDate] PRIMARY KEY CLUSTERED ([DateKey] ASC);
GO

ALTER TABLE [reporting].[DimDate] ADD CONSTRAINT [UQ_DimDate_FullDate] UNIQUE NONCLUSTERED ([FullDate] ASC);
GO

ALTER TABLE [reporting].[DimProduct] ADD CONSTRAINT [PK_DimProduct] PRIMARY KEY CLUSTERED ([ProductKey] ASC);
GO

ALTER TABLE [reporting].[DimProduct] ADD CONSTRAINT [UQ_DimProduct_SourceID] UNIQUE NONCLUSTERED ([ProductID] ASC);
GO

ALTER TABLE [reporting].[FactSales] ADD CONSTRAINT [PK_FactSales] PRIMARY KEY CLUSTERED ([SalesKey] ASC);
GO

ALTER TABLE [reporting].[FactSales] ADD CONSTRAINT [UQ_FactSales_OrderItem] UNIQUE NONCLUSTERED ([OrderItemID] ASC);
GO

ALTER TABLE [sales].[OrderItems] ADD CONSTRAINT [PK_OrderItems] PRIMARY KEY CLUSTERED ([OrderItemID] ASC);
GO

ALTER TABLE [sales].[Orders] ADD CONSTRAINT [PK_Orders] PRIMARY KEY CLUSTERED ([OrderID] ASC);
GO

ALTER TABLE [sales].[Orders] ADD CONSTRAINT [UQ_Orders_OrderNumber] UNIQUE NONCLUSTERED ([OrderNumber] ASC);
GO

ALTER TABLE [sales].[ReturnItems] ADD CONSTRAINT [PK_ReturnItems] PRIMARY KEY CLUSTERED ([ReturnItemID] ASC);
GO

ALTER TABLE [sales].[Returns] ADD CONSTRAINT [PK_Returns] PRIMARY KEY CLUSTERED ([ReturnID] ASC);
GO

ALTER TABLE [shipping].[DeliveryStatus] ADD CONSTRAINT [PK_DeliveryStatus] PRIMARY KEY CLUSTERED ([DeliveryStatusID] ASC);
GO

ALTER TABLE [shipping].[Shipments] ADD CONSTRAINT [PK_Shipments] PRIMARY KEY CLUSTERED ([ShipmentID] ASC);
GO

/* ===== SOURCE: 03_ForeignKeys.sql ===== */
ALTER TABLE [catalog].[Products] WITH CHECK ADD CONSTRAINT [FK_Products_Categories] FOREIGN KEY ([CategoryID]) REFERENCES [catalog].[Categories] ([CategoryID]);
GO

ALTER TABLE [catalog].[Products] WITH CHECK ADD CONSTRAINT [FK_Products_Suppliers] FOREIGN KEY ([SupplierID]) REFERENCES [catalog].[Suppliers] ([SupplierID]);
GO

ALTER TABLE [customers].[Addresses] WITH CHECK ADD CONSTRAINT [FK_Addresses_Customers] FOREIGN KEY ([CustomerID]) REFERENCES [customers].[Customers] ([CustomerID]);
GO

ALTER TABLE [finance].[JournalEntryLines] WITH CHECK ADD CONSTRAINT [FK_JournalEntryLines_ChartOfAccounts] FOREIGN KEY ([AccountID]) REFERENCES [finance].[ChartOfAccounts] ([AccountID]);
GO

ALTER TABLE [finance].[JournalEntryLines] WITH CHECK ADD CONSTRAINT [FK_JournalEntryLines_JournalEntries] FOREIGN KEY ([JournalEntryID]) REFERENCES [finance].[JournalEntries] ([JournalEntryID]);
GO

ALTER TABLE [finance].[Payments] WITH CHECK ADD CONSTRAINT [FK_Payments_Orders] FOREIGN KEY ([OrderID]) REFERENCES [sales].[Orders] ([OrderID]);
GO

ALTER TABLE [finance].[Refunds] WITH CHECK ADD CONSTRAINT [FK_Refunds_Payments] FOREIGN KEY ([PaymentID]) REFERENCES [finance].[Payments] ([PaymentID]);
GO

ALTER TABLE [inventory].[Stock] WITH CHECK ADD CONSTRAINT [FK_Stock_Products] FOREIGN KEY ([ProductID]) REFERENCES [catalog].[Products] ([ProductID]);
GO

ALTER TABLE [inventory].[Stock] WITH CHECK ADD CONSTRAINT [FK_Stock_Warehouses] FOREIGN KEY ([WarehouseID]) REFERENCES [inventory].[Warehouses] ([WarehouseID]);
GO

ALTER TABLE [inventory].[StockMovements] WITH CHECK ADD CONSTRAINT [FK_StockMovements_Stock] FOREIGN KEY ([StockID]) REFERENCES [inventory].[Stock] ([StockID]);
GO

ALTER TABLE [reporting].[FactSales] WITH CHECK ADD CONSTRAINT [FK_FactSales_DimCustomer] FOREIGN KEY ([CustomerKey]) REFERENCES [reporting].[DimCustomer] ([CustomerKey]);
GO

ALTER TABLE [reporting].[FactSales] WITH CHECK ADD CONSTRAINT [FK_FactSales_DimDate] FOREIGN KEY ([DateKey]) REFERENCES [reporting].[DimDate] ([DateKey]);
GO

ALTER TABLE [reporting].[FactSales] WITH CHECK ADD CONSTRAINT [FK_FactSales_DimProduct] FOREIGN KEY ([ProductKey]) REFERENCES [reporting].[DimProduct] ([ProductKey]);
GO

ALTER TABLE [sales].[OrderItems] WITH CHECK ADD CONSTRAINT [FK_OrderItems_Orders] FOREIGN KEY ([OrderID]) REFERENCES [sales].[Orders] ([OrderID]);
GO

ALTER TABLE [sales].[OrderItems] WITH CHECK ADD CONSTRAINT [FK_OrderItems_Products] FOREIGN KEY ([ProductID]) REFERENCES [catalog].[Products] ([ProductID]);
GO

ALTER TABLE [sales].[Orders] WITH CHECK ADD CONSTRAINT [FK_Orders_Customers] FOREIGN KEY ([CustomerID]) REFERENCES [customers].[Customers] ([CustomerID]);
GO

ALTER TABLE [sales].[Orders] WITH CHECK ADD CONSTRAINT [FK_Orders_ShippingAddress] FOREIGN KEY ([CustomerID],[ShippingAddressID]) REFERENCES [customers].[Addresses] ([CustomerID],[AddressID]);
GO

ALTER TABLE [sales].[ReturnItems] WITH CHECK ADD CONSTRAINT [FK_ReturnItems_OrderItems] FOREIGN KEY ([OrderItemID]) REFERENCES [sales].[OrderItems] ([OrderItemID]);
GO

ALTER TABLE [sales].[ReturnItems] WITH CHECK ADD CONSTRAINT [FK_ReturnItems_Returns] FOREIGN KEY ([ReturnID]) REFERENCES [sales].[Returns] ([ReturnID]);
GO

ALTER TABLE [sales].[Returns] WITH CHECK ADD CONSTRAINT [FK_Returns_Orders] FOREIGN KEY ([OrderID]) REFERENCES [sales].[Orders] ([OrderID]);
GO

ALTER TABLE [shipping].[DeliveryStatus] WITH CHECK ADD CONSTRAINT [FK_DeliveryStatus_Shipments] FOREIGN KEY ([ShipmentID]) REFERENCES [shipping].[Shipments] ([ShipmentID]);
GO

ALTER TABLE [shipping].[Shipments] WITH CHECK ADD CONSTRAINT [FK_Shipments_Orders] FOREIGN KEY ([OrderID]) REFERENCES [sales].[Orders] ([OrderID]);
GO

/* ===== SOURCE: 04_CheckConstraints.sql ===== */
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

/* ===== SOURCE: 05_NonConstraint_Indexes.sql ===== */
CREATE NONCLUSTERED INDEX [IX_Products_CategoryID] ON [catalog].[Products] ([CategoryID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_Products_SupplierID] ON [catalog].[Products] ([SupplierID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_Addresses_CustomerID] ON [customers].[Addresses] ([CustomerID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_ChartOfAccounts_ParentAccountID] ON [finance].[ChartOfAccounts] ([ParentAccountID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_JournalEntries_EntryDate] ON [finance].[JournalEntries] ([EntryDate] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_JournalEntries_EntryStatus_EntryDate] ON [finance].[JournalEntries] ([EntryStatus] ASC,[EntryDate] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_JournalEntryLines_AccountID] ON [finance].[JournalEntryLines] ([AccountID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_JournalEntryLines_JournalEntryID_AccountID] ON [finance].[JournalEntryLines] ([JournalEntryID] ASC,[AccountID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_Payments_OrderID_Date] ON [finance].[Payments] ([OrderID] ASC,[PaymentDate] ASC);
GO

CREATE UNIQUE NONCLUSTERED INDEX [UX_Payments_TransactionReference] ON [finance].[Payments] ([TransactionReference] ASC) WHERE ([TransactionReference] IS NOT NULL);
GO

CREATE NONCLUSTERED INDEX [IX_Refunds_PaymentID] ON [finance].[Refunds] ([PaymentID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_StockMovements_Reference] ON [inventory].[StockMovements] ([ReferenceType] ASC,[ReferenceID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_StockMovements_StockID_Date] ON [inventory].[StockMovements] ([StockID] ASC,[MovementDate] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_FactSales_Date_Customer] ON [reporting].[FactSales] ([DateKey] ASC,[CustomerKey] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_FactSales_Product_Date] ON [reporting].[FactSales] ([ProductKey] ASC,[DateKey] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_OrderItems_OrderID] ON [sales].[OrderItems] ([OrderID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_OrderItems_ProductID] ON [sales].[OrderItems] ([ProductID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_Orders_CustomerID_OrderDate] ON [sales].[Orders] ([CustomerID] ASC,[OrderDate] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_ReturnItems_OrderItemID] ON [sales].[ReturnItems] ([OrderItemID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_ReturnItems_ReturnID] ON [sales].[ReturnItems] ([ReturnID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_Returns_OrderID] ON [sales].[Returns] ([OrderID] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_DeliveryStatus_ShipmentID_Date] ON [shipping].[DeliveryStatus] ([ShipmentID] ASC,[StatusDate] ASC);
GO

CREATE NONCLUSTERED INDEX [IX_Shipments_OrderID] ON [shipping].[Shipments] ([OrderID] ASC);
GO

CREATE UNIQUE NONCLUSTERED INDEX [UX_Shipments_TrackingNumber] ON [shipping].[Shipments] ([TrackingNumber] ASC) WHERE ([TrackingNumber] IS NOT NULL);
GO
