# Validation Results

## Recorded Results

| Test | Observed result |
|---|---|
| Router ICMP | 4/4 replies, 0% loss |
| Router average latency | 28 ms |
| Controller ICMP | 4/4 replies, 0% loss |
| Controller average latency | 0.753 ms |
| External DNS | Successful resolution |
| AD SRV record | Domain controller discovered |
| LDAP SRV port | 389 |
| Persistent route configuration | Saved |
| Configuration generation | No reported errors |

## Pending Tests

### Wireless DHCP

Connect a wireless client and verify:

- Address between 192.168.10.51 and 192.168.10.254.
- Subnet mask 255.255.255.0.
- Gateway 192.168.10.1.
- DNS server 10.0.0.74.
- Successful internal and external connectivity.

### AdGuard Forwarding

Generate an uncached external DNS request through Windows DNS.

Inspect the AdGuard query log for the corresponding request
from 10.0.0.74.

### Route Persistence

When local recovery access is available, perform a controlled
restart and verify that the configured route remains present.

### DHCP Lease Verification

Inspect the Windows DHCP lease table after connecting a
wireless client and confirm successful lease allocation.

These tests have not been marked as passed because final
verification evidence has not yet been collected.
