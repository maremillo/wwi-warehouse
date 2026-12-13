USE WideWorldImporters
GO

-- 2. Rank stock items by total quantity sold
WITH stockitems_sold_qty (StockItemID, StockItemName, TotalSold)
AS (
	SELECT s.StockItemID, s.StockItemName, SUM(i.Quantity) AS TotalSold
	FROM Warehouse.StockItems s
	INNER JOIN Sales.InvoiceLines i
		ON s.StockItemID = i.StockItemID
	GROUP BY s.StockItemID, s.StockItemName
)

SELECT StockItemID, StockItemName, TotalSold, ROW_NUMBER() OVER (ORDER BY TotalSold DESC) AS Rank2, RANK() OVER (ORDER BY TotalSold DESC) AS Rank1, DENSE_RANK() OVER (ORDER BY TotalSold DESC) AS Rank3
FROM stockitems_sold_qty;

-- 3. Compute a running total of invoice value per customer
WITH customer_invoice2 (CustomerID, InvoiceID, InvoiceDate, InvoiceTotal)
AS (
SELECT c.CustomerID, i.InvoiceID, i.InvoiceDate, SUM(il.ExtendedPrice) InvoiceTotal
FROM Sales.Customers c
INNER JOIN Sales.Invoices i
	ON c.CustomerID = i.CustomerID
INNER JOIN Sales.InvoiceLines il
	ON i.InvoiceID = il.InvoiceID
GROUP BY c.CustomerID, i.InvoiceID, i.InvoiceDate
)

--SELECT CustomerID, InvoiceDate, InvoiceTotal, SUM(InvoiceTotal) OVER (PARTITION BY CustomerID ORDER BY InvoiceDate) AS RunningTotal
--FROM customer_invoice2
--ORDER BY CustomerID, InvoiceDate

-- 4. With LAG show the number of days between each customer's consecutive orders
SELECT CustomerID, InvoiceDate, InvoiceTotal, RunningTotal, DATEDIFF(DAY, PrevInvoiceDate, InvoiceDate) AS DaysSinceLast
FROM (
	SELECT CustomerID, InvoiceDate, InvoiceTotal, SUM(InvoiceTotal) OVER (PARTITION BY CustomerID ORDER BY InvoiceDate) AS RunningTotal, LAG (InvoiceDate, 1, '2000-01-01') OVER (PARTITION BY CustomerID ORDER BY InvoiceDate) AS PrevInvoiceDate
	FROM customer_invoice2
) AS t
ORDER BY CustomerID, InvoiceDate

-- 5. Return the 3 most recent orders per customer
SELECT CustomerID, OrderID, OrderDate, RankRecent
FROM (
	SELECT CustomerID, OrderID, OrderDate, ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY OrderDate DESC) AS RankRecent
	FROM Sales.Orders
) AS t
WHERE RankRecent < 4
ORDER BY CustomerID, RankRecent