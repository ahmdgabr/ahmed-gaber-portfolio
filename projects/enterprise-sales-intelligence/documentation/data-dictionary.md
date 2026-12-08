# Data Dictionary — Live SQL Server Metadata

Source: EnterpriseSalesDB, read-only extraction, 2026-12-06. This file documents the deployed 23 user tables.

# [catalog].[Categories]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| CategoryID | int | NO | YES | — |
| CategoryName | nvarchar(100) | NO | NO | — |
| Description | nvarchar(500) | YES | NO | — |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |

# [catalog].[Products]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| ProductID | int | NO | YES | — |
| CategoryID | int | NO | NO | — |
| SupplierID | int | NO | NO | — |
| SKU | varchar(50) | NO | NO | — |
| ProductName | nvarchar(150) | NO | NO | — |
| UnitPrice | decimal(12,2) | NO | NO | — |
| IsActive | bit | NO | NO | ((1)) |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |

# [catalog].[Suppliers]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| SupplierID | int | NO | YES | — |
| SupplierName | nvarchar(150) | NO | NO | — |
| ContactEmail | nvarchar(255) | YES | NO | — |
| Phone | varchar(20) | YES | NO | — |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |

# [customers].[Addresses]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| AddressID | int | NO | YES | — |
| CustomerID | int | NO | NO | — |
| AddressLine | nvarchar(200) | NO | NO | — |
| City | nvarchar(100) | NO | NO | — |
| StateProvince | nvarchar(100) | YES | NO | — |
| PostalCode | nvarchar(20) | YES | NO | — |
| Country | nvarchar(100) | NO | NO | — |
| IsDefault | bit | NO | NO | ((0)) |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |

# [customers].[Customers]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| CustomerID | int | NO | YES | — |
| FirstName | nvarchar(50) | NO | NO | — |
| LastName | nvarchar(50) | NO | NO | — |
| Email | nvarchar(255) | NO | NO | — |
| Phone | varchar(20) | YES | NO | — |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |
| IsActive | bit | NO | NO | ((1)) |

# [finance].[ChartOfAccounts]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| AccountID | int | NO | YES | — |
| AccountCode | varchar(20) | NO | NO | — |
| AccountName | nvarchar(100) | NO | NO | — |
| AccountType | varchar(20) | NO | NO | — |
| ParentAccountID | int | YES | NO | — |
| NormalBalance | varchar(6) | NO | NO | — |
| IsActive | bit | NO | NO | ((1)) |
| IsPostable | bit | NO | NO | ((1)) |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |
| Description | nvarchar(250) | YES | NO | — |

# [finance].[JournalEntries]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| JournalEntryID | bigint | NO | YES | — |
| EntryNumber | varchar(30) | NO | NO | — |
| EntryDate | date | NO | NO | — |
| Description | nvarchar(250) | NO | NO | — |
| ReferenceType | varchar(30) | YES | NO | — |
| ReferenceID | bigint | YES | NO | — |
| EntryStatus | varchar(15) | NO | NO | ('DRAFT') |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |
| PostedAt | datetime2 | YES | NO | — |
| ReversedAt | datetime2 | YES | NO | — |

# [finance].[JournalEntryLines]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| JournalEntryLineID | bigint | NO | YES | — |
| JournalEntryID | bigint | NO | NO | — |
| LineNumber | smallint | NO | NO | — |
| AccountID | int | NO | NO | — |
| LineDescription | nvarchar(250) | YES | NO | — |
| DebitAmount | decimal(19,4) | NO | NO | ((0)) |
| CreditAmount | decimal(19,4) | NO | NO | ((0)) |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |

# [finance].[Payments]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| PaymentID | bigint | NO | YES | — |
| OrderID | int | NO | NO | — |
| PaymentMethod | varchar(30) | NO | NO | — |
| PaymentStatus | varchar(20) | NO | NO | ('Pending') |
| Amount | decimal(12,2) | NO | NO | — |
| TransactionReference | varchar(100) | YES | NO | — |
| PaymentDate | datetime2 | NO | NO | (sysdatetime()) |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |

# [finance].[Refunds]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| RefundID | bigint | NO | YES | — |
| PaymentID | bigint | NO | NO | — |
| RefundAmount | decimal(12,2) | NO | NO | — |
| RefundStatus | varchar(20) | NO | NO | ('Pending') |
| RefundDate | datetime2 | NO | NO | (sysdatetime()) |
| RefundReason | nvarchar(300) | YES | NO | — |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |

# [inventory].[Stock]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| StockID | int | NO | YES | — |
| WarehouseID | int | NO | NO | — |
| ProductID | int | NO | NO | — |
| QuantityOnHand | int | NO | NO | ((0)) |
| ReorderLevel | int | NO | NO | ((10)) |
| LastUpdated | datetime2 | NO | NO | (sysdatetime()) |
| UnitCost | decimal(19,4) | NO | NO | ((0)) |

