# Physical SQL Server Database ERD

This diagram is reconstructed from the live database's extracted foreign-key metadata, not from the older SSMS screenshot. It covers the 23 project tables and 22 declared foreign-key relationships. The system table dbo.sysdiagrams is excluded.

```mermaid
erDiagram
    customers_Customers {
        bigint CustomerID PK
    }
    customers_Addresses {
        bigint AddressID PK
        bigint CustomerID FK
    }
    catalog_Categories {
        int CategoryID PK
    }
    catalog_Suppliers {
        int SupplierID PK
    }
    catalog_Products {
        int ProductID PK
        int CategoryID FK
        int SupplierID FK
    }
    sales_Orders {
        bigint OrderID PK
        bigint CustomerID FK
        bigint ShippingAddressID FK
    }
    sales_OrderItems {
        bigint OrderItemID PK
        bigint OrderID FK
        int ProductID FK
    }
    sales_Returns {
        bigint ReturnID PK
        bigint OrderID FK
    }
    sales_ReturnItems {
        bigint ReturnItemID PK
        bigint ReturnID FK
        bigint OrderItemID FK
    }
    inventory_Warehouses {
        int WarehouseID PK
    }
    inventory_Stock {
        bigint StockID PK
        int WarehouseID FK
        int ProductID FK
    }
    inventory_StockMovements {
        bigint MovementID PK
        bigint StockID FK
    }
    finance_Payments {
        bigint PaymentID PK
        bigint OrderID FK
    }
    finance_Refunds {
        bigint RefundID PK
        bigint PaymentID FK
    }
    finance_ChartOfAccounts {
        int AccountID PK
    }
    finance_JournalEntries {
        bigint JournalEntryID PK
    }
    finance_JournalEntryLines {
        bigint JournalEntryLineID PK
        bigint JournalEntryID FK
        int AccountID FK
    }
    shipping_Shipments {
        bigint ShipmentID PK
        bigint OrderID FK
    }
    shipping_DeliveryStatus {
        bigint DeliveryStatusID PK
        bigint ShipmentID FK
    }
    reporting_DimDate {
        int DateKey PK
    }
    reporting_DimCustomer {
        int CustomerKey PK
    }
    reporting_DimProduct {
        int ProductKey PK
    }
    reporting_FactSales {
        bigint SalesKey PK
        int DateKey FK
        int CustomerKey FK
        int ProductKey FK
    }

    customers_Customers ||--o{ customers_Addresses : CustomerID
    customers_Customers ||--o{ sales_Orders : CustomerID
    customers_Addresses ||--o{ sales_Orders : CustomerID_and_ShippingAddressID
    catalog_Categories ||--o{ catalog_Products : CategoryID
    catalog_Suppliers ||--o{ catalog_Products : SupplierID
    sales_Orders ||--o{ sales_OrderItems : OrderID
    catalog_Products ||--o{ sales_OrderItems : ProductID
    sales_Orders ||--o{ sales_Returns : OrderID
    sales_Returns ||--o{ sales_ReturnItems : ReturnID
    sales_OrderItems ||--o{ sales_ReturnItems : OrderItemID
    inventory_Warehouses ||--o{ inventory_Stock : WarehouseID
    catalog_Products ||--o{ inventory_Stock : ProductID
    inventory_Stock ||--o{ inventory_StockMovements : StockID
    sales_Orders ||--o{ finance_Payments : OrderID
    finance_Payments ||--o{ finance_Refunds : PaymentID
    sales_Orders ||--o{ shipping_Shipments : OrderID
    shipping_Shipments ||--o{ shipping_DeliveryStatus : ShipmentID
    reporting_DimDate ||--o{ reporting_FactSales : DateKey
    reporting_DimCustomer ||--o{ reporting_FactSales : CustomerKey
    reporting_DimProduct ||--o{ reporting_FactSales : ProductKey
    finance_ChartOfAccounts ||--o{ finance_JournalEntryLines : AccountID
    finance_JournalEntries ||--o{ finance_JournalEntryLines : JournalEntryID
```

## Relationship notes
- The Orders-to-Addresses relationship is composite: (CustomerID, ShippingAddressID) references (CustomerID, AddressID). It is not a simple ShippingAddressID-only foreign key.
- Stock is unique by (WarehouseID, ProductID), allowing one product to be stocked in multiple warehouses.
- Finance journals use JournalEntries as headers and JournalEntryLines as detail rows; ChartOfAccounts supplies the account dimension.
- The reporting FactSales table has foreign keys to DimDate, DimCustomer and DimProduct. The SQL reporting star-schema tables were empty in the validated snapshot; the Power BI semantic-model date dimension is a separate object.
- Shipment, delivery and return tables are structurally related but contained no event rows in the validated dataset.
- This is the physical SQL Server relationship model. The separate Power BI model screenshot documents semantic-model relationships and should not be confused with this ERD.

## Source and evidence
Generated from the extracted foreign-key definitions in [04_ForeignKeys_Checks_PrimaryKeys.sql](../source-scripts/99_Extracted_From_Database/04_ForeignKeys_Checks_PrimaryKeys.sql). Table and key inventory is available in [01_Table_Columns_Keys_Constraints.txt](../source-scripts/99_Extracted_From_Database/01_Table_Columns_Keys_Constraints.txt).
