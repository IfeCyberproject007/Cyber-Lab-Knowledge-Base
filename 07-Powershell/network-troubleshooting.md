\# PowerShell Network Troubleshooting



\## Overview



PowerShell provides built-in cmdlets for investigating and troubleshooting Windows networking.



These tools can be used to examine:



\- Network adapters

\- IP addresses

\- Default gateways

\- DNS configuration

\- Routing

\- TCP connections

\- Listening ports

\- Windows Firewall

\- Connectivity

\- Name resolution



A structured troubleshooting approach helps identify whether a problem exists at the:



```text

Adapter

&#x20;  ↓

IP Configuration

&#x20;  ↓

VLAN / Local Network

&#x20;  ↓

Gateway

&#x20;  ↓

Routing

&#x20;  ↓

DNS

&#x20;  ↓

Firewall

&#x20;  ↓

Application

```



\---



\# Get Network Configuration



A useful starting command is:



```powershell

Get-NetIPConfiguration

```



This displays information including:



```text

Interface

IPv4 Address

IPv6 Address

Default Gateway

DNS Server

```



For more detail:



```powershell

Get-NetIPConfiguration -Detailed

```



\---



\# Network Adapters



Display network adapters:



```powershell

Get-NetAdapter

```



Useful properties:



```powershell

Get-NetAdapter |

Select-Object Name,

&#x20;             InterfaceDescription,

&#x20;             Status,

&#x20;             LinkSpeed,

&#x20;             MacAddress

```



\---



\# Check Adapter Status



```powershell

Get-NetAdapter |

Where-Object Status -eq "Up"

```



If the expected adapter is not `Up`, investigate:



```text

Virtual NIC configuration

Physical cable/link

Driver

Hypervisor configuration

Switch port

Adapter state

```



\---



\# Enable a Network Adapter



```powershell

Enable-NetAdapter -Name "Ethernet"

```



\---



\# Disable a Network Adapter



```powershell

Disable-NetAdapter -Name "Ethernet"

```



Be careful when performing this remotely because disabling the active adapter can terminate the management session.



\---



\# IP Addresses



Display configured addresses:



```powershell

Get-NetIPAddress

```



IPv4 only:



```powershell

Get-NetIPAddress -AddressFamily IPv4

```



\---



\# Display Useful IPv4 Information



```powershell

Get-NetIPAddress -AddressFamily IPv4 |

Select-Object InterfaceAlias,

&#x20;             IPAddress,

&#x20;             PrefixLength,

&#x20;             AddressState

```



\---



\# APIPA Address



An address in:



```text

169.254.0.0/16

```



may indicate that a Windows client configured for DHCP was unable to obtain a normal IPv4 lease.



Example:



```text

169.254.x.x

```



Possible causes include:



```text

DHCP unavailable

Wrong VLAN

Switch configuration

Firewall/network problem

Disconnected network

DHCP relay problem

```



\---



\# Traditional ipconfig



PowerShell can also execute traditional Windows networking utilities.



```powershell

ipconfig

```



Detailed:



```powershell

ipconfig /all

```



This remains useful for quickly reviewing:



```text

IP address

Subnet mask

Gateway

DNS servers

DHCP state

MAC address

Lease information

```



\---



\# Default Gateway



Display the IPv4 default route:



```powershell

Get-NetRoute `

&#x20;   -AddressFamily IPv4 `

&#x20;   -DestinationPrefix "0.0.0.0/0"

```



A typical client requires a valid default gateway to reach networks outside its local subnet.



\---



\# Routing Table



```powershell

Get-NetRoute

```



IPv4 only:



```powershell

Get-NetRoute -AddressFamily IPv4

```



Sort by destination:



```powershell

Get-NetRoute -AddressFamily IPv4 |

Sort-Object DestinationPrefix

```



\---



\# Traditional Route Command



```powershell

route print

```



This provides another view of the Windows routing table.



\---



\# Test Basic Connectivity



PowerShell provides:



```powershell

Test-Connection

```



Example:



```powershell

Test-Connection 10.1.30.1

```



This performs an ICMP connectivity test similar to:



```text

ping

```



\---



\# Traditional Ping



```powershell