# [inventory].[StockMovements]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| MovementID | bigint | NO | YES | — |
| StockID | int | NO | NO | — |
| MovementType | varchar(20) | NO | NO | — |
| Quantity | int | NO | NO | — |
| ReferenceType | varchar(30) | YES | NO | — |
| ReferenceID | int | YES | NO | — |
| MovementDate | datetime2 | NO | NO | (sysdatetime()) |
| Notes | nvarchar(300) | YES | NO | — |

# [inventory].[Warehouses]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| WarehouseID | int | NO | YES | — |
| WarehouseName | nvarchar(150) | NO | NO | — |
| City | nvarchar(100) | NO | NO | — |
| Country | nvarchar(100) | NO | NO | — |
| IsActive | bit | NO | NO | ((1)) |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |

# [reporting].[DimCustomer]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| CustomerKey | int | NO | YES | — |
| CustomerID | int | NO | NO | — |
| CustomerName | nvarchar(120) | NO | NO | — |
| Email | nvarchar(255) | YES | NO | — |
| City | nvarchar(100) | YES | NO | — |
| Country | nvarchar(100) | YES | NO | — |

# [reporting].[DimDate]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| DateKey | int | NO | NO | — |
| FullDate | date | NO | NO | — |
| DayNumber | tinyint | NO | NO | — |
| DayName | nvarchar(15) | NO | NO | — |
| MonthNumber | tinyint | NO | NO | — |
| MonthName | nvarchar(15) | NO | NO | — |
| QuarterNumber | tinyint | NO | NO | — |
| YearNumber | smallint | NO | NO | — |
| IsWeekend | bit | NO | NO | — |

# [reporting].[DimProduct]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| ProductKey | int | NO | YES | — |
| ProductID | int | NO | NO | — |
| SKU | varchar(50) | NO | NO | — |
| ProductName | nvarchar(150) | NO | NO | — |
| CategoryName | nvarchar(100) | NO | NO | — |
| SupplierName | nvarchar(150) | NO | NO | — |

# [reporting].[FactSales]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| SalesKey | bigint | NO | YES | — |
| DateKey | int | NO | NO | — |
| CustomerKey | int | NO | NO | — |
| ProductKey | int | NO | NO | — |
| OrderID | int | NO | NO | — |
| OrderItemID | int | NO | NO | — |
| Quantity | int | NO | NO | — |
| GrossAmount | decimal(14,2) | NO | NO | — |
| DiscountAmount | decimal(14,2) | NO | NO | — |
| NetAmount | decimal(14,2) | NO | NO | — |

# [sales].[OrderItems]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| OrderItemID | int | NO | YES | — |
| OrderID | int | NO | NO | — |
| ProductID | int | NO | NO | — |
| Quantity | int | NO | NO | — |
| UnitPrice | decimal(12,2) | NO | NO | — |
| DiscountAmount | decimal(12,2) | NO | NO | ((0)) |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |

# [sales].[Orders]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| OrderID | int | NO | YES | — |
| OrderNumber | varchar(30) | NO | NO | — |
| CustomerID | int | NO | NO | — |
| ShippingAddressID | int | NO | NO | — |
| OrderDate | datetime2 | NO | NO | (sysdatetime()) |
| OrderStatus | varchar(20) | NO | NO | ('Pending') |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |

# [sales].[ReturnItems]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| ReturnItemID | int | NO | YES | — |
| ReturnID | int | NO | NO | — |
| OrderItemID | int | NO | NO | — |
| Quantity | int | NO | NO | — |
| ReturnReason | nvarchar(200) | NO | NO | — |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |

# [sales].[Returns]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| ReturnID | int | NO | YES | — |
| OrderID | int | NO | NO | — |
| ReturnDate | datetime2 | NO | NO | (sysdatetime()) |
| ReturnStatus | varchar(20) | NO | NO | ('Requested') |
| ReturnNotes | nvarchar(500) | YES | NO | — |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |

# [shipping].[DeliveryStatus]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| DeliveryStatusID | bigint | NO | YES | — |
| ShipmentID | bigint | NO | NO | — |
| Status | varchar(30) | NO | NO | — |
| StatusDate | datetime2 | NO | NO | (sysdatetime()) |
| Location | nvarchar(200) | YES | NO | — |
| Notes | nvarchar(500) | YES | NO | — |

# [shipping].[Shipments]
| Column | SQL Type | Nullable | Identity | Default |
|---|---|---|---|---|
| ShipmentID | bigint | NO | YES | — |
| OrderID | int | NO | NO | — |
| TrackingNumber | varchar(100) | YES | NO | — |
| CarrierName | nvarchar(100) | YES | NO | — |
| ShipmentStatus | varchar(20) | NO | NO | ('Preparing') |
| ShippingCost | decimal(12,2) | NO | NO | ((0)) |
| ShippedAt | datetime2 | YES | NO | — |
| EstimatedDeliveryDate | date | YES | NO | — |
| DeliveredAt | datetime2 | YES | NO | — |
| CreatedAt | datetime2 | NO | NO | (sysdatetime()) |
