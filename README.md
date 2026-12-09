# SSIS Sample

A small SQL Server Integration Services (SSIS) project for learning. It loads product data from CSV files into SQL Server.

## Packages

| Package | What it does |
| --- | --- |
| `ImportCSV.dtsx` | Loads every CSV file in the Data folder into `dbo.ImportProducts`, then moves the files to the Processed folder. |
| `Products.dtsx` | Adds new products to `dbo.ProductsCSV` and updates changed names, one row at a time. |
| `ControlFlow.dtsx` | Does the same as `Products.dtsx`, but updates all changed names with one SQL statement. |
| `Test.dtsx` | Empty package. |

### How ImportCSV works

1. Starts a transaction.
2. Counts the rows in the table. If there are any, it empties the table.
3. Loads each CSV file.
4. Commits. If any file fails, everything is rolled back and the table keeps its old data.
5. Moves each file to the Processed folder and adds the date and time to its name, for example `Products_20260310_175434.csv`.

## What you need

- SQL Server with Integration Services
- Visual Studio 2022 with the SQL Server Integration Services Projects extension

## Setup

1. Create the tables:

   ```powershell
   sqlcmd -S .\atlas -d AdvWrk17 -E -i scripts\setup-database.sql
   ```

2. Open `src\FirstSample\FirstSample.sln` in Visual Studio.

3. Check the project parameters (`Project.params`) and change them to match your machine:

   | Parameter | Meaning |
   | --- | --- |
   | `SourceServer` | SQL Server name |
   | `SourceDB` | Database name |
   | `DataFolder` | Folder with the CSV files |
   | `ProcessedFolder` | Folder the files are moved to |

4. Run a package with **Start** (F5).

A sample file is in `src\Data\Products.csv`.

## Deploy and schedule (optional)

Build the project first, then:

```powershell
# Deploy to the SSIS catalog (SSISDB)
.\scripts\deploy.ps1

# Create a SQL Server Agent job that runs ImportCSV every day at 02:00
sqlcmd -S .\atlas -E -i scripts\create-agent-job.sql
```

Both scripts use the server `.\atlas` and the catalog folder `FirstSSIS`. Open them to change these values.