ping 10.1.30.1

```



Both approaches can be useful during troubleshooting.



\---



\# Structured Connectivity Testing



A useful sequence is:



```text

1\. Local IP

2\. Default Gateway

3\. Remote Internal Host

4\. Internet IP

5\. DNS Name

```



For example:



```powershell

Test-Connection 10.1.30.1

```



Then:



```powershell

Test-Connection 8.8.8.8

```



Then:



```powershell

Test-Connection microsoft.com

```



The results help narrow down where connectivity fails.



\---



\# Internet vs DNS Problem



If:



```powershell

Test-Connection 8.8.8.8

```



works but:



```powershell

Test-Connection microsoft.com

```



does not, DNS should be investigated.



Conceptually:



```text

Internet IP works

&#x20;      +

Hostname fails

&#x20;      ↓

Investigate DNS

```



\---



\# DNS Configuration



Display DNS servers:



```powershell

Get-DnsClientServerAddress

```



IPv4 only:



```powershell

Get-DnsClientServerAddress -AddressFamily IPv4

```



\---



\# DNS Resolution



Use:



```powershell

Resolve-DnsName microsoft.com

```



This provides detailed DNS query information.



\---



\# Query a Specific DNS Server



```powershell

Resolve-DnsName microsoft.com -Server <DNS-SERVER-IP>

```



This can help compare results from different DNS servers.



\---



\# Query an A Record



```powershell

Resolve-DnsName microsoft.com -Type A

```



\---



\# Query an MX Record



```powershell

Resolve-DnsName microsoft.com -Type MX

```



\---



\# Query a TXT Record



```powershell

Resolve-DnsName microsoft.com -Type TXT

```



Useful when investigating records such as:



```text

SPF

Domain verification

Service configuration

```



\---



\# nslookup



Traditional DNS utility:



```powershell

nslookup microsoft.com

```



Specify DNS server:



```powershell

nslookup microsoft.com <DNS-SERVER-IP>

```



\---



\# DNS Client Cache



Display cached DNS records:



```powershell

Get-DnsClientCache

```



\---



\# Clear DNS Cache



```powershell

Clear-DnsClientCache

```



Traditional equivalent:



```powershell

ipconfig /flushdns

```



This can help when troubleshooting stale DNS information.



\---



\# Test TCP Connectivity



One of the most useful PowerShell network troubleshooting commands is:



```powershell

Test-NetConnection

```



Example:



```powershell

Test-NetConnection 10.1.30.100 -Port 22

```



This tests TCP connectivity to port 22.



\---



\# Test HTTPS



```powershell

Test-NetConnection microsoft.com -Port 443

```



Useful output includes:



```text

RemoteAddress

RemotePort

InterfaceAlias

SourceAddress

TcpTestSucceeded

```



\---



\# Important Limitation



`Test-NetConnection -Port` tests \*\*TCP\*\* connectivity.



For example:



```powershell

Test-NetConnection 10.1.30.100 -Port 514

```



tests:



```text

TCP 514

```



It does \*\*not\*\* validate UDP 514.



This distinction is important when troubleshooting Syslog.



\---



\# TCP Connections



Display TCP connections:



```powershell

Get-NetTCPConnection

```



\---



\# Established Connections



```powershell

Get-NetTCPConnection |

Where-Object State -eq "Established"

```



\---



\# Listening TCP Ports



```powershell

Get-NetTCPConnection -State Listen

```



Useful properties:



```powershell

Get-NetTCPConnection -State Listen |

Select-Object LocalAddress,

&#x20;             LocalPort,

&#x20;             OwningProcess

```



\---



\# Find a Specific TCP Port



Example:



```powershell

Get-NetTCPConnection -LocalPort 443 `

&#x20;   -ErrorAction SilentlyContinue

```



\---



\# Identify Process Using a Port



First find the connection:



```powershell

Get-NetTCPConnection -LocalPort <PORT>

```



Then use the owning process ID:



```powershell

Get-Process -Id <PID>

```



Example workflow:



```text

Port 443

&#x20;  ↓

OwningProcess = 1234

&#x20;  ↓

Get-Process -Id 1234

&#x20;  ↓

Identify Application

```



