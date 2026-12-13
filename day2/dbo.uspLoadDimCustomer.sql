USE WWIWarehouse;
GO

CREATE OR ALTER PROCEDURE dbo.uspLoadFactSales
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @LastLoaded int;

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @LastLoaded = ISNULL(MAX(InvoiceLineID), 0)
        FROM dbo.FactSales;

        WITH FactSalesSrc AS (

            SELECT
                dc.CustomerKey,
                ds.StockItemKey,
                dd.DateKey,
                target.InvoiceID,
                target.InvoiceLineID,
                target.Quantity,
                target.UnitPrice,
                target.TaxRate,
                target.TaxAmount,
                target.LineProfit,
                target.ExtendedPrice

            FROM (
                SELECT src.InvoiceID, tgt.InvoiceLineID, src.InvoiceDate, src.CustomerID, tgt.StockItemID, tgt.Quantity, tgt.UnitPrice, tgt.TaxRate, tgt.TaxAmount, tgt.LineProfit, tgt.ExtendedPrice
                FROM WideWorldImporters.Sales.Invoices AS src
                INNER JOIN WideWorldImporters.Sales.InvoiceLines AS tgt
                    ON src.InvoiceID = tgt.InvoiceID
            ) AS target
            LEFT JOIN dbo.DimCustomer as dc
                ON target.CustomerID = dc.CustomerID
            LEFT JOIN dbo.DimStockItem as ds
                ON target.StockItemID = ds.StockItemID
            LEFT JOIN dbo.DimDate as dd
                ON target.InvoiceDate = dd.[Date]
        )
      
        INSERT INTO dbo.FactSales (CustomerKey, StockItemKey, DateKey, InvoiceID, InvoiceLineID, Quantity, UnitPrice, TaxRate, TaxAmount, LineProfit, ExtendedPrice)
        SELECT CustomerKey, StockItemKey, DateKey, InvoiceID, InvoiceLineID, Quantity, UnitPrice, TaxRate, TaxAmount, LineProfit, ExtendedPrice
        FROM FactSalesSrc
        WHERE InvoiceLineID > @LastLoaded

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO