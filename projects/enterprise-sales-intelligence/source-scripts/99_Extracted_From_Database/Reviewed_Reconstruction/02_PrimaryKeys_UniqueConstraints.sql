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
