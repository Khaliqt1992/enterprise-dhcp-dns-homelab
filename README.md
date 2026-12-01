# Enterprise DHCP and DNS Infrastructure Homelab

## Project Overview

This project demonstrates the implementation and troubleshooting
of a routed network infrastructure using Windows Server 2025,
Cisco networking equipment, centralized DHCP and DNS services,
and remote infrastructure management.

The environment separates wireless infrastructure into a
dedicated IP subnet while maintaining connectivity with existing
network services.

The project emphasizes practical network administration,
service integration, systematic troubleshooting, and
configuration validation.

## Objectives

- Deploy centralized Windows Server DHCP services.
- Establish a dedicated wireless network subnet.
- Support DHCP communication across routed network boundaries.
- Configure centralized DNS resolution.
- Preserve Active Directory service discovery.
- Integrate network-wide DNS filtering.
- Enable remote infrastructure management.
- Diagnose routing conflicts and implement persistent routes.
- Document implementation and verification results.

## Technologies Used

| Technology | Purpose |
|---|---|
| Windows Server 2025 | Centralized DHCP and DNS |
| Active Directory Domain Services | Internal directory services |
| Cisco IOS | Routing and DHCP relay |
| Cisco Aironet 2802I | Wireless infrastructure |
| Cisco Mobility Express | Wireless controller management |
| Proxmox VE | Virtualization |
| AdGuard Home | DNS filtering |
| Tailscale | Remote network access |
| Netplan | Persistent network configuration |
| PowerShell | Windows administration and verification |

## Network Topology

![Network topology](diagrams/network-topology.png)


```mermaid
flowchart TD
    Internet["Internet"]
    Gateway["Existing Gateway: 10.0.0.1"]
    LAN["Existing LAN: 10.0.0.0/24"]
    Switch["Cisco Switching Infrastructure"]
    Router["Cisco Router: 10.0.0.225"]
    Proxmox["Proxmox VE"]
    DC["Windows Server 2025<br/>AD / DHCP / DNS<br/>10.0.0.74"]
    AG["AdGuard Home<br/>10.0.0.210"]
    TS["Tailscale Subnet Router"]
    Remote["Remote Administrator"]
    WLAN["Wireless Subnet: 192.168.10.0/24<br/>Gateway: 192.168.10.1"]
    AP["Cisco Aironet 2802I<br/>Mobility Express<br/>192.168.10.10"]
    Clients["Wireless Clients<br/>DHCP: 192.168.10.51-254"]

    Internet --- Gateway
    Gateway --- LAN
    LAN --- Switch
    LAN --- Router
    LAN --- Proxmox
    Proxmox --- DC
    Proxmox --- AG
    Router --- WLAN
    WLAN --- AP
    AP -.-> Clients

    Router -. DHCP Relay .-> DC
    DC -->|External DNS Forwarding| AG
    AG -->|Upstream DNS| Internet
    AG -. Static Route via Cisco Router .-> Router
    Remote --- TS
    TS --- AG

    classDef infrastructure fill:#164e63,color:#fff,stroke:#22d3ee
    classDef server fill:#312e81,color:#fff,stroke:#818cf8
    classDef wireless fill:#14532d,color:#fff,stroke:#4ade80

    class Gateway,Switch,Router,LAN infrastructure
    class Proxmox,DC,AG,TS server
    class WLAN,AP,Clients wireless
```

This diagram represents the logical network architecture.
Wireless client DHCP acquisition remains pending final testing.

## IP Addressing

| Device or network | Address |
|---|---|
| Existing LAN | 10.0.0.0/24 |
| Existing default gateway | 10.0.0.1 |
| Windows DHCP and DNS server | 10.0.0.74 |
| AdGuard and subnet routing host | 10.0.0.210 |
| Cisco router LAN interface | 10.0.0.225 |
| Wireless subnet | 192.168.10.0/24 |
| Wireless default gateway | 192.168.10.1 |
| Mobility Express controller | 192.168.10.10 |

