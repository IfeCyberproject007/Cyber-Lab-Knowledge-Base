\# Troubleshooting VLAN Connectivity



\## Overview



This document describes a structured approach to troubleshooting VLAN connectivity in a segmented network.



The Cyber Lab uses pfSense for routing and firewall control, a Cisco switch for VLAN segmentation, and VMware ESXi for virtualised infrastructure.



The troubleshooting process focuses on identifying whether a connectivity problem exists at the:



```text

Endpoint

&#x20;  ↓

Switch Port

&#x20;  ↓

VLAN

&#x20;  ↓

Trunk

&#x20;  ↓

Gateway

&#x20;  ↓

Routing

&#x20;  ↓

Firewall

&#x20;  ↓

Destination

```



\---



\# Lab Network



The lab contains multiple VLANs used to separate endpoint and infrastructure systems.



Example:



```text

VLAN 10

Network: 10.1.10.0/24

Gateway: 10.1.10.1

Purpose: LAN / Endpoint devices



VLAN 30

Network: 10.1.30.0/24

Gateway: 10.1.30.1

Purpose: Servers / Infrastructure

```



Example infrastructure:



```text

pfSense

&#x20;  │

&#x20;  │ VLAN Routing / Firewall

&#x20;  │

Cisco Switch

&#x20;  │

&#x20;  ├── VLAN 10

&#x20;  │     └── Endpoint devices

&#x20;  │

&#x20;  └── VLAN 30

&#x20;        ├── ESXi

&#x20;        ├── Domain Controller

&#x20;        └── RHEL Syslog Server

```



\---



\# Common Symptoms



VLAN problems may appear as:



```text

Device cannot reach gateway

Device receives incorrect DHCP address

Device can reach local VLAN but not another VLAN

DNS works on one VLAN but not another

Server is unreachable from endpoint network

Internet access works but internal resources fail

ESXi management becomes unreachable

Syslog traffic does not reach the collector

```



\---



\# Step 1 – Check the Endpoint Configuration



Windows:



```powershell

ipconfig /all

```



or:



```powershell

Get-NetIPConfiguration

```



Linux:



```bash

ip addr

```



```bash

ip route

```



Confirm:



```text

IP address

Subnet

Default gateway

DNS server

Interface state

```



For a VLAN 10 endpoint, for example:



```text

Address: 10.1.10.x

Gateway: 10.1.10.1

```



A device receiving an address from another subnet may indicate a VLAN or DHCP configuration problem.



\---



\# Step 2 – Test the Local Gateway



From VLAN 10:



```powershell

ping 10.1.10.1

```



From VLAN 30:



```bash

ping 10.1.30.1

```



If the device cannot reach its own gateway, investigate the local VLAN path first.



Possible causes include:



```text

Incorrect access VLAN

Switch port down

Incorrect endpoint IP

Incorrect subnet

Incorrect pfSense VLAN interface

Trunk configuration

Physical connectivity

```



\---



\# Step 3 – Check Cisco VLANs



On the Cisco switch:



```text

show vlan brief

```



Verify that the required VLANs exist.



Example:



```text

VLAN 10

VLAN 20

VLAN 30

```



Confirm that access ports belong to the intended VLAN.



\---



\# Step 4 – Check the Endpoint Switch Port



Display the interface configuration:



```text

show running-config interface GigabitEthernet0/<PORT>

```



An endpoint access port may resemble:



```text

interface GigabitEthernet0/<PORT>

&#x20;switchport mode access

&#x20;switchport access vlan 10

```



The exact interface number depends on the switch.



\---



\# Step 5 – Check Interface Status



```text

show interfaces status

```



Look for:



```text

Connected

Correct VLAN

Expected speed

Expected duplex

```



A physically disconnected port should be resolved before investigating Layer 3 routing.



\---



\# Step 6 – Check the Trunk



The pfSense-facing trunk must carry the VLANs required by the network design.



Check:



```text

show interfaces trunk

```



Verify:



```text

Trunk interface

802.1Q trunking

Allowed VLANs

Active VLANs

Forwarding VLANs

```



Example allowed VLANs:



```text

10,20,30

```



\---



\# Step 7 – Review Trunk Configuration



Example:



```text

interface GigabitEthernet0/1

&#x20;switchport mode trunk

&#x20;switchport trunk allowed vlan 10,20,30

```



If VLAN 30 is missing from the allowed list, VLAN 30 traffic will not traverse that trunk.



\---



\# Step 8 – Be Careful with Native VLANs



Native VLAN configuration must match the intended network design.



A mismatch can result in:



```text

Unexpected untagged traffic

Connectivity failures

Native VLAN mismatch warnings

Traffic entering the wrong VLAN

```



Do not introduce a native VLAN merely as a troubleshooting workaround.



The switch and connected device should use a consistent design.



\---



\# Step 9 – Check pfSense VLAN Interfaces



On pfSense, confirm that each VLAN exists on the correct parent interface.



Verify:



