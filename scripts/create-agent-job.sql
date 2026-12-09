/*
  Creates a SQL Server Agent job that runs ImportCSV.dtsx from the SSIS
  catalog every day at 02:00.

  Before running:
    1. Deploy the project (scripts\deploy.ps1).
    2. Make sure the SQL Server Agent service account can read the Data
       folder and write to the Processed folder.

  Safe to run more than once: an existing job with the same name is replaced.

    sqlcmd -S .\atlas -E -i scripts\create-agent-job.sql
*/
USE msdb;
GO
SET NOCOUNT ON;

DECLARE @JobName     sysname       = N'FirstSample - ImportCSV';
DECLARE @PackagePath nvarchar(400) = N'\SSISDB\FirstSSIS\FirstSample\ImportCSV.dtsx';
DECLARE @StartTime   int           = 020000;   -- HHMMSS

DECLARE @Command nvarchar(max) =
      N'/ISSERVER "\"' + @PackagePath + N'\"" '
    + N'/SERVER "\"' + @@SERVERNAME + N'\"" '
    + N'/Par "\"$ServerOption::LOGGING_LEVEL(Int16)\"";1 '
    + N'/Par "\"$ServerOption::SYNCHRONIZED(Boolean)\"";True '
    + N'/CALLERINFO SQLAGENT /REPORTING E';

IF EXISTS (SELECT 1 FROM dbo.sysjobs WHERE name = @JobName)
    EXEC dbo.sp_delete_job @job_name = @JobName;

BEGIN TRANSACTION;
BEGIN TRY
    EXEC dbo.sp_add_job
        @job_name    = @JobName,
        @description = N'Imports the CSV files in the Data folder into dbo.ImportProducts.';

    EXEC dbo.sp_add_jobstep
        @job_name  = @JobName,
        @step_name = N'Run ImportCSV.dtsx',
        @subsystem = N'SSIS',
        @command   = @Command;

    EXEC dbo.sp_add_jobschedule
        @job_name          = @JobName,
        @name              = N'Daily',
        @freq_type         = 4,          -- daily
        @freq_interval     = 1,          -- every 1 day
        @active_start_time = @StartTime;

    EXEC dbo.sp_add_jobserver @job_name = @JobName;   -- run on this server

    COMMIT TRANSACTION;
    PRINT 'Created job "' + @JobName + '".';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
