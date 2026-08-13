\# Cisco Switch Configuration



\## Overview



This document covers the Cisco switch configuration used to support network segmentation within the lab environment.



The switch provides Layer 2 connectivity between:



\- pfSense firewall

\- VMware ESXi infrastructure

\- Windows and Linux systems

\- Management devices

\- Multiple VLANs



The configuration demonstrates practical use of:



```text

VLANs

Access Ports

802.1Q Trunking

Native VLANs

VLAN Membership

Interface Configuration

Switch Verification

Network Troubleshooting

```



\---



\# Lab Network Design



The network uses VLAN segmentation to separate different systems and traffic.



Example:



```text

&#x20;                   Internet

&#x20;                      |

&#x20;                   pfSense

&#x20;                      |

&#x20;                   802.1Q

&#x20;                    Trunk

&#x20;                      |

&#x20;                Cisco Switch

&#x20;                /     |     \\

&#x20;               /      |      \\

&#x20;          VLAN 10  VLAN 20  VLAN 30

&#x20;             |        |        |

&#x20;         Clients    Lab      Servers /

&#x20;                             Management

```



The exact purpose of each VLAN can be changed as the lab develops.



\---



\# Why VLANs Are Used



Without VLAN segmentation, systems may exist within the same broadcast domain.



Example:



```text

Flat Network



PC

&#x20;|

Server

&#x20;|

Hypervisor

&#x20;|

Management

&#x20;|

Other Devices

```



VLANs allow the network to be logically separated:



```text

VLAN 10

VLAN 20

VLAN 30

```



Benefits include:



```text

Network segmentation

Reduced broadcast domains

Improved security

Traffic separation

Better troubleshooting

Policy enforcement

```



\---



\# Display VLANs



To display configured VLANs:



```cisco

show vlan brief

```



This can show:



```text

VLAN ID

VLAN Name

Status

Assigned Ports

```



\---



\# Create a VLAN



Enter configuration mode:



```cisco

enable

configure terminal

```



Create VLAN 10:



```cisco

vlan 10

&#x20;name VLAN10

```



Create VLAN 20:



```cisco

vlan 20

&#x20;name VLAN20

```



Create VLAN 30:



```cisco

vlan 30

&#x20;name VLAN30

```



Exit:



```cisco

end

```



Verify:



```cisco

show vlan brief

```



\---



\# Access Ports



An access port normally carries traffic for a single VLAN.



Example:



```text

PC

&#x20;|

Access Port

&#x20;|

VLAN 10

```



Configure an access port:



```cisco

configure terminal



interface GigabitEthernet0/2

&#x20;switchport mode access

&#x20;switchport access vlan 10

&#x20;no shutdown



end

```



Verify:



```cisco

show interfaces status

```



\---



\# Assign a Port to VLAN 30



Example:



```cisco

configure terminal



interface GigabitEthernet0/3

&#x20;switchport mode access

&#x20;switchport access vlan 30

&#x20;no shutdown



end

```



The connected device is now associated with VLAN 30.



\---



\# Trunk Ports



A trunk can carry multiple VLANs over a single physical connection.



Example:



```text

&#x20;              VLAN 10

&#x20;                 \\

&#x20;                  \\

pfSense ===== Cisco Switch ===== ESXi

&#x20;                  /

&#x20;                 /

&#x20;              VLAN 30

```



The trunk uses VLAN tagging to identify traffic.



\---



\# Configure a Trunk



Example:



```cisco

configure terminal



interface GigabitEthernet0/1

&#x20;switchport mode trunk

&#x20;switchport trunk allowed vlan 10,20,30

&#x20;no shutdown



end

```



This allows:



```text

VLAN 10

VLAN 20

VLAN 30

```



across the trunk.



\---



\# Verify Trunk Configuration



```cisco

show interfaces trunk

```



Check:



```text

Port

Mode

Encapsulation

Native VLAN

Allowed VLANs

Active VLANs

Forwarding VLANs

```



\---



\# Allowed VLANs



Restricting the VLANs permitted across a trunk is preferable to unnecessarily carrying every VLAN.



