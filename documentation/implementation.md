# Infrastructure Implementation

## Implementation Summary

The environment uses centralized Windows DHCP and DNS
services with a dedicated Cisco-routed wireless subnet.

## DHCP Administration

The Windows DHCP scope was configured for 192.168.10.0/24.
Addresses 192.168.10.1 through 192.168.10.50 were excluded
from dynamic allocation.

The scope provides the following client settings:

- Gateway: 192.168.10.1
- DNS server: 10.0.0.74
- DNS domain: tankard.local
- Lease duration: 8 days

The scope was activated.

## DHCP Inspection Commands

The following commands inspect the current configuration.
They require the Windows DHCP Server PowerShell module.

```powershell
Get-DhcpServerv4Scope

Get-DhcpServerv4ExclusionRange -ScopeId 192.168.10.0

Get-DhcpServerv4OptionValue -ScopeId 192.168.10.0

Get-DhcpServerv4Lease -ScopeId 192.168.10.0
```

## DNS Administration

The Windows DNS server maintains internal domain records
and forwards external queries to AdGuard Home.

The following commands inspect DNS configuration:

```powershell
Get-Service DNS

Get-DnsServerForwarder

Get-DnsServerZone
```

The configured forwarder is 10.0.0.210.
Root hint fallback is disabled.

This design creates a dependency on AdGuard for uncached
external DNS resolution. Internal authoritative DNS records
remain hosted by Windows DNS.

## Cisco Infrastructure

The Cisco router provides routed connectivity between the
existing LAN and the wireless subnet.

DHCP relay supports centralized address allocation across
the routed boundary.

Mobility Express provides wireless controller management
at 192.168.10.10.

## Persistent Routing

The infrastructure host contains a saved route for
192.168.10.0/24 through 10.0.0.225.

The configuration was validated without errors.

Reboot persistence remains unverified.
