USE EnterpriseSalesDB;
GO

ALTER TABLE inventory.Stock
ADD UnitCost DECIMAL(19,4) NOT NULL
    CONSTRAINT DF_Stock_UnitCost DEFAULT (0);
GO