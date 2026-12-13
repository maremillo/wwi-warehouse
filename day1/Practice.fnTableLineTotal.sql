CREATE FUNCTION Practice.fnTableLineTotal (@CustomerID int)
RETURNS TABLE
AS
RETURN
(
	SELECT o.OrderID, Practice.fnLineTotal(ol.Quantity, ol.UnitPrice, ol.TaxRate) AS LineTotal
	FROM Sales.Orders o
	INNER JOIN Sales.OrderLines ol
		ON o.OrderID = ol.OrderID
	WHERE CustomerID = @CustomerID
);
GO

SELECT *
FROM Practice.fnTableLineTotal(57)
ORDER BY OrderID

SELECT CustomerID, o.OrderID, ol.OrderLineID
FROM Sales.Orders o
INNER JOIN Sales.OrderLines ol
	ON o.OrderID = ol.OrderID
WHERE CustomerID = 57
ORDER BY OrderID