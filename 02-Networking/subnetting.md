\# IP Addressing and Subnetting



\## Overview



Subnetting divides an IP network into smaller logical networks.



It is fundamental to:



\- Network design

\- VLAN segmentation

\- Routing

\- Firewall configuration

\- DHCP

\- Access control

\- Troubleshooting



In the lab, separate IP networks are associated with different VLANs.



Example:



```text

VLAN 10 → 10.1.10.0/24

VLAN 20 → 10.1.20.0/24

VLAN 30 → 10.1.30.0/24

```



\---



\# IPv4 Address



An IPv4 address contains 32 bits.



Example:



```text

10.1.30.100

```



It is represented as four decimal octets:



```text

10 . 1 . 30 . 100

```



Each octet contains 8 bits:



```text

8 + 8 + 8 + 8 = 32 bits

```



\---



\# Network and Host Portions



An IP address contains:



```text

Network Portion

&#x20;     +

Host Portion

```



The subnet mask determines which bits identify the network and which identify the host.



Example:



```text

10.1.30.100/24

```



The `/24` means the first 24 bits represent the network.



Conceptually:



```text

10 . 1 . 30 | 100

\-------------|----

&#x20;  Network   | Host

```



\---



\# CIDR Notation



CIDR stands for:



```text

Classless Inter-Domain Routing

```



Examples:



```text

/8

/16

/24

/25

/26

/27

/28

/29

/30

```



The prefix length identifies how many bits belong to the network portion.



\---



\# /24 Network



A `/24` corresponds to:



```text

255.255.255.0

```



Example:



```text

Network:

10.1.30.0/24

```



Typical address range:



```text

Network Address:

10.1.30.0



Usable Host Range:

10.1.30.1 - 10.1.30.254



Broadcast Address:

10.1.30.255

```



Total addresses:



```text

256

```



Traditionally usable host addresses:



```text

254

```



because the network and broadcast addresses are not normally assigned to hosts.



\---



\# Lab Example – VLAN 30



Example configuration:



```text

Network:

10.1.30.0/24



Subnet Mask:

255.255.255.0



Gateway:

10.1.30.1



Example Host:

10.1.30.100

```



The host and gateway are in the same subnet:



```text

10.1.30.100/24

10.1.30.1/24

```



Therefore, they can communicate directly at the local network level.



\---



\# Different Subnets



Consider:



```text

Host A:

10.1.10.100/24



Host B:

10.1.30.100/24

```



These belong to different networks:



```text

10.1.10.0/24

10.1.30.0/24

```



Communication between them requires routing.



In the lab:



```text

VLAN 10

&#x20;  |

Cisco Switch

&#x20;  |

pfSense

&#x20;  |

Firewall Rules

&#x20;  |

VLAN 30

```



pfSense provides routing and policy enforcement between the networks.



\---



\# Subnet Mask



Common subnet masks include:



| CIDR | Subnet Mask | Total Addresses | Traditional Usable Hosts |

|---|---|---:|---:|

| `/24` | `255.255.255.0` | 256 | 254 |

| `/25` | `255.255.255.128` | 128 | 126 |

| `/26` | `255.255.255.192` | 64 | 62 |

| `/27` | `255.255.255.224` | 32 | 30 |

| `/28` | `255.255.255.240` | 16 | 14 |

| `/29` | `255.255.255.248` | 8 | 6 |

| `/30` | `255.255.255.252` | 4 | 2 |



Modern networks have some special-use exceptions, but this table is useful for conventional IPv4 subnet planning.



\---



\# Calculating Address Count



IPv4 contains 32 bits.



If the network is:



```text

/24

```



then:



```text

32 - 24 = 8 host bits

```



Number of addresses:



```text

2^8 = 256

```



For a `/26`:



```text

32 - 26 = 6

```



Therefore:



```text

2^6 = 64 addresses

```



\---



\# /25 Example



Network:



```text

192.168.1.0/25

```



Subnet mask:



```text

255.255.255.128

```



