#Requires -Version 5.1
#Requires -Modules ActiveDirectory
[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()][string]$Server = 'AD1.dom17.local',
    [ValidateNotNullOrEmpty()][string[]]$Controllers = @('AD1.dom17.local', 'AD2.dom17.local')
)

$ErrorActionPreference = 'Stop'
Write-Host 'Domain controllers' -ForegroundColor Cyan
Get-ADDomainController -Filter * -Server $Server |
    Select-Object HostName, IPv4Address, IsGlobalCatalog, Site

Write-Host 'Forest FSMO role holders' -ForegroundColor Cyan
Get-ADForest -Server $Server | Select-Object RootDomain, SchemaMaster, DomainNamingMaster

Write-Host 'Replication summary (inspect failure counts and deltas)' -ForegroundColor Cyan
& repadmin.exe /replsummary
if ($LASTEXITCODE -ne 0) { Write-Warning "repadmin exited with code $LASTEXITCODE" }

foreach ($controller in $Controllers) {
    Write-Host "Replication partners: $controller" -ForegroundColor Cyan
    & repadmin.exe /showrepl $controller
    if ($LASTEXITCODE -ne 0) { Write-Warning "repadmin exited with code $LASTEXITCODE" }
}