```text

VLAN tag

Parent interface

Interface assignment

Interface enabled

IPv4 address

Subnet

```



Example:



```text

VLAN 10 → 10.1.10.1/24

VLAN 30 → 10.1.30.1/24

```



These addresses act as gateways for their respective networks.



\---



\# Step 10 – Check pfSense Interface Status



Verify that the VLAN interface is:



```text

Enabled

Up

Correctly addressed

```



If the interface itself is unavailable, hosts on that VLAN may not be able to reach their gateway.



\---



\# Step 11 – Check DHCP



If pfSense provides DHCP, verify the DHCP scope for the affected VLAN.



Confirm:



```text

DHCP enabled

Correct address range

Correct gateway

Correct DNS server

Available leases

```



Example VLAN 10 clients should receive:



```text

10.1.10.x

```



not:



```text

10.1.30.x

```



\---



\# Step 12 – Renew the Client Address



Windows:



```powershell

ipconfig /release

ipconfig /renew

```



Then:



```powershell

ipconfig /all

```



Linux with NetworkManager may use:



```bash

sudo nmcli connection down "<CONNECTION>"

sudo nmcli connection up "<CONNECTION>"

```



\---



\# Step 13 – Test Same-VLAN Connectivity



Before testing between VLANs, verify communication within the same VLAN.



Example:



```text

VLAN 30 Server A

&#x20;      ↓

VLAN 30 Server B

```



If same-VLAN communication fails, investigate:



```text

Switching

Host firewall

IP configuration

Port assignment

```



Inter-VLAN routing may not yet be relevant.



\---



\# Step 14 – Test Inter-VLAN Connectivity



Example:



```text

VLAN 10 Endpoint

&#x20;     ↓

10.1.30.100

RHEL Syslog Server

```



Windows:



```powershell

Test-Connection 10.1.30.100

```



If the local gateway works but the remote VLAN does not, investigate:



```text

pfSense firewall rules

Inter-VLAN policy

Destination firewall

Routing

```



\---



\# Step 15 – Check pfSense Firewall Rules



pfSense is stateful and controls traffic between VLANs.



Review the rules on the interface where the traffic originates.



For example:



```text

VLAN 10 client

&#x20;     ↓

VLAN 30 server

```



Start by checking the rules applied to:



```text

VLAN 10

```



Verify:



```text

Source

Destination

Protocol

Port

Action

Rule order

```



\---



\# Step 16 – Avoid Overly Broad Rules



During troubleshooting it may be tempting to create:



```text

Allow Any → Any

```



This may prove that a firewall rule is involved, but it should not become the permanent solution without justification.



Prefer the minimum required access.



Example:



```text

Source:

VLAN 10



Destination:

RHEL Syslog Server



Port:

Required service only

```



\---



\# Step 17 – Check Firewall Logs



pfSense firewall logs can show whether traffic is being blocked.



Look for:



```text

Source IP

Destination IP

Source port

Destination port

Protocol

Interface

Action

```



This can answer:



```text

Did traffic reach pfSense?

```



and:



```text

Did pfSense block it?

```



\---



\# Step 18 – Test a Specific Port



Ping alone is not enough.



A device may respond to ICMP while the required application port is blocked.



Windows example:



```powershell

Test-NetConnection 10.1.30.100 -Port 514

```



For HTTPS:



```powershell

Test-NetConnection <DESTINATION> -Port 443

```



Linux:



```bash

nc -vz <DESTINATION> <PORT>

```



where `nc` is available.



\---



\# Step 19 – Check the Destination Firewall



Even when pfSense allows traffic, the destination host may reject it.



RHEL:



```bash

sudo firewall-cmd --list-all

```



Windows:



```powershell

Get-NetFirewallProfile

```



Do not assume pfSense is responsible for every blocked connection.



\---



\# Step 20 – Check the Listening Service



Confirm that the destination application is actually listening.



Linux:



```bash

ss -tulpn

```



Specific port:



```bash

ss -tulpn | grep 514

```



Windows:



```powershell

Get-NetTCPConnection -State Listen

```



A firewall cannot make an application respond if nothing is listening on the destination port.



\---



\# Step 21 – Use Packet Capture



On RHEL:



```bash

sudo tcpdump -ni ens192 host <SOURCE-IP>

```



For Syslog:



```bash

sudo tcpdump -ni ens192 port 514

```



If traffic appears on the destination server:



```text

Source

&#x20; ↓

Switch

&#x20; ↓

VLAN

&#x20; ↓

pfSense

&#x20; ↓

Routing

&#x20; ↓

Destination NIC

&#x20; ✓

```



The investigation can then focus on the host firewall or application.



\---



\# Step 22 – Check ESXi Networking



For virtual machines, also consider the hypervisor networking layer.



Check:



```text

VM network adapter

Port group

VLAN ID

vSwitch

Physical uplink

ESXi management network

```



A VM attached to the wrong port group can appear to have a network or VLAN problem even when the physical switch configuration is correct.



\---



\# Step 23 – Check ESXi Management Connectivity



