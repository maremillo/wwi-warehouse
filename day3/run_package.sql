DECLARE @execution_id bigint;

EXEC SSISDB.catalog.create_execution
    @folder_name  = N'WWI',
    @project_name = N'WWIWarehouseETL',
    @package_name = N'LoadWarehouse.dtsx',
    @execution_id = @execution_id OUTPUT;

EXEC SSISDB.catalog.start_execution @execution_id;

SELECT @execution_id AS ExecutionID;