Example:



```cisco

switchport trunk allowed vlan 10,20,30

```



Conceptually:



```text

Trunk

&#x20;|

&#x20;+--- VLAN 10

&#x20;|

&#x20;+--- VLAN 20

&#x20;|

&#x20;+--- VLAN 30

```



\---



\# Native VLAN



802.1Q trunks can have a native VLAN.



Native VLAN traffic may be transmitted untagged depending on the configuration.



Example:



```cisco

switchport trunk native vlan 999

```



Both sides of the trunk should have compatible native VLAN configuration.



A mismatch can cause connectivity and security problems.



\---



\# Native VLAN Security



Where supported by the design, avoid using the default VLAN unnecessarily for management or user traffic.



A dedicated unused native VLAN may be used.



Example:



```text

VLAN 999

```



The exact design depends on the environment.



\---



\# ESXi Connectivity



The ESXi host can connect to the Cisco switch through either:



```text

Access port

```



or:



```text

Trunk port

```



depending on how VMware networking is configured.



For multiple VM VLANs:



```text

Cisco Switch

&#x20;     |

&#x20;  Trunk

&#x20;     |

&#x20;  ESXi Host

&#x20;     |

Virtual Switch

&#x20;     |

Port Groups

&#x20;  /   |   \\

&#x20;10   20   30

```



\---



\# pfSense Connectivity



pfSense can provide routing between VLANs.



Conceptually:



```text

VLAN 10 ─┐

VLAN 20 ─┼── Cisco Trunk ── pfSense

VLAN 30 ─┘

```



pfSense VLAN interfaces then provide Layer 3 gateways and firewall policies.



\---



\# Inter-VLAN Routing



A Layer 2 switch separates VLAN traffic but does not necessarily route traffic between VLANs.



In this lab:



```text

Device VLAN

&#x20;    ↓

Cisco Switch

&#x20;    ↓

Trunk

&#x20;    ↓

pfSense

&#x20;    ↓

Firewall Rules

&#x20;    ↓

Destination VLAN

```



pfSense controls whether communication between VLANs is permitted.



\---



\# Example VLAN Gateways



Example design:



```text

VLAN 10

10.1.10.0/24



Gateway

10.1.10.254

```



and:



```text

VLAN 30

10.1.30.0/24



Gateway

10.1.30.1

```



The gateway addresses are configured on the routing/firewall device rather than a purely Layer 2 access switch.



\---



\# Display Interface Status



```cisco

show interfaces status

```



Useful for checking:



```text

Connected ports

VLAN assignment

Duplex

Speed

Interface state

```



\---



\# Display Running Configuration



```cisco

show running-config

```



For a specific interface:



```cisco

show running-config interface GigabitEthernet0/1

```



Command support can vary by Cisco platform and IOS version.



\---



\# Display Interface Configuration



```cisco

show interfaces GigabitEthernet0/1

```



Useful for checking:



```text

Interface state

Line protocol

Errors

Packets

Speed

Duplex

```



\---



\# Check MAC Address Table



```cisco

show mac address-table

```



This helps determine which switch port has learned a device's MAC address.



Example troubleshooting path:



```text

Device

&#x20; ↓

MAC Address

&#x20; ↓

Switch MAC Table

&#x20; ↓

Physical Port

&#x20; ↓

VLAN

```



\---



\# Check MAC Addresses for a VLAN



```cisco

show mac address-table vlan 30

```



This can help confirm that devices are appearing in the expected VLAN.



\---



\# Interface Errors



Check:



```cisco

show interfaces

```



Look for:



```text

Input errors

CRC errors

Drops

Collisions

Interface resets

```



Physical-layer problems can sometimes appear to be VLAN or firewall problems.



\---



\# Ping Testing



After switch configuration, test connectivity from the connected endpoint.



Example:



```text

PC

&#x20;↓

Default Gateway

&#x20;↓

Other permitted network

&#x20;↓

Internet

```



On Windows:



```powershell

ping <DEFAULT-GATEWAY>

```



On Linux:



```bash

ping <DEFAULT-GATEWAY>

```



