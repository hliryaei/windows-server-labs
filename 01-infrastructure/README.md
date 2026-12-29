# 01 — Domain infrastructure (TP1)

## Objective

Design a small enterprise network, build the foundational Windows domain in a virtual laboratory, and validate remote management, DNS and directory replication.

[Architecture and IP plan](architecture.md) · [Troubleshooting](troubleshooting.md)

## Environment

| VM | Edition | Internal IPv4 | Role |
| --- | --- | --- | --- |
| AD1 (SRV25) | Windows Server 2025 Core | 192.168.17.65/24 | AD DS, DNS |
| AD2 (SRV25-UI) | Windows Server 2025 Desktop Experience | 192.168.17.66/24 | Additional domain controller, DNS, global catalog and administration |

- VirtualBox 7.2; isolated internal network `intnet`.
- Separate NAT network adapters for external access; no default gateway on the internal adapters.
- Lab domain: `dom17.local`; reverse lookup zone: `17.168.192.in-addr.arpa`.
- IPv6 was disabled as part of this specific TP configuration, not as a general production recommendation.

## Deployment and validation

1. Configured VM interfaces, stable internal addresses and connectivity. Preserved firewall controls and used RDP on the GUI VM through a localhost port forward (33389 → 3389).
2. Verified WinRM access to AD1 from AD2, then used PowerShell remoting to administer the Server Core VM.
3. Installed AD DS and DNS on AD1 and established the domain. Joined AD2 to the domain and promoted it as an additional controller.
4. Checked DNS forward and reverse resolution and AD service-discovery records; corrected unintended NAT address registration.
5. Diagnosed initial directory replication issues, checked connectivity and DNS, investigated time synchronization, and verified the final replication status.

## Verification commands

Representative read-only checks from the report, executed on the appropriate lab machine:

```powershell
Test-NetConnection 192.168.17.65 -Port 5985

Resolve-DnsName ad1.dom17.local -Type A -Server 192.168.17.65 -DnsOnly -NoHostsFile
Resolve-DnsName 65.17.168.192.in-addr.arpa -Type PTR -Server 192.168.17.65 -DnsOnly -NoHostsFile
Resolve-DnsName _ldap._tcp.dc._msdcs.dom17.local -Type SRV -Server 192.168.17.65 -DnsOnly -NoHostsFile

Get-ADDomainController -Filter *
repadmin /replsummary
repadmin /showrepl AD1
repadmin /showrepl AD2
w32tm /query /status
```

For parameterized examples, see the [PowerShell toolkit](../powershell/README.md).

## Observed results

### Remote administration

AD2 reached TCP 5985 on AD1 over the internal network; PowerShell remoting was also exercised in the lab. TCP success alone does not establish authentication or authorization.

![WinRM TCP 5985 connection check from AD2 to AD1](evidence/winrm-tcp.png)

### Domain controller replication

The final summary recorded zero failures out of five for both controllers as sources and destinations. The maximum delta for one pair was approximately 3 h 49 min, so this is a point-in-time check, not a guarantee of lasting replication health.

![TP1 repadmin replication summary after troubleshooting](evidence/replication-summary.png)

Direct DNS queries and AD discovery checks are described in the report. The resulting two-controller domain is the starting point for [TP2](../02-active-directory-services/README.md).
