#Requires -Version 5.1
#Requires -Modules DhcpServer
[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()][string]$Server = 'SRV-DNS.dom17.local',
    [ipaddress]$Scope = '192.168.17.0'
)

$ErrorActionPreference = 'Stop'
Write-Host 'AD-authorized DHCP servers' -ForegroundColor Cyan
Get-DhcpServerInDC | Select-Object DnsName, IPAddress

Write-Host 'IPv4 scope' -ForegroundColor Cyan
Get-DhcpServerv4Scope -ComputerName $Server -ScopeId $Scope |
    Select-Object ScopeId, Name, State, StartRange, EndRange, SubnetMask, LeaseDuration

Write-Host 'Configured scope options' -ForegroundColor Cyan
Get-DhcpServerv4OptionValue -ComputerName $Server -ScopeId $Scope |
    Select-Object OptionId, Name, Value

Write-Host 'IPv4 leases (client hardware identifiers omitted)' -ForegroundColor Cyan
Get-DhcpServerv4Lease -ComputerName $Server -ScopeId $Scope |
    Select-Object IPAddress, HostName, AddressState, LeaseExpiryTime
