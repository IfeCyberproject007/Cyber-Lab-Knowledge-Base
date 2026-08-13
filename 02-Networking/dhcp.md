\# DHCP – Dynamic Host Configuration Protocol



\## Overview



Dynamic Host Configuration Protocol (DHCP) automatically provides network configuration to client devices.



Instead of manually configuring every endpoint with:



```text

IP Address

Subnet Mask

Default Gateway

DNS Server

```



a DHCP server can provide these settings automatically.



DHCP is particularly useful in networks containing:



```text

User devices

Virtual machines

Wireless clients

Lab systems

Multiple VLANs

```



\---



\# Why DHCP Is Used



Without DHCP:



```text

Device

&#x20;  ↓

Administrator manually configures:

&#x20;  ↓

IP Address

Subnet Mask

Gateway

DNS

```



With DHCP:



```text

Device

&#x20;  ↓

DHCP Request

&#x20;  ↓

DHCP Server

&#x20;  ↓

Automatic Network Configuration

```



This simplifies network administration and reduces configuration errors.



\---



\# DHCP Ports



DHCPv4 commonly uses:



```text

UDP 67 – Server

UDP 68 – Client

```



The DHCP client initially may not have an IP address, so broadcast communication is commonly involved in the discovery process.



\---



\# DHCP DORA Process



A common way to understand DHCP is:



```text

DORA

```



which represents:



```text

Discover

Offer

Request

Acknowledge

```



\---



\# 1. DHCP Discover



A client joining the network broadcasts a request looking for a DHCP server.



```text

Client

&#x20; |

&#x20; | DHCP Discover

&#x20; v

Network

```



At this point, the client may not yet have a valid IP address.



\---



\# 2. DHCP Offer



A DHCP server responds with an available configuration.



```text

DHCP Server

&#x20;    |

&#x20;    | DHCP Offer

&#x20;    v

&#x20;  Client

```



The offer can contain information such as:



```text

IP address

Subnet mask

Lease duration

Default gateway

DNS server

```



\---



\# 3. DHCP Request



The client requests the offered address.



```text

Client

&#x20;  |

&#x20;  | DHCP Request

&#x20;  v

DHCP Server

```



\---



\# 4. DHCP Acknowledge



The DHCP server confirms the lease.



```text

DHCP Server

&#x20;    |

&#x20;    | DHCP ACK

&#x20;    v

&#x20;  Client

```



The client can then use the assigned configuration.



\---



\# DORA Summary



```text

Client                     DHCP Server

&#x20; |                             |

&#x20; |------ DISCOVER ------------>|

&#x20; |                             |

&#x20; |<------- OFFER --------------|

&#x20; |                             |

&#x20; |------- REQUEST ------------>|

&#x20; |                             |

&#x20; |<--------- ACK --------------|

&#x20; |                             |

```



\---



\# DHCP Scope



A DHCP scope defines the range of addresses that can be assigned.



Example:



```text

Network:

10.1.30.0/24



Gateway:

10.1.30.1



DHCP Range:

10.1.30.100 - 10.1.30.200

```



Addresses outside the pool may be reserved for infrastructure or static assignments where appropriate.



\---



\# Example VLAN DHCP Design



Each VLAN can have its own DHCP configuration.



Example:



```text

VLAN 10

Network: 10.1.10.0/24

Gateway: 10.1.10.254



VLAN 20

Network: 10.1.20.0/24

Gateway: 10.1.20.1



VLAN 30

Network: 10.1.30.0/24

Gateway: 10.1.30.1

```



Each VLAN should receive addresses belonging to its own subnet.



\---



\# DHCP and VLANs



DHCP broadcasts do not normally cross Layer 3 boundaries automatically.



Conceptually:



```text

VLAN 10 Client

&#x20;     ↓

DHCP Broadcast

&#x20;     ↓

VLAN 10 DHCP Service

```



If the DHCP server exists on another network, a DHCP relay may be required.



\---



\# DHCP Relay



A DHCP relay forwards DHCP requests between networks.



Conceptually:



```text

VLAN 20 Client

&#x20;     ↓

DHCP Broadcast

&#x20;     ↓

Router / Relay

&#x20;     ↓

DHCP Server

&#x20;     ↓

Lease

```



