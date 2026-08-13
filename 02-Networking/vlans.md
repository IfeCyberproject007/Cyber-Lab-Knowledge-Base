\# VLANs – Network Segmentation



\## Overview



A Virtual Local Area Network (VLAN) allows a physical network to be logically divided into separate Layer 2 broadcast domains.



VLANs are used in the lab to provide network segmentation between different systems and services while allowing the same physical switching infrastructure to be shared.



The lab uses VLANs across:



```text

Cisco Switch

pfSense Firewall

VMware ESXi

Windows Servers

Linux Servers

Client Devices

```



\---



\# Why Use VLANs?



Without VLANs, devices connected to the same switch may exist within the same broadcast domain.



Example:



```text

&#x20;            Flat Network



&#x20;                Switch

&#x20;         \_\_\_\_\_\_\_\_\_|\_\_\_\_\_\_\_\_\_

&#x20;        |         |         |

&#x20;       PC       Server    ESXi

```



VLANs logically separate the environment:



```text

&#x20;                Cisco Switch

&#x20;               /      |      \\

&#x20;              /       |       \\

&#x20;         VLAN 10   VLAN 20   VLAN 30

&#x20;            |         |         |

&#x20;         Clients     Lab      Servers /

&#x20;                              Management

```



This provides better:



```text

Segmentation

Security

Traffic control

Troubleshooting

Network organisation

Policy enforcement

```



\---



\# VLAN IDs



VLANs are identified using a VLAN ID.



Examples:



```text

VLAN 10

VLAN 20

VLAN 30

```



The same VLAN ID must be understood consistently by the devices carrying that VLAN.



\---



\# Lab VLAN Structure



The lab uses multiple VLANs to separate systems and infrastructure.



Example:



| VLAN | Example Network | Purpose |

|---|---|---|

| VLAN 10 | `10.1.10.0/24` | LAN / Client devices |

| VLAN 20 | `10.1.20.0/24` | Lab / segmented systems |

| VLAN 30 | `10.1.30.0/24` | Servers / Management |



The exact role of a VLAN can evolve as the lab develops.



\---



\# Layer 2 Segmentation



VLANs operate primarily at Layer 2.



Two devices connected to the same physical switch can belong to completely different logical networks.



Example:



```text

PC-A

&#x20;|

Port Gi0/2

&#x20;|

VLAN 10

```



and:



```text

Server-A

&#x20;|

Port Gi0/3

&#x20;|

VLAN 30

```



Although both devices use the same physical switch, they belong to different broadcast domains.



\---



\# Access Ports



An access port normally carries traffic for one VLAN.



Example:



```text

Windows PC

&#x20;   |

&#x20;   |

Cisco Access Port

&#x20;   |

&#x20;VLAN 10

```



Cisco example:



```cisco

interface GigabitEthernet0/2

&#x20;switchport mode access

&#x20;switchport access vlan 10

&#x20;no shutdown

```



\---



\# Trunk Ports



A trunk carries multiple VLANs over the same physical link.



Example:



```text

VLAN 10 ─┐

VLAN 20 ─┼── Trunk ── pfSense

VLAN 30 ─┘

```



Cisco example:



```cisco

interface GigabitEthernet0/1

&#x20;switchport mode trunk

&#x20;switchport trunk allowed vlan 10,20,30

```



\---



\# 802.1Q VLAN Tagging



802.1Q is commonly used to identify VLAN traffic across trunk links.



Conceptually:



```text

Ethernet Frame

&#x20;     +

802.1Q VLAN Tag

&#x20;     |

&#x20;     +---- VLAN ID

```



A switch can use the tag to determine which VLAN the frame belongs to.



\---



\# Tagged and Untagged Traffic



On an access port, traffic is normally presented to the endpoint without an 802.1Q tag.



```text

Endpoint

&#x20;  |

Untagged

&#x20;  |

Access Port

&#x20;  |

VLAN 10

```



Across a trunk:



```text

Switch

&#x20;  |

Tagged VLAN 10

Tagged VLAN 20

Tagged VLAN 30

&#x20;  |

pfSense / ESXi

```



The receiving device must be configured to understand those VLAN tags.



\---



\# Native VLAN



A trunk can have a native VLAN.



Traffic belonging to the native VLAN may be transmitted untagged depending on the configuration.



Example:



```cisco

switchport trunk native vlan 999

```



Both ends of a trunk should use compatible native VLAN settings.



A native VLAN mismatch can cause:



```text

Unexpected connectivity

Incorrect VLAN placement

Security concerns

Troubleshooting confusion

```