If ESXi management is on the infrastructure VLAN, confirm that its physical switch port matches the design.



If the ESXi management interface is intended to use an untagged/access connection for VLAN 30, the switch port should be configured accordingly.



Do not automatically configure it as a trunk unless multiple tagged VLANs are actually required on that link.



\---



\# Step 24 – Separate DNS from VLAN Problems



A device may successfully communicate by IP but fail by hostname.



Test:



```powershell

ping 10.1.30.5

```



Then:



```powershell

nslookup <HOSTNAME>

```



If IP connectivity works but hostname resolution fails:



```text

VLAN routing may be working.

DNS requires investigation.

```



Do not continue changing VLAN configuration for a DNS-only failure.



\---



\# Step 25 – Trace the Route



Windows:



```powershell

tracert 10.1.30.100

```



Linux:



```bash

traceroute 10.1.30.100

```



This can provide additional information about the path, although firewall policies may prevent some devices from replying to traceroute.



\---



\# Troubleshooting Order



Use a consistent order:



```text

1\. Physical link

&#x20;      ↓

2\. Endpoint IP

&#x20;      ↓

3\. Switch access port

&#x20;      ↓

4\. VLAN membership

&#x20;      ↓

5\. Trunk

&#x20;      ↓

6\. Local gateway

&#x20;      ↓

7\. pfSense interface

&#x20;      ↓

8\. Routing

&#x20;      ↓

9\. pfSense firewall

&#x20;      ↓

10\. Destination firewall

&#x20;      ↓

11\. Listening service

&#x20;      ↓

12\. DNS/application

```



This prevents random configuration changes.



\---



\# Troubleshooting Matrix



| Observation | Likely Investigation Area |

|---|---|

| No IP address | DHCP/VLAN |

| Wrong subnet | Access VLAN/DHCP |

| Cannot reach local gateway | Switch/VLAN/pfSense interface |

| Gateway works but remote VLAN fails | Firewall/inter-VLAN routing |

| IP works but hostname fails | DNS |

| Ping works but application fails | Port/firewall/service |

| pfSense allows traffic but destination fails | Host firewall/service |

| Physical server works but VM fails | ESXi port group/vSwitch |

| tcpdump sees traffic | Destination host/application |

| tcpdump sees nothing | Upstream network/routing/firewall |



\---



\# Example Investigation



\## Symptom



```text

A VLAN 10 endpoint cannot communicate with

a server on VLAN 30.

```



\## Check 1 – Client Address



```powershell

ipconfig /all

```



Confirm:



```text

10.1.10.x

Gateway 10.1.10.1

```



\## Check 2 – Local Gateway



```powershell

ping 10.1.10.1

```



If successful, basic VLAN 10 connectivity exists.



\## Check 3 – Destination



```powershell

ping 10.1.30.100

```



If this fails, continue with inter-VLAN investigation.



\## Check 4 – Cisco Switch



```text

show vlan brief

show interfaces trunk

```



Confirm VLANs 10 and 30 are present where required.



\## Check 5 – pfSense



Review:



```text

VLAN interfaces

Firewall rules

Firewall logs

```



\## Check 6 – Destination



On RHEL:



```bash

sudo tcpdump -ni ens192 host 10.1.10.x

```



If packets arrive, investigate the RHEL firewall or destination service.



\---



\# Validation



After correcting the problem, validate the complete path.



```text

Endpoint receives correct IP

&#x20;       ↓

Endpoint reaches local gateway

&#x20;       ↓

Correct VLAN confirmed

&#x20;       ↓

Trunk carries required VLAN

&#x20;       ↓

pfSense routes traffic

&#x20;       ↓

Firewall permits required flow

&#x20;       ↓

Destination receives traffic

&#x20;       ↓

Required service responds

```



Do not stop testing at:



```text

Ping works.

```



Validate the application or service that originally failed.



\---



\# Root Cause Examples



Possible root causes include:



```text

Incorrect switch access VLAN

Required VLAN missing from trunk

Incorrect pfSense VLAN assignment

Incorrect gateway

Incorrect DHCP scope

Inter-VLAN firewall rule missing

Firewall rule applied to wrong interface

Destination host firewall blocking traffic

Service not listening

Incorrect ESXi port group

Incorrect VM VLAN assignment

DNS configuration problem

```



Only document a root cause after it has been confirmed.



\---



\# Lessons Learned



\- Troubleshoot VLAN problems from the lowest relevant layer upward.

\- Confirm the endpoint received an address from the expected subnet.

\- Test the local gateway before testing remote networks.

\- Verify both access-port and trunk configuration.

\- Check pfSense rules on the interface where traffic originates.

\- Do not assume every connectivity problem is caused by the firewall.

\- Test the actual application port rather than relying only on ping.

\- Use packet capture to determine whether traffic reaches the destination.

\- Include ESXi networking when troubleshooting virtual machines.

\- Separate DNS failures from routing failures.

\- Avoid broad permanent firewall rules used only for testing.

\- Change one component at a time and validate the original problem.