This allows a central DHCP server to serve multiple routed networks.



\---



\# DHCP on pfSense



pfSense can provide DHCP services for configured interfaces and VLANs.



Conceptually:



```text

&#x20;                pfSense

&#x20;             DHCP Services

&#x20;             /     |     \\

&#x20;            /      |      \\

&#x20;       VLAN 10  VLAN 20  VLAN 30

&#x20;          |        |        |

&#x20;       Clients   Clients   Servers

```



Each enabled interface can have its own DHCP pool.



\---



\# DHCP Information Provided to Clients



DHCP can provide more than an IP address.



Common options include:



```text

IP Address

Subnet Mask

Default Gateway

DNS Servers

Domain Name

Lease Duration

NTP Server

Other DHCP Options

```



The available options depend on the DHCP implementation.



\---



\# DHCP Lease



A DHCP address is normally assigned for a limited period called a:



```text

Lease

```



Conceptually:



```text

IP Address

&#x20;   +

Lease Time

&#x20;   ↓

Temporary Assignment

```



Before the lease expires, the client normally attempts to renew it.



\---



\# DHCP Lease Table



The DHCP server maintains information about leases.



Typical information includes:



```text

IP Address

MAC Address

Hostname

Lease Start

Lease Expiration

Status

```



This is useful when identifying which endpoint received a particular IP.



\---



\# DHCP and MAC Addresses



A DHCP lease is commonly associated with a client's network-interface MAC address.



Example:



```text

MAC Address

&#x20;     ↓

DHCP

&#x20;     ↓

10.1.30.150

```



This can help correlate:



```text

Device

MAC

IP

Switch Port

Firewall Logs

```



during troubleshooting.



\---



\# Static DHCP Mapping



A DHCP server can reserve a predictable address for a particular device.



Conceptually:



```text

MAC Address

AA:BB:CC:DD:EE:FF

&#x20;      ↓

DHCP Reservation

&#x20;      ↓

10.1.30.50

```



This provides predictable addressing while retaining central DHCP management.



\---



\# DHCP Reservation vs Static IP



These are related but different.



```text

DHCP Reservation

=

DHCP server always provides a particular address

to a particular client

```



```text

Static IP

=

Address manually configured on the endpoint

```



Both can provide predictable addressing.



\---



\# Infrastructure Addressing



Infrastructure systems often require predictable IP addresses.



Examples include:



```text

Firewall

Switch management

ESXi

vCenter

Domain Controller

DNS Server

Syslog Server

```



This can be achieved through either:



```text

Static configuration

```



or:



```text

DHCP reservation

```



depending on the design.



\---



\# Avoid DHCP Conflicts



If static addresses are used, they should not unintentionally overlap with dynamically assigned addresses.



Example:



```text

DHCP Pool:

10.1.30.100 - 10.1.30.200

```



A manually configured server should not simply be assigned an address from that range unless the DHCP configuration accounts for it.



Otherwise:



```text

Server uses 10.1.30.150

&#x20;       +

DHCP assigns 10.1.30.150

&#x20;       ↓

IP Conflict

```



\---



\# DHCP and DNS



DHCP commonly tells clients which DNS server to use.



Example:



```text

Client

&#x20;  ↓

DHCP

&#x20;  ↓

IP:      10.1.30.150

Gateway: 10.1.30.1

DNS:     <DNS-SERVER>

```



Therefore, a DHCP problem can appear to be a DNS problem.



\---



\# Active Directory Considerations



Domain-joined clients should normally receive DNS settings appropriate for the Active Directory environment.



Conceptually:



```text

Domain Client

&#x20;    ↓

DHCP

&#x20;    ↓

Internal DNS

&#x20;    ↓

Active Directory

```



Incorrect DNS information can cause:



```text

Domain logon problems

Domain Controller discovery failures

Group Policy issues

Kerberos problems

Internal name-resolution failures

```



\---



\# Windows DHCP Information



Display configuration:



```powershell

ipconfig /all

```



Look for:



```text

DHCP Enabled

IPv4 Address

Subnet Mask

Default Gateway

DHCP Server

DNS Servers

Lease Obtained

Lease Expires

```