\---



\# Allowed VLANs



A trunk does not need to carry every VLAN.



Example:



```cisco

switchport trunk allowed vlan 10,20,30

```



This restricts the trunk to:



```text

10

20

30

```



Only required VLANs should generally be allowed.



\---



\# VLANs and pfSense



pfSense provides routing and firewall policy between VLANs.



Conceptually:



```text

&#x20;                  pfSense

&#x20;                 /   |   \\

&#x20;                /    |    \\

&#x20;            VLAN10 VLAN20 VLAN30

&#x20;                \\    |    /

&#x20;                 \\   |   /

&#x20;                   Trunk

&#x20;                     |

&#x20;                Cisco Switch

```



Each pfSense VLAN interface can have:



```text

IP address

Subnet

DHCP service

Firewall rules

DNS configuration

Gateway functionality

```



\---



\# Example pfSense VLAN Interface



For VLAN 30:



```text

VLAN ID:

30



Network:

10.1.30.0/24



Gateway:

10.1.30.1

```



A host in that network could use:



```text

IP:

10.1.30.100



Subnet:

255.255.255.0



Gateway:

10.1.30.1

```



\---



\# Inter-VLAN Routing



Devices in different VLANs cannot communicate directly at Layer 2.



Traffic must pass through a Layer 3 device.



In this lab:



```text

VLAN 10 Device

&#x20;     |

Cisco Switch

&#x20;     |

&#x20;  Trunk

&#x20;     |

&#x20;  pfSense

&#x20;     |

Firewall Policy

&#x20;     |

&#x20;  pfSense

&#x20;     |

&#x20;  Trunk

&#x20;     |

Cisco Switch

&#x20;     |

VLAN 30 Device

```



This gives pfSense control over communication between VLANs.



\---



\# VLAN Firewall Policy



Segmentation is most useful when combined with firewall rules.



For example:



```text

VLAN 10

&#x20;  |

&#x20;  | Allow HTTPS

&#x20;  v

VLAN 30 Server

```



while:



```text

VLAN 10

&#x20;  |

&#x20;  | Block unnecessary management access

&#x20;  X

VLAN 30 Management Interface

```



This follows the principle of allowing only required communication.



\---



\# VLANs and ESXi



VMware ESXi can carry multiple VLANs through a trunk connection.



Conceptually:



```text

Cisco Switch

&#x20;    |

&#x20;  Trunk

&#x20;    |

ESXi Physical NIC

&#x20;    |

vSwitch / Distributed Switch

&#x20;    |

&#x20; Port Groups

&#x20;  /   |   \\

&#x20; /    |    \\

10    20    30

```



Virtual machines can then be connected to the appropriate port group.



\---



\# ESXi Port Groups



Example:



```text

Port Group: VLAN10

VLAN ID: 10



Port Group: VLAN20

VLAN ID: 20



Port Group: VLAN30

VLAN ID: 30

```



The physical switch trunk must allow the corresponding VLANs.



\---



\# End-to-End VLAN Configuration



For a VLAN to work correctly, configuration may be required across several devices.



Example for VLAN 30:



```text

VLAN 30 created on Cisco

&#x20;         ↓

VLAN 30 allowed on trunk

&#x20;         ↓

pfSense VLAN 30 interface

&#x20;         ↓

Gateway configured

&#x20;         ↓

Firewall policy configured

&#x20;         ↓

ESXi VLAN 30 port group

&#x20;         ↓

VM connected

&#x20;         ↓

Correct IP configuration

```



A mistake at any point can break connectivity.



\---



\# Verify VLANs on Cisco



```cisco

show vlan brief

```



This shows:



```text

VLAN ID

Name

Status

Access ports

```



\---



\# Verify Trunk



```cisco

show interfaces trunk

```



Check that the required VLAN appears under the allowed and forwarding VLAN lists.



\---



\# Verify MAC Learning



```cisco

show mac address-table

```



For a particular VLAN:



```cisco

show mac address-table vlan 30

```



This helps confirm that devices are being learned on the expected VLAN.



\---



\# Test the Gateway



From a VLAN 30 host:



```bash

ping 10.1.30.1

```



If the gateway cannot be reached, investigate the local VLAN path before troubleshooting Internet access.



\---



\# Layer-by-Layer Troubleshooting



Use:



```text

Physical Link

&#x20;    ↓

Switch Port

&#x20;    ↓

Access VLAN / Trunk

&#x20;    ↓

VLAN Tag

&#x20;    ↓

pfSense Interface

&#x20;    ↓

IP Configuration

&#x20;    ↓

Firewall Rule

&#x20;    ↓

Routing

&#x20;    ↓

DNS

```



