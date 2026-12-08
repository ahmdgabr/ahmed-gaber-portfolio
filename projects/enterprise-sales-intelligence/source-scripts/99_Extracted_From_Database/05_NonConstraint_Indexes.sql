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
