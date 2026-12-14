USE WWIWarehouse;
GO

CREATE TABLE dbo.FactSalesReject (
    CustomerID int NOT NULL REFERENCES dbo.DimCustomer (CustomerKey),
    StockItemID int NOT NULL REFERENCES dbo.DimStockItem (StockItemKey),
    InvoiceLineID int NOT NULL,
    RejectedAt datetime2 NOT NULL DEFAULT SYSDATETIME()
);
GO