## Windows DHCP Configuration

A centralized DHCP scope was configured on Windows Server
to support the dedicated wireless subnet.

| Setting | Configuration |
|---|---|
| Scope network | 192.168.10.0 |
| Subnet mask | 255.255.255.0 |
| Configured scope range | 192.168.10.1 - 192.168.10.254 |
| Excluded addresses | 192.168.10.1 - 192.168.10.50 |
| Dynamic allocation range | 192.168.10.51 - 192.168.10.254 |
| Dynamic address capacity | 204 addresses |
| Lease duration | 8 days |
| Option 003 - Router | 192.168.10.1 |
| Option 006 - DNS Servers | 10.0.0.74 |
| Option 015 - DNS Domain | tankard.local |
| Scope state | Active |

The exclusion range prevents DHCP from dynamically allocating
addresses intended for statically configured infrastructure.

The DNS option directs clients to Windows DNS rather than
directly to a public DNS resolver, preserving internal
Active Directory name resolution.

## Cisco Routing and DHCP Relay

The Cisco router connects the existing LAN to the dedicated
wireless subnet.

The LAN-facing router address is 10.0.0.225, and the wireless
subnet gateway is 192.168.10.1.

DHCP relay was configured to support communication between
clients on the wireless subnet and the centralized DHCP server.

DHCP broadcasts do not normally traverse routed boundaries.
A relay forwards DHCP requests to a server on another subnet.

The exact Cisco interface configuration is not reproduced here
because a complete running configuration was not captured in
the verified documentation.

## DNS Architecture

Windows DNS provides internal name resolution and forwards
external DNS requests to AdGuard Home.

```mermaid
flowchart TD
    Client["Network client"]
    WinDNS["Windows DNS: 10.0.0.74"]
    AD["Internal Active Directory DNS records"]
    AdGuard["AdGuard Home: 10.0.0.210"]
    Upstream["External DNS upstream"]

    Client --> WinDNS
    WinDNS -->|Internal queries| AD
    WinDNS -->|External queries| AdGuard
    AdGuard --> Upstream
```

Windows DNS forwarder configuration was verified as:

- Forwarder: 10.0.0.210
- Forwarding timeout: 3 seconds
- Root hint fallback: Disabled

External hostname resolution and Active Directory service
discovery were successfully tested.

AdGuard query-log verification remains pending. Successful
DNS resolution alone does not prove that an individual
request was forwarded rather than answered from cache.

## Wireless Infrastructure

A Cisco Aironet 2802I access point was converted to
Mobility Express operation.

The controller management address was configured as
192.168.10.10, with 192.168.10.1 as its gateway.

SSH and HTTPS management were established.

Final wireless client DHCP acquisition and internet access
testing remain pending.

## Network Troubleshooting

### Issue 1: External DNS Resolution

The Windows server initially experienced external DNS
resolution problems despite having IP connectivity.

DNS service status and forwarding configuration were examined.
IPv4 DNS forwarding restored external name resolution.

The final design uses AdGuard Home as the Windows DNS
forwarder while preserving internal Active Directory DNS.

### Issue 2: Overlapping Network Routes

The infrastructure host could not initially reach the
Mobility Express controller.

Route inspection identified an overlapping Docker network:

- Docker network: 192.168.0.0/20
- Physical wireless network: 192.168.10.0/24

The broader Docker network covered the destination address, causing traffic to follow an incorrect local route.

A more-specific route was configured:

| Destination | Next hop | Interface |
|---|---|---|
| 192.168.10.0/24 | 10.0.0.225 | ens18 |

The /24 route takes precedence over the overlapping /20
route through longest-prefix matching.

Connectivity to the controller was restored.

### Issue 3: Persistent Routing

The static route was saved in the host's Netplan configuration
to support persistence across system restarts.

Configuration generation completed without errors.

The existing default gateway and DNS settings were preserved.

Reboot persistence has not yet been tested.

## Connectivity Testing

### Cisco Router Connectivity

Remote ICMP testing to 10.0.0.225 returned:

