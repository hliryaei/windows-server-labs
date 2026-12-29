#Requires -Version 5.1
#Requires -Modules ActiveDirectory
[CmdletBinding(SupportsShouldProcess = $true, ConfirmImpact = 'High')]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Server,
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Identity,
    [Parameter(Mandatory)][ValidatePattern('^Monappli-[0-9]+$')][string]$Value
)

$ErrorActionPreference = 'Stop'
$attribute = 'allowed-application'
$schema = (Get-ADRootDSE -Server $Server).schemaNamingContext
$definition = Get-ADObject -Server $Server -SearchBase $schema     -LDAPFilter '(&(objectClass=attributeSchema)(lDAPDisplayName=allowed-application))'     -Properties isSingleValued, attributeSyntax

if (-not $definition) {
    throw "Required schema attribute '$attribute' does not exist. No schema change will be attempted."
}
if (-not $definition.isSingleValued -or $definition.attributeSyntax -ne '2.5.5.12') {
    throw "Unexpected schema definition for '$attribute'."
}

$user = Get-ADUser -Identity $Identity -Server $Server -Properties $attribute
if ($PSCmdlet.ShouldProcess("$($user.DistinguishedName) on $Server", "Set $attribute to $Value")) {
    Set-ADUser -Identity $user.DistinguishedName -Server $Server         -Replace @{ 'allowed-application' = $Value } -Confirm:$false

    $updated = Get-ADUser -Identity $user.DistinguishedName -Server $Server -Properties $attribute
    [pscustomobject]@{
        Server = $Server
        User = $updated.SamAccountName
        Attribute = $attribute
        Value = $updated.'allowed-application'
        Passed = ($updated.'allowed-application' -eq $Value)
    }
}
