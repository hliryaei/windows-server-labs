# Windows Server Infrastructure Labs

A two-stage hands-on university laboratory project in **Windows Server 2025, Active Directory and enterprise network services**. The second lab extends the working domain from the first lab rather than starting from scratch.

**Context:** STRI engineering curriculum (Networks & Telecommunications), 2026–2027 · Collaborative academic laboratory work documented by Hossein Liryaei.

## Architecture implemented

```mermaid
flowchart LR
    H["Host / VirtualBox"] -->|"RDP via localhost"| AD2
    subgraph LAN["Isolated lab LAN · 192.168.17.0/24"]
        AD1["AD1 · .65<br/>Server Core · AD DS / DNS<br/>Schema Master"]
        AD2["AD2 · .66<br/>Desktop Experience · AD DS / DNS<br/>Admin consoles"]
        DNS["SRV-DNS · .67<br/>Server Core · Domain member<br/>DNS / DHCP"]
        AD1 <-->|"AD replication"| AD2
        DNS -->|"Conditional DNS forwarding"| AD1
        DNS -->|"Conditional DNS forwarding"| AD2
    end
    AD2 -->|"PowerShell remoting"| AD1
    AD2 -->|"Remote administration"| DNS
```

TP1 deployed **AD1 and AD2**. TP2 added **SRV-DNS**, retaining the same isolated domain and IP plan.

## Project stages

| Stage | Implementation | Results |
| --- | --- | --- |
| [01 — Domain infrastructure](01-infrastructure/README.md) | VirtualBox networking, remote administration, AD DS and DNS, two domain controllers | WinRM connectivity, A/PTR/SRV resolution, replication checks |
| [02 — Active Directory services](02-active-directory-services/README.md) | Domain-member server, DNS conditional forwarding, DHCP, Group Policy, local accounts, custom AD attribute | DHCP lease, GPO membership, replicated custom attribute |
| [PowerShell toolkit](powershell/README.md) | Adapted validation and administration scripts | DNS, directory and DHCP checks; guarded user-attribute update |

## Skills demonstrated

- **Networking:** IPv4 addressing, subnetting and conceptual VLAN design, separate virtual networks, DNS forward/reverse lookups and DHCP.
- **Systems administration:** Windows Server Core and Desktop Experience, VirtualBox, remote management with PowerShell and MMC.
- **Identity and access:** AD DS, global catalogs, domain join, Group Policy, local vs domain permissions, FSMO roles and schema concepts.
- **Troubleshooting:** Diagnosed accidental NAT DNS registration, clock skew, a cloned-VM identity issue and DNS-dependent AD replication failures.

## Evidence from the labs

| Verification | Observed outcome |
| --- | --- |
| [WinRM TCP connectivity](01-infrastructure/evidence/winrm-tcp.png) | TCP 5985 reachable from AD2 to AD1 |
| [TP1 replication summary](01-infrastructure/evidence/replication-summary.png) | Zero reported failures at the final captured check; replication interval still worth monitoring |
| [GPO-applied local group](02-active-directory-services/evidence/local-admins.png) | Local lab account added alongside existing administrator accounts |
| [DHCP server lease](02-active-directory-services/evidence/dhcp-lease.png) | Address .150 leased to a temporary NIC on the DHCP server |
| [Custom AD attribute](02-active-directory-services/evidence/application-attribute.png) | The same value returned by independent queries to AD1 and AD2 |

See the individual stage documents for methods, troubleshooting and qualification of the evidence. The diagrams and reusable scripts were adapted for this portfolio; screenshots are original excerpts of the submitted lab reports, not simulated output.

## Scope and limitations

All results describe an isolated academic environment, not production experience. The enterprise VLAN design is a planning exercise; the operational lab uses one internal subnet. DHCP was validated on a temporary extra NIC rather than an independent workstation. AD2 also served as an administration workstation. The schema operation was performed in the lab without a fresh System State backup; a production change would require backup, recovery planning and formal approval.

The coursework prompts, raw reports, credentials, personal information about collaborators and VM exports are not included. Scripts in this repository are lab-oriented examples derived from the reports; they have not been independently executed against the original VMs after publication.

---

**FR —** Projet de travaux pratiques en deux étapes : déploiement d'une infrastructure Windows Server 2025 avec Active Directory, DNS, puis ajout des services DHCP, GPO et extension du schéma AD. Les résultats et les limites expérimentales sont documentés à partir des comptes rendus de TP.
