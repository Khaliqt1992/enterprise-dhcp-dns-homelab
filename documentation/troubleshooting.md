# Network Troubleshooting

## Troubleshooting Methodology

1. Establish the scope of the connectivity problem.
2. Verify IP addressing and gateway configuration.
3. Test destination reachability.
4. Inspect routing decisions.
5. Verify DNS independently of IP connectivity.
6. Make targeted configuration changes.
7. Repeat the relevant connectivity tests.
8. Document the result and remaining risks.

## DNS Resolution Failure

### Symptom

External hostname resolution failed on Windows Server
despite working IP connectivity.

### Investigation

DNS role installation, service status and forwarders
were inspected.

### Resolution

Working IPv4 DNS forwarders restored external resolution.
The final architecture forwards external queries to
AdGuard Home.

### Verification

External DNS queries and Active Directory SRV queries
returned successful results.

## Overlapping Network Address Ranges

### Symptom

The infrastructure host could not reach the wireless
controller at 192.168.10.10.

### Root Cause

A Docker network covering 192.168.0.0/20 overlapped the
physical wireless subnet 192.168.10.0/24.

The destination was incorrectly associated with the
local Docker network.

### Resolution

A more-specific 192.168.10.0/24 route was configured
through the Cisco router at 10.0.0.225.

### Verification

The selected route used the correct next hop.
Four ICMP requests succeeded with zero packet loss.

### Long-Term Consideration

Docker address pools should eventually be planned to
avoid overlap with physical infrastructure networks.

The more-specific route resolves the immediate routing
problem but does not eliminate the overlapping allocation.

## Remote Management Risk

Network changes were performed remotely.

Configuration validation was completed without rebooting
the infrastructure host.

Reboot testing should occur when local recovery access
is available.
