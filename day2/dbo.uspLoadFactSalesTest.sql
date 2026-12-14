USE WWIWarehouse;
GO

EXEC sp_help 'dbo.DimCustomer'

EXEC dbo.uspLoadDimCustomer

SELECT COUNT(*)
FROM dbo.DimCustomer

SELECT *
FROM dbo.DimCustomer
WHERE CustomerID = 2

UPDATE dbo.DimCustomer SET City = 'Wrong' WHERE CustomerID = 2;

-- Testing FactSales

EXEC dbo.uspLoadFactSales

SELECT COUNT(*) FROM dbo.FactSales

EXEC sp_help 'dbo.FactSales'

SELECT COUNT(*) FROM dbo.FactSales WHERE InvoiceLineID > 228000;

DELETE FROM dbo.FactSales WHERE InvoiceLineID > 227265;

-- day 3

SELECT TOP 1 StockItemKey
FROM dbo.FactSales
ORDER BY InvoiceLineID DESC;

SELECT *
FROM dbo.DimStockItem
WHERE StockItemKey = 101

UPDATE dbo.DimStockItem SET StockItemID = 99999 WHERE StockItemKey = 101

SELECT * FROM dbo.FactSalesReject

UPDATE dbo.DimStockItem SET StockItemID = 130 WHERE StockItemKey = 101;