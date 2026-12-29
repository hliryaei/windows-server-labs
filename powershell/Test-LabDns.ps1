#Requires -Version 5.1
[CmdletBinding()]
param(
    [ValidateNotNullOrEmpty()][string]$Domain = 'dom17.local',
    [ValidateNotNullOrEmpty()][string]$Dc1Name = 'ad1',
    [ValidateNotNullOrEmpty()][string]$Dc2Name = 'ad2',
    [ipaddress]$Dc1Address = '192.168.17.65',
    [ipaddress]$Dc2Address = '192.168.17.66'
)

$ErrorActionPreference = 'Stop'
if ($Dc1Address.AddressFamily -ne 'InterNetwork' -or
    $Dc2Address.AddressFamily -ne 'InterNetwork') {
    throw 'This IPv4 lab check requires two IPv4 addresses.'
}

$controllers = @(
    @{ Name = "$Dc1Name.$Domain"; IP = $Dc1Address.IPAddressToString }
    @{ Name = "$Dc2Name.$Domain"; IP = $Dc2Address.IPAddressToString }
)

foreach ($dns in $controllers) {
    foreach ($dc in $controllers) {
        $ipParts = $dc.IP.Split('.')
        [array]::Reverse($ipParts)
        $reverse = ($ipParts -join '.') + '.in-addr.arpa'

        try {
            $answers = @(Resolve-DnsName -Name $dc.Name -Type A -Server $dns.IP -DnsOnly -NoHostsFile |
                Where-Object Type -eq 'A' | Select-Object -ExpandProperty IPAddress -Unique)
            [pscustomobject]@{
                DnsServer = $dns.IP; Type = 'A'; Query = $dc.Name
                Expected = $dc.IP; Actual = $answers -join ', '
                Passed = ($answers.Count -eq 1 -and $answers[0] -eq $dc.IP)
            }
        } catch {
            [pscustomobject]@{ DnsServer = $dns.IP; Type = 'A'; Query = $dc.Name
                Expected = $dc.IP; Actual = $_.Exception.Message; Passed = $false }
        }

        try {
            $answers = @(Resolve-DnsName -Name $reverse -Type PTR -Server $dns.IP -DnsOnly -NoHostsFile |
                Where-Object Type -eq 'PTR' | ForEach-Object { $_.NameHost.TrimEnd('.') } |
                Select-Object -Unique)
            [pscustomobject]@{
                DnsServer = $dns.IP; Type = 'PTR'; Query = $reverse
                Expected = $dc.Name; Actual = $answers -join ', '
                Passed = ($answers.Count -eq 1 -and $answers[0] -eq $dc.Name)
            }
        } catch {
            [pscustomobject]@{ DnsServer = $dns.IP; Type = 'PTR'; Query = $reverse
                Expected = $dc.Name; Actual = $_.Exception.Message; Passed = $false }
        }
    }

    $query = "_ldap._tcp.dc._msdcs.$Domain"
    $expected = @($controllers | ForEach-Object { $_.Name })
    try {
        $targets = @(Resolve-DnsName -Name $query -Type SRV -Server $dns.IP -DnsOnly -NoHostsFile |
            Where-Object { $_.Type -eq 'SRV' -and $_.Port -eq 389 } |
            ForEach-Object { $_.NameTarget.TrimEnd('.') } | Select-Object -Unique)
        $missing = @($expected | Where-Object { $_ -notin $targets })
        [pscustomobject]@{ DnsServer = $dns.IP; Type = 'SRV'; Query = $query
            Expected = $expected -join ', '; Actual = $targets -join ', '
            Passed = ($missing.Count -eq 0) }
    } catch {
        [pscustomobject]@{ DnsServer = $dns.IP; Type = 'SRV'; Query = $query
            Expected = $expected -join ', '; Actual = $_.Exception.Message; Passed = $false }
    }
}
