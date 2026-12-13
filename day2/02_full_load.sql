USE WWIWarehouse;
GO

-- DimCustomer
WITH CityStateProvince AS (
    SELECT CityID, CityName, StateProvinceName
    FROM WideWorldImporters.Application.Cities AS c
    INNER JOIN WideWorldImporters.Application.StateProvinces AS s
        ON c.StateProvinceID = s.StateProvinceID
)

INSERT INTO dbo.DimCustomer (CustomerKey, CustomerID, CustomerName, Category, BuyingGroup, City, [State or Province])
SELECT ROW_NUMBER() OVER (ORDER BY c.CustomerID) AS CustomerKey, CustomerID, CustomerName, CustomerCategoryName, BuyingGroupName, CityName, StateProvinceName
FROM WideWorldImporters.Sales.Customers AS c
INNER JOIN WideWorldImporters.Sales.CustomerCategories AS cc
    ON c.CustomerCategoryID = cc.CustomerCategoryID
LEFT JOIN WideWorldImporters.Sales.BuyingGroups AS g
    ON c.BuyingGroupID = g.BuyingGroupID
INNER JOIN CityStateProvince AS cs
    ON c.DeliveryCityID = cs.CityID
ORDER BY CustomerKey;

-- DimStockItem
INSERT INTO dbo.DimStockItem (StockItemKey, StockItemID, StockItemName, Brand, Color)
SELECT ROW_NUMBER() OVER (ORDER BY s.StockItemID) AS StockItemKey, s.StockItemID, s.StockItemName, s.Brand, c.ColorName
FROM WideWorldImporters.Warehouse.StockItems AS s
LEFT JOIN WideWorldImporters.Warehouse.Colors AS c
    ON s.ColorID = c.ColorID
ORDER BY StockItemKey;

-- DimDate
WITH Dates AS (
    SELECT CAST('2013-01-01' AS date) AS [Date]
    UNION ALL
    SELECT DATEADD(DAY, 1, [Date])
    FROM Dates
    WHERE [Date] < '2016-12-31'
)
INSERT INTO dbo.DimDate (DateKey, [Date], [Year], [Quarter], [Month], MonthName, DayOfWeek)
SELECT
    YEAR([Date]) * 10000 + MONTH([Date]) * 100 + DAY([Date]),
    [Date],
    YEAR([Date]),
    DATEPART(QUARTER, [Date]),
    MONTH([Date]),
    DATENAME(MONTH, [Date]),
    DATENAME(WEEKDAY, [Date])
FROM Dates
OPTION (MAXRECURSION 0);

-- FactSales
WITH InvoicesAndLines AS (
    SELECT src.InvoiceID, tgt.InvoiceLineID, src.InvoiceDate, src.CustomerID, tgt.StockItemID, tgt.Quantity, tgt.UnitPrice, tgt.TaxRate, tgt.TaxAmount, tgt.LineProfit, tgt.ExtendedPrice
    FROM WideWorldImporters.Sales.Invoices AS src
    INNER JOIN WideWorldImporters.Sales.InvoiceLines AS tgt
        ON src.InvoiceID = tgt.InvoiceID
)
INSERT INTO dbo.FactSales (CustomerKey, StockItemKey, DateKey, InvoiceID, InvoiceLinesID, Quantity, UnitPrice, TaxRate, TaxAmount, LineProfit, ExtendedPrice)
SELECT dc.CustomerKey, ds.StockItemKey, dd.DateKey, src.InvoiceID, src.InvoiceLineID, src.Quantity, src.UnitPrice, src.TaxRate, src.TaxAmount, src.LineProfit, src.ExtendedPrice
FROM InvoicesAndLines AS src
LEFT JOIN dbo.DimCustomer as dc
    ON src.CustomerID = dc.CustomerID
LEFT JOIN dbo.DimStockItem as ds
    ON src.StockItemID = ds.StockItemID
LEFT JOIN dbo.DimDate as dd
    ON src.InvoiceDate = dd.[Date];

-- test

SELECT COUNT(*)
FROM dbo.FactSales