-- Block 4, task 1. 
DROP TABLE IF EXISTS #ItemTotals;

SELECT
    il.StockItemID,
    SUM(il.ExtendedPrice) AS TotalSales
INTO #ItemTotals
FROM Sales.InvoiceLines il
GROUP BY il.StockItemID;

SELECT si.StockItemName, t.TotalSales
FROM #ItemTotals t
JOIN Warehouse.StockItems si ON si.StockItemID = t.StockItemID
ORDER BY t.TotalSales DESC;