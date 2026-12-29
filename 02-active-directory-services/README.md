# 02 — Active Directory services (TP2)

TP2 extends the domain deployed in [TP1](../01-infrastructure/README.md). It focuses on centralized administration, additional network services, identity and access, and directory customization.

## Extended environment

| Machine | Internal IPv4 | Responsibilities |
| --- | --- | --- |
| AD1 | 192.168.17.65/24 | AD DS, DNS, global catalog, Schema Master |
| AD2 | 192.168.17.66/24 | AD DS, DNS, global catalog, MMC / administration |
| SRV-DNS | 192.168.17.67/24 | Server Core domain member, DNS, DHCP |

All three machines share the isolated `intnet` subnet and `dom17.local` domain. SRV-DNS is **not** an additional domain controller.

## 1. Domain integration and DNS

- Generalized the fresh cloned Server Core VM after encountering a duplicate-SID/domain-join issue; reconfigured its hostname and internal adapter before joining the existing domain.
- Verified membership with `Get-CimInstance Win32_ComputerSystem` and checked the two domain controllers with `Get-ADDomainController` and `repadmin`.
- Installed DNS on SRV-DNS and created a conditional forwarder for `dom17.local` targeting AD1 and AD2. No duplicate authoritative copy of the AD zone was created.

## 2. Centralized server access with Group Policy

Created a local lab account on SRV-DNS and linked a computer GPO to a dedicated member-server OU. The Group Policy Preferences action was **Update**, rather than replacing the entire Administrators group, to preserve existing members.

| Component | Lab configuration |
| --- | --- |
| Member-server OU | TP2-Servers-G17 |
| GPO | GPO-LocalAdmins-SRV-DNS-G17 |
| Local test account | SRV-DNS\tp2-admin17 |
| Standard domain account | tp2-user17 |

The local membership check confirmed that the account had joined Administrators and the existing domain and local administrative entries remained. Applied policy was also checked with `gpresult`.

![Local Administrators membership after GPO refresh](evidence/local-admins.png)

A standard-user MMC launch on AD2 failed with logon error 1385. Rather than relaxing DC logon rights, the lab compared network-credential access with administrative access. The ordinary user's MMC view did not expose the new-user menu in the selected container. This was an illustrative permission check, not an exhaustive LDAP authorization test.

## 3. DHCP service

The DHCP role was installed on the member server, authorized in AD and managed from AD2.

| Scope setting | Value |
| --- | --- |
| Subnet | 192.168.17.0/24 |
| Dynamic pool | 192.168.17.150–192.168.17.199 (50 addresses) |
| Lease duration | 8 days |
| DNS servers (006) | AD1 192.168.17.65, AD2 192.168.17.66 |
| DNS suffix (015) | dom17.local |
| Default gateway | Not supplied for the isolated network |

A temporary DHCP-enabled third NIC on SRV-DNS received 192.168.17.150. The server-side console recorded the lease. The third NIC was removed after testing and the infrastructure NIC retained its static address.

![DHCP lease for 192.168.17.150 in the management console](evidence/dhcp-lease.png)

**Limit:** this verifies the test scenario on the server itself, not end-to-end provisioning of an independent client. Static IP addressing was retained for infrastructure servers.

## 4. Active Directory schema extension

Added a lab-specific LDAP attribute, `allowed-application`, to the directory schema:
 
- Single-valued Unicode string.
- Associated with the `user` class as an optional attribute.
- Assigned the value `Monappli-17` to a test user using PowerShell.
- Queried AD1 and AD2 separately to confirm the same value was returned.

![Custom allowed-application attribute returned by AD1 and AD2](evidence/application-attribute.png)

During the change, replication failures blocked the initial schema operation. The team repaired the DNS-related replication issue before retrying. [Troubleshooting journal](troubleshooting.md)

The [guarded attribute-assignment script](../powershell/Set-LabUserApplication.ps1) operates only on an **existing** schema attribute. Schema creation and OID assignment are intentionally not automated or published.

## 5. Security and operational lessons

- Separate domain administration, local server administration and standard-user permissions.
- Apply Group Policy to the intended OU and preserve necessary existing group members.
- Delegate narrowly scoped rights for business needs instead of granting Domain Admin membership based on job title.
- Keep a dedicated administration workstation in a production design rather than using a domain controller as the usual console.
- Before a production schema extension: verify replication and role availability, test in a disposable forest, document attribute ownership and uniqueness, obtain approval and verify System State backups and recovery procedures. No fresh System State backup was taken before the TP2 schema change.

## Validation toolkit

Read-only PowerShell examples for AD health, DNS and DHCP are in [powershell/](../powershell/README.md). The screenshot evidence comes from the actual lab; it does not certify that the adapted scripts have been run.