\---



\# Release a DHCP Lease



Windows:



```powershell

ipconfig /release

```



This releases the current DHCP configuration.



Use carefully if connected remotely because network connectivity may be lost.



\---



\# Renew a DHCP Lease



```powershell

ipconfig /renew

```



This requests a new or renewed DHCP configuration.



\---



\# Flush DNS After Network Changes



If troubleshooting DHCP and DNS together:



```powershell

ipconfig /flushdns

```



This clears the Windows DNS resolver cache.



\---



\# Linux DHCP Information



Display addresses:



```bash

ip addr

```



Display routing:



```bash

ip route

```



NetworkManager systems can also use:



```bash

nmcli device show

```



This can display information including:



```text

IP address

Gateway

DNS

Interface configuration

```



\---



\# Check NetworkManager Connection



```bash

nmcli connection show

```



For a particular connection:



```bash

nmcli connection show "<CONNECTION-NAME>"

```



\---



\# DHCP Packet Capture



DHCP traffic can be inspected using `tcpdump`.



Example:



```bash

sudo tcpdump -ni any port 67 or port 68

```



This can help determine whether:



```text

Discover leaves client

Offer returns

Request occurs

ACK is received

```



\---



\# Capture DHCP on a Specific Interface



```bash

sudo tcpdump -ni ens192 port 67 or port 68

```



This is useful when troubleshooting a Linux VM or DHCP relay path.



\---



\# APIPA



If a Windows client cannot obtain an IPv4 address through DHCP, it may assign itself an Automatic Private IP Address.



Typical range:



```text

169.254.0.0/16

```



Example:



```text

169.254.45.20

```



Seeing a `169.254.x.x` address often indicates that normal DHCP configuration was not obtained.



\---



\# APIPA Troubleshooting



If a client receives:



```text

169.254.x.x

```



check:



```text

Physical/network connectivity

Correct VLAN

Switch port

DHCP service

DHCP pool

Firewall

DHCP relay

Interface configuration

```



\---



\# Wrong DHCP Subnet



Suppose a VLAN 30 client should receive:



```text

10.1.30.x

```



but receives:



```text

10.1.10.x

```



This can indicate:



```text

Wrong switch VLAN

Incorrect trunk configuration

Wrong VLAN tagging

Incorrect DHCP interface

Unexpected DHCP server

```



\---



\# Rogue DHCP Server



An unauthorised or incorrectly configured DHCP server can provide clients with incorrect network settings.



For example:



```text

Wrong Gateway

Wrong DNS Server

Wrong Subnet

```



This can cause connectivity problems and can also create security risks.



\---



\# DHCP Starvation



DHCP can be targeted by attacks that attempt to consume available leases.



Conceptually:



```text

Many Fake Clients

&#x20;      ↓

DHCP Requests

&#x20;      ↓

Address Pool Exhaustion

&#x20;      ↓

Legitimate Clients Cannot Obtain Lease

```



Network security features and monitoring can help mitigate this risk.



\---



\# DHCP Snooping



Some managed switches support DHCP Snooping.



It can help distinguish trusted DHCP-server-facing ports from untrusted client-facing ports.



Conceptually:



```text

Trusted Port

&#x20;   ↓

Authorised DHCP Server



Untrusted Port

&#x20;   ↓

Client Devices

```



Availability and configuration depend on the switch model and software.



\---



\# DHCP Troubleshooting Workflow



If a device cannot obtain an address:



```text

Physical Link

&#x20;    ↓

Switch Port

&#x20;    ↓

Correct VLAN

&#x20;    ↓

DHCP Service Running

&#x20;    ↓

DHCP Pool Available

&#x20;    ↓

Discover Sent

&#x20;    ↓

Offer Received

&#x20;    ↓

Request Sent

&#x20;    ↓

ACK Received

&#x20;    ↓

Correct IP Configuration

```



\---



\# Client Has IP but No Internet



If DHCP succeeded but Internet access fails, check:



```text

IP Address

Subnet Mask

Default Gateway

DNS Server

Gateway Reachability

Firewall Rules

NAT

DNS Resolution

```



DHCP working does not prove the rest of the network path is working.



\---



\# Client Has IP but DNS Fails



