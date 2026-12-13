USE WWIWarehouse;
GO

DROP TABLE IF EXISTS dbo.FactSales;
DROP TABLE IF EXISTS dbo.DimCustomer;
DROP TABLE IF EXISTS dbo.DimStockItem;
DROP TABLE IF EXISTS dbo.DimDate;
GO

CREATE TABLE dbo.DimCustomer (
    CustomerKey int IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CustomerID int NOT NULL,
    CustomerName nvarchar(200) NOT NULL,
    Category nvarchar(100) NOT NULL,
    BuyingGroup nvarchar(100),
    City nvarchar(100) NOT NULL,
    [State or Province] nvarchar(100) NOT NULL,
    LoadedAt datetime2 NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE dbo.DimStockItem (
    StockItemKey int IDENTITY(1,1) NOT NULL PRIMARY KEY,
    StockItemID int NOT NULL,
    StockItemName nvarchar(200) NOT NULL,
    Brand nvarchar(100),
    Color nvarchar(40),
    LoadedAt datetime2 NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE dbo.DimDate (
    DateKey    int          NOT NULL PRIMARY KEY,
    [Date]     date         NOT NULL,
    [Year]     int          NOT NULL,
    [Quarter]  int          NOT NULL,
    [Month]    int          NOT NULL,
    MonthName  nvarchar(20) NOT NULL,
    DayOfWeek  nvarchar(20) NOT NULL
);
GO

CREATE TABLE dbo.FactSales (
    CustomerKey int NOT NULL REFERENCES dbo.DimCustomer (CustomerKey),
    StockItemKey int NOT NULL REFERENCES dbo.DimStockItem (StockItemKey),
    DateKey int NOT NULL REFERENCES dbo.DimDate (DateKey),
    InvoiceID int NOT NULL,
    InvoiceLineID int NOT NULL,
    Quantity int NOT NULL,
    UnitPrice decimal(18,2) NOT NULL,
    TaxRate decimal(18,3) NOT NULL,
    TaxAmount decimal(18,2) NOT NULL,
    LineProfit decimal(18,2) NOT NULL,
    ExtendedPrice decimal(18,2) NOT NULL,
    LoadedAt datetime2 NOT NULL DEFAULT SYSDATETIME()
);
GO