This makes troubleshooting much more systematic.



\---



\# Common VLAN Problems



\## VLAN Does Not Exist



Check:



```cisco

show vlan brief

```



\---



\## VLAN Missing from Trunk



Check:



```cisco

show interfaces trunk

```



If VLAN 30 is required but the trunk only allows:



```text

10,20

```



VLAN 30 traffic will not traverse that trunk.



\---



\## Wrong Access VLAN



A device intended for VLAN 10 may accidentally be connected to a port assigned to VLAN 30.



Check the switch interface configuration.



\---



\## Incorrect VLAN Tag



If ESXi expects VLAN 30 but the switch or port group is configured differently, connectivity can fail.



\---



\## Incorrect Gateway



Example:



```text

Host:

10.1.30.100/24



Correct Gateway:

10.1.30.1

```



A gateway from another VLAN would be incorrect.



\---



\## Firewall Blocking Inter-VLAN Traffic



Successful gateway connectivity does not automatically mean another VLAN is reachable.



Check pfSense firewall rules.



\---



\# DHCP and VLANs



Each VLAN can have its own DHCP scope.



Example:



```text

VLAN 10

10.1.10.0/24



VLAN 20

10.1.20.0/24



VLAN 30

10.1.30.0/24

```



A client should receive an address belonging to its own VLAN.



If a VLAN 30 device receives an unexpected subnet, investigate:



```text

Switch port assignment

VLAN tagging

DHCP configuration

Interface configuration

```



\---



\# DNS and VLANs



After basic IP connectivity works, DNS should be tested separately.



First:



```bash

ping 8.8.8.8

```



Then:



```bash

nslookup microsoft.com

```



If the IP test succeeds but the hostname lookup fails, the issue is more likely DNS than VLAN connectivity.



\---



\# VLAN Security Benefits



VLANs can help reduce unnecessary direct communication between systems.



Example security zones:



```text

User Devices

&#x20;    |

&#x20;    X

Management Systems

```



Communication can then be explicitly permitted through firewall policy where required.



However:



```text

VLAN != Firewall

```



A VLAN provides segmentation, while the firewall enforces Layer 3/4 security policy between those segments.



\---



\# Management Network



Infrastructure management interfaces can be placed in a dedicated network.



Examples include:



```text

ESXi management

vCenter

Network infrastructure

Administrative services

```



Access to management networks should be restricted to authorised systems and users.



\---



\# Security Considerations



\- Do not rely on VLANs alone as the security control.

\- Use firewall policy between security zones.

\- Restrict management VLAN access.

\- Avoid unnecessary VLANs on trunks.

\- Keep native VLAN configuration consistent.

\- Disable unused switch ports where appropriate.

\- Document VLAN IDs and purposes.

\- Avoid publishing sensitive production network information publicly.

\- Use example or sanitised addresses in public GitHub documentation where necessary.



\---



\# Validation Checklist



```text

\[ ] VLAN exists on switch

\[ ] Correct access port configured

\[ ] Trunk operational

\[ ] VLAN allowed across trunk

\[ ] Native VLAN checked

\[ ] pfSense VLAN interface configured

\[ ] Gateway reachable

\[ ] DHCP correct

\[ ] ESXi port group correct

\[ ] Firewall policy correct

\[ ] Inter-VLAN communication tested

\[ ] DNS tested

\[ ] Internet connectivity tested

```



\---



\# Troubleshooting Commands



Cisco:



```cisco

show vlan brief

show interfaces trunk

show interfaces status

show mac address-table

show running-config

```



Linux:



```bash

ip addr

ip route

ip neigh

ping <GATEWAY>

```



Windows:



```powershell

ipconfig /all

route print

arp -a

ping <GATEWAY>

```



\---



\# Lessons Learned



\- VLANs provide logical segmentation over shared physical infrastructure.

\- Access ports normally carry one VLAN, while trunks carry multiple VLANs.

\- VLAN configuration must be consistent between the switch, firewall and hypervisor.

\- A VLAN missing from an allowed trunk list can cause complete loss of connectivity for that segment.

\- pfSense provides routing and firewall enforcement between VLANs in the lab.

\- ESXi port-group VLAN IDs must correspond with the physical switch configuration.

\- Testing the local gateway first helps separate VLAN problems from routing, DNS and Internet problems.

\- Troubleshooting VLANs layer by layer is more effective than changing several configurations at once.

