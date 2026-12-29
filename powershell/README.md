# PowerShell lab toolkit

Run these examples only in an authorized Windows lab. They were adapted from the coursework reports for reuse and review; no post-publication execution against Windows Server or the original VMs has been performed.

## Prerequisites

- Windows PowerShell with the appropriate RSAT modules and native tools (`ActiveDirectory`, `DhcpServer`, `repadmin.exe`).
- Internal network connectivity, correct DNS resolution and an account with the necessary rights.
- Adjust names and addresses for your own isolated lab. No passwords or embedded credentials are used.

| Script | Purpose | Effect |
| --- | --- | --- |
| [Test-LabDns.ps1](Test-LabDns.ps1) | Query each DC's DNS directly for A, PTR and LDAP SRV records | Read-only |
| [Get-LabAdHealth.ps1](Get-LabAdHealth.ps1) | List DCs, Schema Master and replication diagnostics | Read-only |
| [Get-LabDhcpEvidence.ps1](Get-LabDhcpEvidence.ps1) | Inspect authorized servers, scope, options and leases | Read-only |
| [Set-LabUserApplication.ps1](Set-LabUserApplication.ps1) | Verify and set an existing custom attribute on one explicitly named lab user | Write; supports WhatIf and confirmation |

## Read-only checks

```powershell
.\Test-LabDns.ps1
.\Get-LabAdHealth.ps1
.\Get-LabDhcpEvidence.ps1
```

The DNS script compares the expected single internal A and PTR records and checks that both controllers are listed as LDAP SRV targets. The AD and DHCP scripts print diagnostic output for human inspection; they do not automatically certify service health.

## Optional user attribute assignment

The final script requires the schema attribute `allowed-application` to exist and be usable on the user class. It does **not** create or extend the schema. Start with a dry run:

```powershell
.\Set-LabUserApplication.ps1 -Server AD1.dom17.local -Identity tp2-user17 -Value Monappli-17 -WhatIf
```

After reviewing and authorizing the change in your disposable lab, run with `-Confirm` instead of `-WhatIf`.

To verify replication, query the second DC independently (allow replication time):

```powershell
Get-ADUser -Server AD2.dom17.local -Identity tp2-user17 -Properties 'allowed-application' |
    Select-Object SamAccountName, 'allowed-application'
```

The scripts do not configure firewall, weaken access controls, perform intrusive scans or modify schema. Use the stage documentation for context and limitations.