Check:



```powershell

ipconfig /all

```



Verify the DNS server supplied by DHCP.



Then test:



```powershell

nslookup microsoft.com

```



If necessary, query the DNS server directly.



\---



\# Client Cannot Reach Gateway



If the client received a valid DHCP lease but cannot reach the gateway, investigate:



```text

Switch VLAN

VLAN tagging

Subnet mask

Gateway configuration

Interface state

Firewall

```



The DHCP server may be functioning while another part of the network is not.



\---



\# Duplicate IP Address



Symptoms may include:



```text

Intermittent connectivity

IP conflict warnings

Unexpected ARP behaviour

Connections reaching wrong device

```



Check:



```text

DHCP leases

Static assignments

Reservations

ARP tables

```



\---



\# Check ARP



Windows:



```powershell

arp -a

```



Linux:



```bash

ip neigh

```



This can help correlate an IP address with the MAC address currently being resolved.



\---



\# pfSense DHCP Troubleshooting



When pfSense provides DHCP, check:



```text

Correct interface

DHCP service enabled

Pool configured

Available leases

VLAN interface operational

Client VLAN correct

Firewall/network path

```



Review the DHCP lease information and relevant system logs in pfSense.



\---



\# DHCP Service Changes



When changing DHCP implementations or configuration, validate that only the intended service is actively assigning addresses.



Avoid running conflicting DHCP services on the same broadcast domain unless the design explicitly requires it.



\---



\# Validation After DHCP Changes



After making changes:



```text

1\. Confirm DHCP service

2\. Check pool

3\. Release client lease

4\. Renew client lease

5\. Check new IP

6\. Check subnet

7\. Check gateway

8\. Check DNS

9\. Ping gateway

10\. Test DNS

11\. Test Internet access

```



\---



\# Useful Windows Commands



```powershell

ipconfig /all

ipconfig /release

ipconfig /renew

ipconfig /flushdns

arp -a

route print

ping <GATEWAY>

nslookup microsoft.com

```



\---



\# Useful Linux Commands



```bash

ip addr

ip route

ip neigh

nmcli device show

nmcli connection show

ping <GATEWAY>

```



DHCP packet capture:



```bash

sudo tcpdump -ni any port 67 or port 68

```



\---



\# Common DHCP Problems



```text

DHCP service stopped

Pool exhausted

Wrong VLAN

Incorrect DHCP scope

Incorrect gateway option

Incorrect DNS option

Static/DHCP address conflict

Rogue DHCP server

DHCP relay failure

Firewall issue

Trunk configuration problem

```



\---



\# DHCP Troubleshooting Checklist



```text

\[ ] Physical connectivity working

\[ ] Correct switch port

\[ ] Correct VLAN

\[ ] DHCP service running

\[ ] Correct interface selected

\[ ] Pool has available addresses

\[ ] Client receives expected subnet

\[ ] Correct subnet mask

\[ ] Correct gateway

\[ ] Correct DNS server

\[ ] No duplicate IP

\[ ] DHCP relay checked if required

\[ ] Gateway reachable

\[ ] DNS resolution working

```



\---



\# Security Considerations



\- Prevent unauthorised DHCP servers where possible.

\- Monitor unexpected changes to DHCP configuration.

\- Separate infrastructure addressing from dynamic client pools where appropriate.

\- Use DHCP Snooping where supported and appropriate.

\- Protect DHCP administration interfaces.

\- Document scopes and reservations.

\- Monitor pool exhaustion.

\- Do not publish sensitive production network information in public documentation.



\---



\# Lessons Learned



\- DHCP automatically provides network configuration to endpoints.

\- DHCPv4 commonly uses UDP ports 67 and 68.

\- DORA represents Discover, Offer, Request and Acknowledge.

\- Each VLAN normally requires an appropriate DHCP scope or relay design.

\- Incorrect DHCP options can appear as routing or DNS problems.

\- A `169.254.x.x` address is a strong indication that normal IPv4 DHCP configuration was not obtained.

\- Static addresses and DHCP pools should be planned to avoid conflicts.

\- Packet capture can show exactly where the DHCP exchange is failing.

\- DHCP success should be followed by validation of gateway, DNS and network connectivity.

