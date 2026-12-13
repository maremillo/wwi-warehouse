USE WWIWarehouse;
GO

EXEC sp_help 'dbo.FactSales'

EXEC dbo.uspLoadDimCustomer

SELECT *
FROM dbo.DimCustomer
WHERE CustomerID = 2

UPDATE dbo.DimCustomer SET City = 'Wrong' WHERE CustomerID = 2;