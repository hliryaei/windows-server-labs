# Network architecture and addressing

## Conceptual enterprise design

The planning component of TP1 considered about 30 workstations, 20 users (including two administrators) and separate network zones for users, servers, public-facing services and network administration. It was not a deployed multi-VLAN network.

```mermaid
flowchart TD
    Internet --> FW["Edge router / firewall"]
    FW --> CORE["Core L3 switch<br/>Inter-VLAN routing"]
    CORE --> U["Access switch<br/>VLAN 10 · Users"]
    CORE --> S["Access switch<br/>VLAN 20 · Internal servers"]
    CORE --> D["Access switch<br/>VLAN 30 · DMZ"]
    CORE --> M["Access switch<br/>VLAN 40 · Management"]
```

| VLAN | Purpose | IPv4 subnet | Planned gateway |
| --- | --- | --- | --- |
| 10 | User workstations | 192.168.17.0/26 | 192.168.17.1 |
| 20 | Internal infrastructure | 192.168.17.64/27 | 192.168.17.94 |
| 30 | DMZ | 192.168.17.96/28 | 192.168.17.97 |
| 40 | Administration | 192.168.17.112/28 | 192.168.17.113 |

Planned services: AD1 (.65), AD2 (.66), file storage (.67), DNS (.68), DHCP (.69), web (.98) and VPN (.99). Management stations were proposed at .114 and .115.

The design includes VLAN trunks, inter-VLAN routing, DHCP relay where appropriate and ACLs for separation. A single core switch and edge device remain potential single points of failure; additional resilience and ACL validation would be needed before implementation.

## Actual virtual lab

The exercises intentionally use a simpler flat network. This is distinct from the enterprise proposal above.

```mermaid
flowchart LR
    Host["Mac / host workstation"] -->|"127.0.0.1:33389 → 3389"| AD2
    subgraph Internal["VirtualBox intnet · 192.168.17.0/24"]
        AD1["AD1 · 192.168.17.65<br/>Server Core"]
        AD2["AD2 · 192.168.17.66<br/>Desktop Experience"]
        AD1 <-->|"AD DS / DNS / replication"| AD2
    end
    AD1 --- NAT1["Separate NAT adapter"]
    AD2 --- NAT2["Separate NAT adapter"]
```

| Setting | Value |
| --- | --- |
| Internal network | 192.168.17.0/24 |
| Internal gateway | None |
| AD DNS domain | dom17.local |
| AD1 / AD2 | 192.168.17.65 / 192.168.17.66 |
| Remote PowerShell | TCP 5985 within the lab |
| RDP access | Localhost host forwarding, not public exposure |

TP2 reuses .67 for the actual DNS/DHCP member server (not the file server from the theoretical plan). Both controllers remain DNS servers for the AD domain.