Range:



```text

Network:

192.168.1.0



Usable:

192.168.1.1 - 192.168.1.126



Broadcast:

192.168.1.127

```



The next `/25` is:



```text

192.168.1.128/25

```



with:



```text

Usable:

192.168.1.129 - 192.168.1.254



Broadcast:

192.168.1.255

```



\---



\# /26 Example



A `/24` can be divided into four `/26` networks.



Example:



```text

192.168.1.0/26

192.168.1.64/26

192.168.1.128/26

192.168.1.192/26

```



Each contains:



```text

64 total addresses

62 traditional usable host addresses

```



\---



\# Block Size



A useful subnetting shortcut is:



```text

256 - subnet-mask value

```



For `/26`:



```text

Subnet mask:

255.255.255.192

```



Calculate:



```text

256 - 192 = 64

```



Therefore the subnet boundaries occur every 64 addresses:



```text

0

64

128

192

```



\---



\# /27 Example



Subnet mask:



```text

255.255.255.224

```



Block size:



```text

256 - 224 = 32

```



Subnet boundaries:



```text

0

32

64

96

128

160

192

224

```



Each `/27` contains 32 total addresses.



\---



\# Network Address



The network address identifies the subnet itself.



Example:



```text

10.1.30.0/24

```



Here:



```text

10.1.30.0

```



is the network address.



It should not normally be assigned to a host.



\---



\# Broadcast Address



The broadcast address represents all hosts within a traditional IPv4 subnet.



For:



```text

10.1.30.0/24

```



the broadcast address is:



```text

10.1.30.255

```



\---



\# Default Gateway



A default gateway allows a host to communicate with destinations outside its local subnet.



Example:



```text

Host:

10.1.30.100



Gateway:

10.1.30.1

```



When the destination is outside:



```text

10.1.30.0/24

```



the host sends the traffic toward its gateway.



\---



\# Local vs Remote Destination



Suppose:



```text

Host:

10.1.30.100/24

```



Destination:



```text

10.1.30.20

```



This is local:



```text

Host

&#x20;↓

Switch

&#x20;↓

Destination

```



But:



```text

10.1.10.20

```



is on another subnet:



```text

Host

&#x20;↓

Default Gateway

&#x20;↓

Router / Firewall

&#x20;↓

Destination Network

```



\---



\# Private IPv4 Address Ranges



RFC 1918 defines private IPv4 address space.



```text

10.0.0.0/8



172.16.0.0/12



192.168.0.0/16

```



These addresses are commonly used internally and are not globally routed on the public Internet.



The lab uses addresses from:



```text

10.0.0.0/8

```



\---



\# VLAN and Subnet Relationship



A common design uses one IP subnet per VLAN.



Example:



```text

VLAN 10

10.1.10.0/24



VLAN 20

10.1.20.0/24



VLAN 30

10.1.30.0/24

```



This makes routing and firewall policy easier to understand and manage.



\---



\# Why Not Put Every Device in One Subnet?



A large flat network can create:



```text

Large broadcast domains

Poor segmentation

More lateral connectivity

Harder troubleshooting

Less granular firewall control

```



Using multiple subnets and VLANs creates clearer security boundaries.



\---



\# Subnetting and Security



Subnetting itself is not a firewall.



However, it enables security architecture such as:



```text

User Network

&#x20;    |

&#x20;    ↓

Firewall

&#x20;    |

&#x20;    ↓

Server Network

```



Firewall rules can then control which traffic is permitted between networks.



\---



\# DHCP Scope



DHCP configuration must match the subnet.



Example:



```text

Network:

10.1.30.0/24



Gateway:

10.1.30.1



DHCP Pool:

10.1.30.100 - 10.1.30.200

```



Addresses outside the DHCP pool can be reserved for infrastructure or static assignments where appropriate.



\---



\# Static Addressing



Infrastructure systems often benefit from predictable addressing.



Examples include:



```text

Firewall

Hypervisor

Domain Controller

Syslog Server

Network Devices

```



