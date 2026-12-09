/*
  Creates the tables the FirstSample packages need.
  Safe to run more than once: existing tables are left alone.

  Run it in the database the packages use (the SourceDB project parameter):
    sqlcmd -S .\atlas -d AdvWrk17 -E -i scripts\setup-database.sql
*/
SET NOCOUNT ON;
GO

IF SCHEMA_ID(N'stage') IS NULL
    EXEC (N'CREATE SCHEMA [stage]');
GO

-- Target of ImportCSV.dtsx (truncated and reloaded on every run)
IF OBJECT_ID(N'dbo.ImportProducts', N'U') IS NULL
    CREATE TABLE dbo.ImportProducts
    (
        ProductID       varchar(50) NULL,
        ProductName     varchar(50) NULL,
        SupplierID      varchar(50) NULL,
        CategoryID      varchar(50) NULL,
        QuantityPerUnit varchar(50) NULL,
        UnitPrice       varchar(50) NULL,
        UnitsInStock    varchar(50) NULL,
        UnitsOnOrder    varchar(50) NULL,
        ReorderLevel    varchar(50) NULL,
        Discontinued    varchar(50) NULL
    );
GO

-- Target of Products.dtsx and ControlFlow.dtsx (insert new rows, update changed names)
IF OBJECT_ID(N'dbo.ProductsCSV', N'U') IS NULL
    CREATE TABLE dbo.ProductsCSV
    (
        ProductID       varchar(50)  NULL,
        ProductName     varchar(100) NULL,
        SupplierID      varchar(50)  NULL,
        CategoryID      varchar(50)  NULL,
        QuantityPerUnit varchar(50)  NULL,
        UnitPrice       varchar(50)  NULL,
        UnitsInStock    varchar(50)  NULL,
        UnitsOnOrder    varchar(50)  NULL,
        ReorderLevel    varchar(50)  NULL,
        Discontinued    varchar(50)  NULL,
        intProductID    int          NULL
    );
GO

-- Holds changed rows for ControlFlow.dtsx before one set-based UPDATE
IF OBJECT_ID(N'stage.UpdateProducts', N'U') IS NULL
    CREATE TABLE stage.UpdateProducts
    (
        ProductID   varchar(50)  NULL,
        ProductName varchar(100) NULL
    );
GO

PRINT 'FirstSample tables are ready in database ' + DB_NAME() + '.';
GO
