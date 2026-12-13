ALTER PROCEDURE Practice.uspSalesByStockItem (
	@StartDate date,
	@EndDate date,
	@CustomerID int = NULL
)
AS
BEGIN
	SELECT StockItemID, SUM(Quantity) AS UnitsSold
	FROM (
		SELECT o.CustomerID, o.OrderDate, ol.StockItemID, ol.Quantity
		FROM Sales.Orders o
		INNER JOIN Sales.OrderLines ol
			ON o.OrderID = ol.OrderID
	) AS j
	WHERE (@CustomerID IS NULL OR CustomerID = @CustomerID) AND OrderDate >= @StartDate AND OrderDate <= @EndDate
	GROUP BY StockItemID
END
GO

EXEC Practice.uspSalesByStockItem @StartDate = '2016-01-01', @EndDate = '2016-03-31';