Example:



```text

Syslog Server

10.1.30.100/24

```



Static addressing should be planned carefully to avoid DHCP conflicts.



\---



\# Troubleshooting Incorrect Subnet Configuration



Suppose:



```text

Host:

10.1.30.100



Mask:

255.255.255.0



Gateway:

10.1.10.1

```



The gateway is not in the host's `/24` subnet.



This configuration would normally cause connectivity problems.



Correct example:



```text

Host:

10.1.30.100



Mask:

255.255.255.0



Gateway:

10.1.30.1

```



\---



\# Windows Network Configuration



Display configuration:



```powershell

ipconfig /all

```



Display routing table:



```powershell

route print

```



Test gateway:



```powershell

ping <GATEWAY-IP>

```



\---



\# Linux Network Configuration



Display addresses:



```bash

ip addr

```



Display routes:



```bash

ip route

```



Test gateway:



```bash

ping <GATEWAY-IP>

```



\---



\# Determine the Local Network



For:



```text

10.1.30.100/24

```



the network is:



```text

10.1.30.0/24

```



For:



```text

192.168.1.140/25

```



the address falls inside:



```text

192.168.1.128/25

```



because the `/25` boundaries are:



```text

192.168.1.0

192.168.1.128

```



\---



\# Troubleshooting Workflow



When a host cannot communicate:



```text

Check IP Address

&#x20;     ↓

Check Subnet Mask

&#x20;     ↓

Check Network

&#x20;     ↓

Check Default Gateway

&#x20;     ↓

Ping Gateway

&#x20;     ↓

Check Routing

&#x20;     ↓

Check Firewall

&#x20;     ↓

Check DNS

```



This helps distinguish addressing problems from higher-layer issues.



\---



\# Common Subnetting Mistakes



```text

Incorrect subnet mask

Incorrect default gateway

Duplicate IP address

Host assigned to wrong subnet

DHCP scope from wrong VLAN

Incorrect VLAN/subnet mapping

Overlapping networks

Using network address as host address

Using broadcast address as host address

```



\---



\# Overlapping Networks



Networks should be planned so they do not unintentionally overlap.



For example:



```text

10.1.30.0/24

```



is contained within:



```text

10.1.30.0/23

```



Using overlapping networks in different parts of an environment can create confusing routing behaviour.



\---



\# Quick CIDR Reference



```text

/24 = 256 addresses

/25 = 128 addresses

/26 = 64 addresses

/27 = 32 addresses

/28 = 16 addresses

/29 = 8 addresses

/30 = 4 addresses

```



Traditional usable-host calculation:



```text

Total Addresses - 2

```



for ordinary IPv4 subnets where network and broadcast addresses are reserved.



\---



\# Security Considerations



\- Plan IP ranges before deploying VLANs.

\- Avoid overlapping subnets.

\- Separate management and user networks where appropriate.

\- Apply firewall policy between security zones.

\- Document static assignments.

\- Avoid exposing sensitive production addressing publicly.

\- Use sanitised/example addresses when publishing network documentation if necessary.



\---



\# Validation Checklist



```text

\[ ] Correct IP address

\[ ] Correct subnet mask

\[ ] Correct VLAN

\[ ] Correct default gateway

\[ ] No duplicate IP

\[ ] DHCP scope correct

\[ ] Gateway reachable

\[ ] Route exists

\[ ] Firewall permits required traffic

\[ ] DNS works after IP connectivity

```



\---



\# Lessons Learned



\- A subnet defines which IP addresses belong to the same logical network.

\- CIDR notation identifies the size of the network prefix.

\- Hosts in different subnets require Layer 3 routing to communicate.

\- VLANs and IP subnets work together to create logical network segmentation.

\- The default gateway is used when a destination is outside the local subnet.

\- Subnetting enables better network organisation and more granular security policy.

\- Incorrect masks and gateways can appear to be firewall or DNS problems.

\- Testing the local gateway is an effective first step when troubleshooting connectivity.

