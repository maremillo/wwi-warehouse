CREATE TABLE Practice.CustomerSummary (
	CustomerID int PRIMARY KEY,
	CustomerName nvarchar(100),
	TotalSales decimal(38,2),
	LastUpdated datetime2 NOT NULL DEFAULT SYSDATETIME()
);