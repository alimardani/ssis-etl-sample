<#
.SYNOPSIS
    Deploys the built FirstSample.ispac to the SSIS catalog (SSISDB).

.DESCRIPTION
    Build the project in Visual Studio first so the .ispac exists.
    The catalog folder is created if it is missing. Deploying again adds a
    new version of the project; the catalog keeps the earlier versions.

.EXAMPLE
    .\scripts\deploy.ps1

.EXAMPLE
    .\scripts\deploy.ps1 -ServerName "MyServer" -FolderName "Samples"
#>
[CmdletBinding()]
param(
    [string]$ServerName  = '.\atlas',
    [string]$FolderName  = 'FirstSSIS',
    [string]$ProjectName = 'FirstSample',
    [string]$IspacPath   = (Join-Path $PSScriptRoot '..\src\FirstSample\bin\Development\FirstSample.ispac')
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $IspacPath)) {
    throw "Cannot find '$IspacPath'. Build the project first."
}
$ispacBytes = [System.IO.File]::ReadAllBytes((Resolve-Path $IspacPath))

$connection = New-Object System.Data.SqlClient.SqlConnection(
    "Data Source=$ServerName;Initial Catalog=SSISDB;Integrated Security=SSPI;")
$connection.Open()
try {
    # Create the catalog folder if it does not exist yet
    $command = $connection.CreateCommand()
    $command.CommandText = @'
IF NOT EXISTS (SELECT 1 FROM catalog.folders WHERE name = @folder)
    EXEC catalog.create_folder @folder_name = @folder;
'@
    [void]$command.Parameters.AddWithValue('@folder', $FolderName)
    [void]$command.ExecuteNonQuery()

    # Deploy the project
    $command = $connection.CreateCommand()
    $command.CommandType = [System.Data.CommandType]::StoredProcedure
    $command.CommandText = 'catalog.deploy_project'
    $command.CommandTimeout = 300
    [void]$command.Parameters.AddWithValue('@folder_name', $FolderName)
    [void]$command.Parameters.AddWithValue('@project_name', $ProjectName)
    $stream = $command.Parameters.Add('@project_stream', [System.Data.SqlDbType]::VarBinary, -1)
    $stream.Value = $ispacBytes
    $operation = $command.Parameters.Add('@operation_id', [System.Data.SqlDbType]::BigInt)
    $operation.Direction = [System.Data.ParameterDirection]::Output
    [void]$command.ExecuteNonQuery()

    Write-Host "Deployed $ProjectName to /SSISDB/$FolderName/$ProjectName on $ServerName."
}
finally {
    $connection.Dispose()
}
