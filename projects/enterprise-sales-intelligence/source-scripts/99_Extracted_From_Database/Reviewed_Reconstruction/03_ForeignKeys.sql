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
