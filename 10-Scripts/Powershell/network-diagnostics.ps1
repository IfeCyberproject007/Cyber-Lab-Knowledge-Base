<#
.SYNOPSIS
    Collects Windows network configuration and connectivity information.

.DESCRIPTION
    Performs a basic network diagnostic check including:
    - Network adapter status
    - IP configuration
    - DNS configuration
    - Default routes
    - Active TCP connections
    - Listening TCP ports
    - UDP endpoints
    - Connectivity tests
    - DNS resolution

.NOTES
    Intended for defensive administration and troubleshooting.
#>

Write-Host "========================================"
Write-Host " Windows Network Diagnostics"
Write-Host "========================================"
Write-Host ""

Write-Host "---- Computer Information ----"

[PSCustomObject]@{
    ComputerName = $env:COMPUTERNAME
    User         = $env:USERNAME
    Time         = Get-Date
} | Format-List

Write-Host ""
Write-Host "---- Network Adapters ----"

Get-NetAdapter |
Select-Object Name,
              InterfaceDescription,
              Status,
              LinkSpeed,
              MacAddress |
Format-Table -AutoSize

Write-Host ""
Write-Host "---- IP Configuration ----"

Get-NetIPConfiguration |
Select-Object InterfaceAlias,
              IPv4Address,
              IPv4DefaultGateway,
              DNSServer |
Format-List

Write-Host ""
Write-Host "---- IPv4 Addresses ----"

Get-NetIPAddress -AddressFamily IPv4 |
Where-Object {
    $_.IPAddress -notlike "169.254*"
} |
Select-Object InterfaceAlias,
              IPAddress,
              PrefixLength,
              AddressState |
Format-Table -AutoSize

Write-Host ""
Write-Host "---- Default Route ----"

Get-NetRoute `
    -AddressFamily IPv4 `
    -DestinationPrefix "0.0.0.0/0" `
    -ErrorAction SilentlyContinue |
Select-Object InterfaceAlias,
              NextHop,
              RouteMetric |
Format-Table -AutoSize

Write-Host ""
Write-Host "---- DNS Configuration ----"

Get-DnsClientServerAddress -AddressFamily IPv4 |
Where-Object {
    $_.ServerAddresses.Count -gt 0
} |
Select-Object InterfaceAlias,
              ServerAddresses |
Format-Table -AutoSize

Write-Host ""
Write-Host "---- Active TCP Connections ----"

Get-NetTCPConnection -State Established `
    -ErrorAction SilentlyContinue |
Select-Object LocalAddress,
              LocalPort,
              RemoteAddress,
              RemotePort,
              OwningProcess |
Sort-Object RemoteAddress |
Format-Table -AutoSize

Write-Host ""
Write-Host "---- Listening TCP Ports ----"

Get-NetTCPConnection -State Listen `
    -ErrorAction SilentlyContinue |
Select-Object LocalAddress,
              LocalPort,
              OwningProcess |
Sort-Object LocalPort |
Format-Table -AutoSize

Write-Host ""
Write-Host "---- UDP Endpoints ----"

Get-NetUDPEndpoint -ErrorAction SilentlyContinue |
Select-Object LocalAddress,
              LocalPort,
              OwningProcess |
Sort-Object LocalPort |
Format-Table -AutoSize

Write-Host ""
Write-Host "---- Connectivity Tests ----"

$Gateway = (
    Get-NetRoute `
        -AddressFamily IPv4 `
        -DestinationPrefix "0.0.0.0/0" `
        -ErrorAction SilentlyContinue |
    Sort-Object RouteMetric |
    Select-Object -First 1
).NextHop

if ($Gateway) {

    Write-Host "Testing default gateway: $Gateway"

    Test-Connection `
        -ComputerName $Gateway `
        -Count 2 `
        -Quiet

}
else {

    Write-Host "No IPv4 default gateway was identified."

}

Write-Host ""
Write-Host "Testing Internet IP connectivity..."

$InternetReachable = Test-Connection `
    -ComputerName 8.8.8.8 `
    -Count 2 `
    -Quiet `
    -ErrorAction SilentlyContinue

Write-Host "Internet IP reachable: $InternetReachable"

Write-Host ""
Write-Host "---- DNS Resolution Test ----"

try {

    $DnsResult = Resolve-DnsName microsoft.com `
        -ErrorAction Stop |
    Where-Object {
        $_.Type -eq "A"
    } |
    Select-Object -First 3 Name, IPAddress

    $DnsResult | Format-Table -AutoSize

}
catch {

    Write-Host "DNS resolution failed."

}

Write-Host ""
Write-Host "---- HTTPS Connectivity Test ----"

$HttpsTest = Test-NetConnection `
    -ComputerName microsoft.com `
    -Port 443 `
    -WarningAction SilentlyContinue

[PSCustomObject]@{
    RemoteAddress    = $HttpsTest.RemoteAddress
    RemotePort       = $HttpsTest.RemotePort
    SourceAddress    = $HttpsTest.SourceAddress
    TcpTestSucceeded = $HttpsTest.TcpTestSucceeded
} | Format-List

Write-Host ""
Write-Host "---- Network Health Summary ----"

$Issues = @()

$ActiveAdapters = Get-NetAdapter |
Where-Object Status -eq "Up"

if (-not $ActiveAdapters) {
    $Issues += "No active network adapters detected"
}

if (-not $Gateway) {
    $Issues += "No IPv4 default gateway detected"
}

if (-not $InternetReachable) {
    $Issues += "Internet IP connectivity test failed"
}

if (-not $HttpsTest.TcpTestSucceeded) {
    $Issues += "HTTPS connectivity test failed"
}

if ($Issues.Count -eq 0) {

    Write-Host "No obvious network connectivity issues detected."

}
else {

    Write-Host "Potential issues identified:"

    foreach ($Issue in $Issues) {
        Write-Host "- $Issue"
    }

}

Write-Host ""
Write-Host "Network diagnostic check completed."