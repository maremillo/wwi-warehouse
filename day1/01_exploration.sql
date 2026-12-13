USE WideWorldImporters;
GO

SELECT TOP 20 *
FROM Sales.Customers;

SELECT TOP 20 *
FROM Sales.Orders;

SELECT TOP 20 *
FROM Sales.OrderLines;

SELECT TOP 20 *
FROM Sales.Invoices;

SELECT TOP 20 *
FROM Sales.InvoiceLines;

SELECT TOP 20 *
FROM Warehouse.StockItems;

-- Every table with its row count
SELECT s.name AS SchemaName, t.name AS TableName, SUM(p.rows) AS Rows
FROM sys.tables t
JOIN sys.schemas s ON s.schema_id = t.schema_id
JOIN sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
GROUP BY s.name, t.name
ORDER BY Rows DESC;

SELECT COUNT(*) AS Count
FROM Sales.Invoices;

SELECT c.CustomerName, c.DeliveryAddressLine1, o.OrderID, o.OrderDate, o.ExpectedDeliveryDate
FROM Sales.Customers c
INNER JOIN Sales.Orders o
	ON c.CustomerID = o.CustomerID
ORDER BY c.CustomerName;

WITH order_count (OrderYear, OrderMonth, OrderCount)
AS (
SELECT t.OrderYear, t.OrderMonth, COUNT(*) AS OrderCount
FROM (
SELECT DATEPART(YEAR, OrderDate) AS OrderYear, DATEPART(MONTH, OrderDate) AS OrderMonth
FROM Sales.Orders) AS t
GROUP BY t.OrderYear, t.OrderMonth
)

SELECT *
FROM (
	SELECT t.OrderID, t.OrderYear, t.OrderMonth
	FROM (
		SELECT OrderID, DATEPART(YEAR, OrderDate) AS OrderYear, DATEPART(MONTH, OrderDate) AS OrderMonth
		FROM Sales.Orders) AS t
) AS k
PIVOT (
	COUNT(k.OrderID)
	FOR k.OrderYear IN ([2013], [2014], [2015], [2016])
) AS pivot_table
ORDER BY OrderMonth;

WITH customer_invoice (CustomerID, CustomerName, TotalInvoiced)
AS (
SELECT c.CustomerID, c.CustomerName, SUM(il.ExtendedPrice) AS TotalInvoiced
FROM Sales.Customers c
INNER JOIN Sales.Invoices i
	ON c.CustomerID = i.CustomerID
INNER JOIN Sales.InvoiceLines il
	ON i.InvoiceID = il.InvoiceID
GROUP BY c.CustomerID, c.CustomerName
)

-- SELECT COUNT(*) AS NRows
-- FROM customer_invoice;

SELECT *
FROM customer_invoice
WHERE TotalInvoiced > (
	SELECT AVG(TotalInvoiced)
	FROM customer_invoice
);

SELECT *
FROM (
	SELECT DISTINCT StockItemID
	FROM Sales.OrderLines
) AS k;


SELECT *
FROM Sales.InvoiceLines
WHERE UnitPrice IS NULL

EXEC sp_help 'Sales.InvoiceLines';