\---



\# Troubleshooting VLAN Connectivity



If a device cannot communicate:



```text

1\. Check physical link

2\. Check switch port

3\. Check access VLAN

4\. Check trunk

5\. Check allowed VLAN list

6\. Check VLAN exists

7\. Check device IP

8\. Check subnet mask

9\. Check default gateway

10\. Check pfSense interface

11\. Check firewall rules

```



\---



\# Example Troubleshooting Commands



```cisco

show vlan brief

```



```cisco

show interfaces trunk

```



```cisco

show interfaces status

```



```cisco

show mac address-table

```



```cisco

show running-config

```



Together these provide a useful first view of the switching configuration.



\---



\# Troubleshooting a Trunk



If a VLAN works on one port but not across a trunk, check:



```text

Does the VLAN exist?



Is the interface actually trunking?



Is the VLAN allowed?



Is the VLAN active?



Is the native VLAN correct?



Is the configuration compatible at both ends?

```



Commands:



```cisco

show interfaces trunk

```



and:



```cisco

show vlan brief

```



\---



\# Example Problem



Suppose VLAN 30 cannot reach pfSense.



Troubleshooting flow:



```text

Endpoint

&#x20;  ↓

Correct IP?

&#x20;  ↓

Correct VLAN?

&#x20;  ↓

Switch port?

&#x20;  ↓

VLAN 30 exists?

&#x20;  ↓

VLAN 30 allowed on trunk?

&#x20;  ↓

pfSense VLAN 30 configured?

&#x20;  ↓

Gateway configured?

&#x20;  ↓

Firewall rule permits traffic?

```



This avoids immediately assuming the firewall is responsible.



\---



\# Save Configuration



After validating a configuration, save it according to the Cisco platform.



Common IOS command:



```cisco

copy running-config startup-config

```



or:



```cisco

write memory

```



This prevents configuration loss after a reboot.



\---



\# Running vs Startup Configuration



```text

Running Configuration

&#x20;       =

Current active configuration



Startup Configuration

&#x20;       =

Configuration loaded after reboot

```



A configuration can work correctly but still be lost if it was never saved.



\---



\# Useful Cisco Commands



```text

show vlan brief

show interfaces status

show interfaces trunk

show mac address-table

show running-config

show startup-config

show ip interface brief

```



Not every command is applicable to every switch model or Layer 2 configuration.



\---



\# Security Considerations



\- Disable unused switch ports where appropriate.

\- Avoid using the default VLAN unnecessarily.

\- Restrict trunk VLANs to those actually required.

\- Protect management interfaces.

\- Use secure management protocols such as SSH rather than Telnet.

\- Use strong administrative authentication.

\- Keep switch firmware supported and updated where possible.

\- Document VLAN and port assignments.

\- Back up switch configuration.

\- Do not publish passwords, SNMP community strings, public IP addresses, or other secrets to GitHub.



\---



\# Lab Validation Checklist



```text

\[ ] VLANs created

\[ ] Access ports assigned correctly

\[ ] Trunk configured

\[ ] Required VLANs allowed

\[ ] Native VLAN checked

\[ ] ESXi connectivity confirmed

\[ ] pfSense connectivity confirmed

\[ ] Default gateways reachable

\[ ] Inter-VLAN policy tested

\[ ] MAC addresses learned

\[ ] Configuration saved

```



\---



\# Lessons Learned



\- VLAN configuration must be consistent across switches, firewalls, and hypervisors.

\- An access port normally belongs to one VLAN, while a trunk carries multiple VLANs.

\- A VLAN must be allowed across the trunk before its traffic can traverse that link.

\- Native VLAN mismatches can cause unexpected connectivity problems.

\- `show interfaces trunk` and `show vlan brief` are valuable first troubleshooting commands.

\- The MAC address table can help identify where a device is physically connected.

\- VLAN connectivity problems should be investigated layer by layer rather than immediately blamed on the firewall.

\- Configuration should be saved after successful testing.

\- Network segmentation becomes significantly more useful when combined with firewall policy between VLANs.