- Packets transmitted: 4
- Packets received: 4
- Packet loss: 0%
- Average round-trip time: 28 ms

### Wireless Controller Connectivity

ICMP testing from the infrastructure host to 192.168.10.10
returned:

- Packets transmitted: 4
- Packets received: 4
- Packet loss: 0%
- Average round-trip time: 0.753 ms

### External DNS Verification

The following Windows command was executed:

```powershell
nslookup google.com 10.0.0.74
```

The Windows DNS server successfully returned IPv4 and IPv6
addresses for the requested hostname.

### Active Directory DNS Verification

```powershell
nslookup -type=SRV _ldap._tcp.dc._msdcs.tankard.local 10.0.0.74
```

The query returned the following service information:

| Field | Result |
|---|---|
| Domain controller | dc2025.tankard.local |
| IP address | 10.0.0.74 |
| LDAP port | 389 |
| Priority | 0 |
| Weight | 100 |

This verifies DNS-based domain controller discovery.
It does not independently verify LDAP authentication.

## Validation Summary

| Test | Status |
|---|---|
| Cisco router connectivity | Passed |
| Wireless controller connectivity | Passed |
| External DNS resolution | Passed |
| Active Directory SRV lookup | Passed |
| DHCP scope configuration | Configured |
| DHCP relay | Configured; reported working |
| Persistent route configuration | Saved and validated |
| AdGuard query-log verification | Pending |
| Wireless client DHCP acquisition | Pending |
| Reboot persistence | Pending |

## Skills Demonstrated

- Enterprise network infrastructure design
- IPv4 addressing and subnetting
- Windows Server administration
- DHCP scope management
- DHCP relay concepts
- DNS forwarding and troubleshooting
- Active Directory DNS service discovery
- Cisco router administration
- Wireless infrastructure management
- Static routing and longest-prefix matching
- Network connectivity troubleshooting
- Remote infrastructure management
- PowerShell administration
- Technical documentation

## Project Status

Core routing, DNS resolution, and remote management
connectivity have been established.

Remaining validation includes physical wireless client testing,
AdGuard query-log verification, and reboot persistence testing.

## Screenshot Evidence

### Cisco Router IP Configuration

Cisco router IP addressing supporting connectivity between network segments.

![Cisco Router IP Configuration](screenshots/01-cisco-router-ip-configuration.png)

### Cisco Switch Configuration

Switch IP configuration supporting infrastructure management.

![Cisco Switch Configuration](screenshots/02-cisco-switch-ip-configuration.png)

### DHCP Scope Creation

Creation of a centralized Windows Server DHCP scope for the dedicated wireless subnet.

![DHCP Scope Creation](screenshots/03-dhcp-scope-creation.png)

### DHCP Address Range

Configuration of the address allocation range for the 192.168.10.0/24 network.

![DHCP Address Range](screenshots/04-dhcp-address-range.png)

### DHCP Address Exclusions

Exclusion of infrastructure addresses from dynamic DHCP allocation.

![DHCP Address Exclusions](screenshots/05-dhcp-address-exclusions.png)

### DHCP Default Gateway

Configuration of DHCP Option 003 to provide clients with their default gateway.

![DHCP Default Gateway](screenshots/06-dhcp-default-gateway.png)

### Static Route Configuration

Route configuration supporting communication between separate IP networks.

![Static Route Configuration](screenshots/07-static-route-configuration.png)

### Router Routing Table

Inspection of routing information to evaluate network reachability.

![Router Routing Table](screenshots/08-router-routing-table.png)

### Wireless Access Point Configuration

Configuration of Cisco wireless infrastructure for the dedicated wireless network.

![Wireless Access Point Configuration](screenshots/09-wireless-ap-configuration.png)


## Documentation

- [Implementation details](documentation/implementation.md)
- [Troubleshooting methodology](documentation/troubleshooting.md)
- [Validation results](documentation/validation.md)
- [PowerShell verification script](scripts/Test-Network.ps1)