\---



\# Combine Connection and Process Information



```powershell

Get-NetTCPConnection |

Where-Object State -eq "Established" |

ForEach-Object {



&#x20;   $Process = Get-Process `

&#x20;       -Id $\_.OwningProcess `

&#x20;       -ErrorAction SilentlyContinue



&#x20;   \[PSCustomObject]@{

&#x20;       LocalAddress  = $\_.LocalAddress

&#x20;       LocalPort     = $\_.LocalPort

&#x20;       RemoteAddress = $\_.RemoteAddress

&#x20;       RemotePort    = $\_.RemotePort

&#x20;       Process       = $Process.ProcessName

&#x20;       PID           = $\_.OwningProcess

&#x20;   }

}

```



This is useful during security investigations.



\---



\# UDP Endpoints



Display UDP endpoints:



```powershell

Get-NetUDPEndpoint

```



Useful properties:



```powershell

Get-NetUDPEndpoint |

Select-Object LocalAddress,

&#x20;             LocalPort,

&#x20;             OwningProcess

```



\---



\# netstat



Traditional utility:



```powershell

netstat -ano

```



This displays:



```text

Protocol

Local Address

Remote Address

Connection State

PID

```



\---



\# Find a Port with netstat



Example:



```powershell

netstat -ano | findstr :443

```



For RDP:



```powershell

netstat -ano | findstr :3389

```



\---



\# ARP / Neighbor Cache



PowerShell:



```powershell

Get-NetNeighbor

```



IPv4:



```powershell

Get-NetNeighbor -AddressFamily IPv4

```



Traditional command:



```powershell

arp -a

```



This shows IP-to-MAC mappings learned by the host.



\---



\# MAC Address



```powershell

Get-NetAdapter |

Select-Object Name, MacAddress

```



This is useful when correlating a Windows device with:



```text

DHCP lease

Switch MAC table

Firewall logs

Network inventory

```



\---



\# Interface Statistics



```powershell

Get-NetAdapterStatistics

```



This can show:



```text

Received packets

Sent packets

Discarded packets

Errors

```



Unexpected errors or discards may warrant further investigation.



\---



\# Windows Firewall Profiles



Display firewall profiles:



```powershell

Get-NetFirewallProfile

```



Profiles include:



```text

Domain

Private

Public

```



\---



\# Check Firewall Status



```powershell

Get-NetFirewallProfile |

Select-Object Name, Enabled

```



\---



\# Firewall Rules



Display firewall rules:



```powershell

Get-NetFirewallRule

```



Enabled rules:



```powershell

Get-NetFirewallRule |

Where-Object Enabled -eq "True"

```



\---



\# Search Firewall Rules



Example:



```powershell

Get-NetFirewallRule |

Where-Object DisplayName -like "\*Remote Desktop\*"

```



\---



\# Inspect Firewall Port Filters



```powershell

Get-NetFirewallPortFilter

```



These can be correlated with firewall rules when investigating allowed ports.



\---



\# Test RDP Connectivity



RDP commonly uses:



```text

TCP 3389

```



Test:



```powershell

Test-NetConnection <SERVER-IP> -Port 3389

```



A successful TCP test confirms the port is reachable, but it does not prove that authentication will succeed.



\---



\# Test WinRM



WinRM commonly uses:



```text

TCP 5985

TCP 5986

```



Test:



```powershell

Test-NetConnection <SERVER-IP> -Port 5985

```



or:



```powershell

Test-NetConnection <SERVER-IP> -Port 5986

```



\---



\# Test DNS Port



DNS commonly uses:



```text

UDP 53

TCP 53

```



A TCP test can be performed with:



```powershell

Test-NetConnection <DNS-SERVER-IP> -Port 53

```



However, remember that normal DNS queries frequently use UDP.



A successful TCP test does not automatically prove UDP DNS functionality.



\---



\# DHCP Information



Display detailed configuration:



```powershell

ipconfig /all

```



Look for:



```text

DHCP Enabled

DHCP Server

Lease Obtained

Lease Expires

IPv4 Address

Default Gateway

DNS Servers

```



\---



\# Renew DHCP Lease



```powershell

