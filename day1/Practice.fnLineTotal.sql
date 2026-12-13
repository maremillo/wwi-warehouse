CREATE FUNCTION Practice.fnLineTotal (
	@Quantity int,
	@UnitPrice decimal(18,2),
	@TaxRate decimal(18,3)
)
RETURNS decimal(18,2)
AS
BEGIN
	RETURN (@Quantity * @UnitPrice) * (1 + 0.01 * @TaxRate)
END

SELECT
    ol.OrderLineID,
    ol.Quantity,
    ol.UnitPrice,
    ol.TaxRate,
    Practice.fnLineTotal(ol.Quantity, ol.UnitPrice, ol.TaxRate) AS LineTotal
FROM Sales.OrderLines ol;