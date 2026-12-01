# Read-only network verification
# Windows PowerShell 5.1 compatible

param(
    [string]$Router = "10.0.0.225",
    [string]$DnsServer = "10.0.0.74",
    [string]$Controller = "192.168.10.10",
    [string]$Domain = "tankard.local"
)

$Targets = @(
    @{ Name = "Cisco Router"; Address = $Router }
    @{ Name = "Windows DNS"; Address = $DnsServer }
    @{ Name = "Wireless Controller"; Address = $Controller }
)

Write-Host "NETWORK CONNECTIVITY" -ForegroundColor Cyan

foreach ($Target in $Targets) {

    $Reachable = Test-Connection `
        -ComputerName $Target.Address `
        -Count 2 `
        -Quiet `
        -ErrorAction SilentlyContinue

    [PSCustomObject]@{
        Device = $Target.Name
        Address = $Target.Address
        ICMPReachable = $Reachable
    }
}

Write-Host ""
Write-Host "EXTERNAL DNS" -ForegroundColor Cyan

try {
    Resolve-DnsName `
        -Name "google.com" `
        -Server $DnsServer `
        -DnsOnly `
        -ErrorAction Stop
}
catch {
    Write-Warning "External DNS lookup failed: $_"
}

Write-Host ""
Write-Host "ACTIVE DIRECTORY DNS" -ForegroundColor Cyan

try {
    Resolve-DnsName `
        -Name "_ldap._tcp.dc._msdcs.$Domain" `
        -Type SRV `
        -Server $DnsServer `
        -DnsOnly `
        -ErrorAction Stop
}
catch {
    Write-Warning "Active Directory SRV lookup failed: $_"
}

Write-Host ""
Write-Host "CONTROLLER HTTPS" -ForegroundColor Cyan

Test-NetConnection `
    -ComputerName $Controller `
    -Port 443 `
    -InformationLevel Detailed

Write-Host ""
Write-Host "Verification complete."
Write-Host "An ICMP failure alone does not establish a service outage."