ipconfig /release

```



Then:



```powershell

ipconfig /renew

```



Be careful when doing this remotely because releasing the active IP address can terminate connectivity.



\---



\# VLAN Troubleshooting



On a Windows endpoint, symptoms of an incorrect VLAN may include:



```text

Wrong IP subnet

No DHCP address

APIPA address

Gateway unreachable

Unexpected DNS servers

Unable to reach internal resources

```



Start with:



```powershell

Get-NetIPConfiguration

```



Then compare the address with the expected subnet.



\---



\# Example VLAN Logic



Suppose the expected network is:



```text

VLAN 30

10.1.30.0/24

Gateway 10.1.30.1

```



The endpoint should normally have an address within:



```text

10.1.30.x

```



If instead it receives:



```text

10.1.10.x

```



the switch port, VLAN assignment, trunk configuration, DHCP scope, or virtual network configuration may need investigation.



\---



\# Trace Network Path



Traditional Windows command:



```powershell

tracert microsoft.com

```



PowerShell:



```powershell

Test-NetConnection microsoft.com -TraceRoute

```



This can help identify the network path towards a destination.



\---



\# Network Troubleshooting Workflow



Use a structured sequence:



```text

Network Problem

&#x20;     ↓

Adapter Up?

&#x20;     ↓

Correct IP?

&#x20;     ↓

Correct Subnet?

&#x20;     ↓

Correct Gateway?

&#x20;     ↓

Gateway Reachable?

&#x20;     ↓

Remote IP Reachable?

&#x20;     ↓

DNS Working?

&#x20;     ↓

Required Port Reachable?

&#x20;     ↓

Firewall Correct?

&#x20;     ↓

Application Running?

```



\---



\# Step 1 – Adapter



```powershell

Get-NetAdapter

```



Confirm:



```text

Expected adapter exists

Status = Up

Expected link speed

```



\---



\# Step 2 – IP Configuration



```powershell

Get-NetIPConfiguration

```



Confirm:



```text

Correct IPv4 address

Correct subnet

Correct gateway

Correct DNS servers

```



\---



\# Step 3 – Gateway



```powershell

Test-Connection <GATEWAY-IP>

```



If the gateway cannot be reached, investigate the local network before troubleshooting Internet services.



\---



\# Step 4 – Internet IP



```powershell

Test-Connection 8.8.8.8

```



If this works but hostname resolution does not, investigate DNS.



\---



\# Step 5 – DNS



```powershell

Resolve-DnsName microsoft.com

```



\---



\# Step 6 – Application Port



```powershell

Test-NetConnection <SERVER> -Port <PORT>

```



Example:



```powershell

Test-NetConnection <SERVER> -Port 443

```



\---



\# Step 7 – Firewall



```powershell

Get-NetFirewallProfile

```



and:



```powershell

Get-NetFirewallRule

```



\---



\# Step 8 – Application



Confirm the required process or service is running.



Example:



```powershell

Get-Service <SERVICE>

```



\---



\# Example – Cannot Reach Server



Start with:



```powershell

Get-NetIPConfiguration

```



Then:



```powershell

Test-Connection <GATEWAY>

```



Then:



```powershell

Test-Connection <SERVER-IP>

```



Then:



```powershell

Test-NetConnection <SERVER-IP> -Port <PORT>

```



This separates:



```text

Network connectivity

```



from:



```text

Application port connectivity

```



\---



\# Example – DNS Failure



If:



```powershell

Test-Connection 8.8.8.8

```



succeeds but:



```powershell

Resolve-DnsName microsoft.com

```



fails:



Check:



```powershell

Get-DnsClientServerAddress

```



Then query the DNS server directly:



```powershell

Resolve-DnsName microsoft.com -Server <DNS-SERVER-IP>

```



\---



\# Example – RDP Failure



Test:



```powershell

Test-NetConnection <SERVER-IP> -Port 3389

```



If:



```text

TcpTestSucceeded = False

```



investigate:



```text

Routing

Windows Firewall

Network Firewall

RDP service/configuration

Server availability

Correct IP

```



\---



\# Security Investigation



PowerShell networking commands can also help identify suspicious communication.



Example:



```powershell

