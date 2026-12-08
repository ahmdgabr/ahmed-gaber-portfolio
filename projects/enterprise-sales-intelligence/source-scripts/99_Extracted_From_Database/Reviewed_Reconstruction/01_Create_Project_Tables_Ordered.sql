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
