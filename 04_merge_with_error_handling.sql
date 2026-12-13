CREATE OR ALTER PROCEDURE Practice.uspExample
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        WITH CustomerTotals (CustomerID, CustomerName, TotalSales)
        AS (
            SELECT c.CustomerID, c.CustomerName, SUM(il.ExtendedPrice) AS TotalSales
            FROM Sales.Customers c
            INNER JOIN Sales.Invoices i
	            ON c.CustomerID = i.CustomerID
            INNER JOIN Sales.InvoiceLines il
	            ON i.InvoiceID = il.InvoiceID
            GROUP BY c.CustomerID, c.CustomerName
            )
        MERGE Practice.CustomerSummary AS target
        USING CustomerTotals AS source
        ON target.CustomerID = source.CustomerID
        WHEN MATCHED AND target.TotalSales <> source.TotalSales THEN
	        UPDATE SET 
		        target.TotalSales = source.TotalSales,
		        target.LastUpdated = SYSDATETIME()
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (CustomerID, CustomerName, TotalSales) 
	        VALUES (source.CustomerID, source.CustomerName, source.TotalSales);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO

EXEC Practice.uspExample;

SELECT *
FROM Practice.CustomerSummary

UPDATE Practice.CustomerSummary
SET TotalSales = 0
WHERE CustomerID = 1;