Get-NetTCPConnection |

Where-Object State -eq "Established"

```



Review:



```text

Remote IP

Remote Port

Local Process

Connection State

```



\---



\# Investigate a Remote IP



```powershell

Get-NetTCPConnection |

Where-Object RemoteAddress -eq "<IP>"

```



Then identify the process:



```powershell

Get-Process -Id <PID>

```



\---



\# Local vs Defender Telemetry



Local PowerShell provides a snapshot of the current system.



Microsoft Defender XDR can provide historical endpoint telemetry.



Example Advanced Hunting query:



```kusto

DeviceNetworkEvents

| where Timestamp > ago(24h)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine,

&#x20;   LocalIP,

&#x20;   LocalPort,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   Protocol,

&#x20;   ActionType

| order by Timestamp desc

```



This is useful when the connection is no longer active locally.



\---



\# Troubleshooting Layers



A useful model is:



```text

Application

&#x20;    ↓

Port / Service

&#x20;    ↓

Host Firewall

&#x20;    ↓

Operating System

&#x20;    ↓

IP / Routing

&#x20;    ↓

VLAN

&#x20;    ↓

Switch

&#x20;    ↓

Firewall / Router

&#x20;    ↓

Remote Network

```



Do not assume every connectivity problem is caused by the firewall.



\---



\# Common Problems



```text

Adapter disabled

Incorrect IP

Incorrect subnet

Incorrect gateway

Wrong VLAN

DHCP unavailable

Incorrect DNS

Stale DNS cache

Missing route

Host firewall blocking

Network firewall blocking

Service not listening

Application stopped

Remote host unavailable

```



\---



\# Useful Commands



```powershell

Get-NetAdapter

Get-NetAdapterStatistics

Get-NetIPAddress

Get-NetIPConfiguration

Get-NetRoute

Get-DnsClientServerAddress

Get-DnsClientCache

Resolve-DnsName

Clear-DnsClientCache

Test-Connection

Test-NetConnection

Get-NetTCPConnection

Get-NetUDPEndpoint

Get-NetNeighbor

Get-NetFirewallProfile

Get-NetFirewallRule

```



Traditional tools worth knowing:



```powershell

ipconfig /all

ping

tracert

nslookup

arp -a

route print

netstat -ano

```



\---



\# Troubleshooting Checklist



```text

\[ ] Network adapter Up

\[ ] Correct IPv4 address

\[ ] Correct subnet

\[ ] Correct default gateway

\[ ] Correct VLAN

\[ ] Gateway reachable

\[ ] Internal destination reachable

\[ ] Internet IP reachable

\[ ] DNS server configured

\[ ] DNS resolution working

\[ ] Required TCP/UDP protocol understood

\[ ] Required port reachable

\[ ] Windows Firewall checked

\[ ] Network firewall checked

\[ ] Application/service running

\[ ] Routing checked

```



\---



\# Security Checklist



```text

\[ ] Unexpected listening ports reviewed

\[ ] Unexpected outbound connections reviewed

\[ ] Owning processes identified

\[ ] Firewall profiles enabled

\[ ] Unnecessary firewall rules reviewed

\[ ] Remote administration ports restricted

\[ ] Suspicious IP addresses investigated

\[ ] Endpoint telemetry correlated with Defender XDR

```



\---



\# Lessons Learned



\- Start network troubleshooting with the local adapter and IP configuration before investigating higher layers.

\- `Get-NetIPConfiguration` provides a useful overview of Windows network configuration.

\- `Resolve-DnsName` is useful for detailed DNS troubleshooting.

\- `Test-NetConnection` can test TCP port connectivity but should not be mistaken for a general UDP test.

\- `Get-NetTCPConnection` can associate active network connections with process IDs.

\- `Get-NetUDPEndpoint` provides visibility into local UDP endpoints.

\- An IP connection succeeding while a hostname fails often points towards DNS.

\- An incorrect subnet can indicate a DHCP or VLAN configuration problem.

\- A reachable host does not automatically mean the required application port is available.

\- PowerShell networking data becomes significantly more useful when correlated with firewall logs and Microsoft Defender XDR telemetry.

