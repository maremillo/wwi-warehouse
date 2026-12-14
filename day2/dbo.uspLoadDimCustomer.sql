USE WWIWarehouse;
GO

CREATE OR ALTER PROCEDURE dbo.uspLoadDimCustomer
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        WITH DimCustomerSrc AS (
            SELECT 
                CustomerID,
                CustomerName         COLLATE DATABASE_DEFAULT AS CustomerName, 
                CustomerCategoryName COLLATE DATABASE_DEFAULT AS CustomerCategoryName, 
                BuyingGroupName      COLLATE DATABASE_DEFAULT AS BuyingGroupName, 
                CityName             COLLATE DATABASE_DEFAULT AS CityName, 
                StateProvinceName    COLLATE DATABASE_DEFAULT AS StateProvinceName
            FROM WideWorldImporters.Sales.Customers AS c
            INNER JOIN WideWorldImporters.Sales.CustomerCategories AS cc
                ON c.CustomerCategoryID = cc.CustomerCategoryID
            LEFT JOIN WideWorldImporters.Sales.BuyingGroups AS g
                ON c.BuyingGroupID = g.BuyingGroupID
            INNER JOIN (
                SELECT CityID, CityName, StateProvinceName
                FROM WideWorldImporters.Application.Cities AS c
                INNER JOIN WideWorldImporters.Application.StateProvinces AS s
                    ON c.StateProvinceID = s.StateProvinceID
            ) AS cs
                ON c.DeliveryCityID = cs.CityID
        )

        MERGE dbo.DimCustomer AS target
        USING DimCustomerSrc AS source
        ON target.CustomerID = source.CustomerID
        WHEN MATCHED AND (
            target.CustomerName  <> source.CustomerName
            OR target.Category      <> source.CustomerCategoryName
            OR target.BuyingGroup IS DISTINCT FROM source.BuyingGroupName
            OR target.City          <> source.CityName
            OR target.[State or Province] <> source.StateProvinceName
        ) THEN
            UPDATE SET 
                target.CustomerName = source.CustomerName,
                target.Category = source.CustomerCategoryName,
                target.BuyingGroup = source.BuyingGroupName,
                target.City = source.CityName,
                target.[State or Province] = source.StateProvinceName,
                target.LoadedAt = SYSDATETIME()
        WHEN NOT MATCHED BY TARGET THEN
            INSERT (CustomerID, CustomerName, Category, BuyingGroup, City, [State or Province]) 
            VALUES (source.CustomerID, source.CustomerName, source.CustomerCategoryName, source.BuyingGroupName, source.CityName, source.StateProvinceName);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO