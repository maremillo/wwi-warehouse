USE WideWorldImporters;
GO

CREATE VIEW Practice.vCustomerOrderSummary
AS
SELECT c.CustomerID, COUNT(o.OrderID) AS OrderCount, MIN(o.OrderDate) AS FirstOrder, MAX(o.OrderDate) AS LastOrder
FROM Sales.Customers c
INNER JOIN Sales.Orders o
	ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID