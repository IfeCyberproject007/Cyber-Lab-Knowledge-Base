\# Linux Firewall – firewalld



\## Overview



`firewalld` is a firewall management service commonly used on Red Hat Enterprise Linux.



It provides a structured way to control network traffic using:



\- Zones

\- Services

\- Ports

\- Protocols

\- Interfaces

\- Source networks

\- Rich rules



In the lab, `firewalld` is particularly important on the RHEL Syslog server receiving firewall logs from pfSense before forwarding telemetry through Azure Monitor Agent to Microsoft Sentinel.



```text

pfSense

&#x20;  |

&#x20;  | Syslog UDP/TCP 514

&#x20;  v

RHEL Firewall

&#x20;  |

&#x20;  v

rsyslog

&#x20;  |

&#x20;  v

Azure Monitor Agent

&#x20;  |

&#x20;  v

Microsoft Sentinel

```



\---



\# Check firewalld Status



Check whether the service is running:



```bash

systemctl status firewalld

```



Quick check:



```bash

firewall-cmd --state

```



Expected result when running:



```text

running

```



\---



\# Start firewalld



```bash

sudo systemctl start firewalld

```



\---



\# Stop firewalld



```bash

sudo systemctl stop firewalld

```



Stopping the firewall removes an important security control and should only be done when specifically required and understood.



\---



\# Restart firewalld



```bash

sudo systemctl restart firewalld

```



\---



\# Enable firewalld at Boot



```bash

sudo systemctl enable firewalld

```



Check:



```bash

systemctl is-enabled firewalld

```



\---



\# Zones



`firewalld` uses zones to represent different levels of trust.



Common zones include:



```text

drop

block

public

external

dmz

work

home

internal

trusted

```



The exact zones available can be displayed with:



```bash

firewall-cmd --get-zones

```



\---



\# Active Zones



Display active zones:



```bash

firewall-cmd --get-active-zones

```



Example:



```text

public

&#x20; interfaces: ens192

```



This means:



```text

Interface ens192

&#x20;      ↓

Public Zone

```



\---



\# Default Zone



Check:



```bash

firewall-cmd --get-default-zone

```



Example:



```text

public

```



\---



\# Display Zone Configuration



```bash

sudo firewall-cmd --list-all

```



For a particular zone:



```bash

sudo firewall-cmd --zone=public --list-all

```



This can show:



```text

Interfaces

Sources

Services

Ports

Protocols

Forwarding

Rich rules

```



\---



\# Lab Interface



The RHEL Syslog server uses the network interface:



```text

ens192

```



Check:



```bash

ip addr show ens192

```



Check which firewall zone contains it:



```bash

firewall-cmd --get-active-zones

```



\---



\# Services



`firewalld` provides predefined service definitions.



List available services:



```bash

firewall-cmd --get-services

```



Examples may include:



```text

ssh

http

https

dhcp

dns

cockpit

```



\---



\# Display Allowed Services



```bash

firewall-cmd --list-services

```



For the public zone:



```bash

firewall-cmd --zone=public --list-services

```



\---



\# Allow a Service Temporarily



Example:



```bash

sudo firewall-cmd --zone=public --add-service=https

```



This changes the runtime configuration.



\---



\# Allow a Service Permanently



```bash

sudo firewall-cmd --zone=public --add-service=https --permanent

```



Then reload:



```bash

sudo firewall-cmd --reload

```



\---



\# Remove a Service



Runtime:



```bash

sudo firewall-cmd --zone=public --remove-service=https

```



Permanent:



```bash

sudo firewall-cmd --zone=public --remove-service=https --permanent

```



Then:



```bash

sudo firewall-cmd --reload

```



\---



\# Runtime vs Permanent Configuration



An important `firewalld` concept is:



```text

Runtime Configuration

&#x20;       =

Current active configuration

```



and:



```text

Permanent Configuration

&#x20;       =

Configuration retained after reload/reboot

```



A rule added without:



```text

\--permanent

```



may disappear after a reload or reboot.



\---



\# Display Permanent Configuration



```bash

sudo firewall-cmd --permanent --list-all

```



Compare this with:



```bash

sudo firewall-cmd --list-all

```



This can identify differences between runtime and persistent rules.



\---



\# Allow a Port



Syntax:



```bash

sudo firewall-cmd --zone=public --add-port=<PORT>/<PROTOCOL>

```



Example:



```bash

sudo firewall-cmd --zone=public --add-port=514/udp

```



\---



\# Permanently Allow a Port



```bash

sudo firewall-cmd --zone=public --add-port=514/udp --permanent

```



Then:



```bash

sudo firewall-cmd --reload

```



\---



\# Syslog Firewall Configuration



Traditional Syslog commonly uses:



```text

UDP 514

```



or:



```text

TCP 514

```



For the RHEL Syslog collector:



```bash

sudo firewall-cmd --zone=public --add-port=514/udp --permanent

```



and, if TCP Syslog is required:



```bash

sudo firewall-cmd --zone=public --add-port=514/tcp --permanent

```



Reload:



```bash

sudo firewall-cmd --reload

```



\---



\# Verify Syslog Ports



```bash

sudo firewall-cmd --zone=public --list-ports

```



Expected configuration may include:



```text

514/udp

514/tcp

```



depending on the lab requirements.



\---



\# Firewall vs Listening Service



Allowing a port through the firewall does \*\*not\*\* mean an application is listening on that port.



These are separate checks.



Firewall:



```bash

sudo firewall-cmd --list-ports

```



Service:



```bash

sudo ss -lunp | grep 514

```



For TCP:



```bash

sudo ss -ltnp | grep 514

```



Conceptually:



```text

Firewall permits 514

&#x20;       ↓

Is rsyslog listening?

&#x20;       ↓

Is traffic arriving?

&#x20;       ↓

Is rsyslog processing it?

```



\---



\# Verify Syslog Traffic



After allowing the port, use:



```bash

sudo tcpdump -ni ens192 port 514

```



For UDP only:



```bash

sudo tcpdump -ni ens192 udp port 514

```



This verifies whether packets are actually reaching the server.



\---



\# Lab Syslog Troubleshooting



The traffic path is:



```text

pfSense

10.1.30.1

&#x20;    |

&#x20;    | Syslog 514

&#x20;    v

RHEL

10.1.30.100

```



A useful capture is:



```bash

sudo tcpdump -ni ens192 host 10.1.30.1 and port 514

```



If packets appear, the network path to RHEL is working.



\---



\# End-to-End Validation



For the Syslog pipeline:



```text

pfSense

&#x20;  ↓

Network

&#x20;  ↓

firewalld

&#x20;  ↓

rsyslog

&#x20;  ↓

Local Log File

&#x20;  ↓

Azure Monitor Agent

&#x20;  ↓

Data Collection Rule

&#x20;  ↓

Log Analytics

&#x20;  ↓

Microsoft Sentinel

```



Validate each layer individually.



\---



\# Check Local Syslog File



Example:



```bash

sudo tail -f /var/log/network/remote.log

```



If packets appear in `tcpdump` but not in the log file, investigate:



```text

rsyslog configuration

File permissions

SELinux

rsyslog service

Filtering rules

```



\---



\# Check rsyslog



```bash

systemctl status rsyslog

```



Restart if required:



```bash

sudo systemctl restart rsyslog

```



\---



\# Remove a Port



Runtime:



```bash

sudo firewall-cmd --zone=public --remove-port=514/udp

```



Permanent:



```bash

sudo firewall-cmd --zone=public --remove-port=514/udp --permanent

```



Reload:



```bash

sudo firewall-cmd --reload

```



\---



\# Reload Firewall Configuration



```bash

sudo firewall-cmd --reload

```



A reload applies permanent configuration without requiring a full service restart.



After reloading, verify the required rules again.



\---



\# Check a Specific Port



```bash

sudo firewall-cmd --zone=public --query-port=514/udp

```



Possible response:



```text

yes

```



or:



```text

no

```



\---



\# Check a Service



```bash

sudo firewall-cmd --zone=public --query-service=ssh

```



\---



\# SSH Access



SSH commonly uses:



```text

TCP 22

```



Check whether the predefined service is allowed:



```bash

sudo firewall-cmd --zone=public --query-service=ssh

```



When administering a server remotely, firewall changes affecting SSH should be made carefully to avoid locking yourself out.



\---



\# Cockpit



RHEL may use Cockpit for web-based system administration.



Check whether the service is permitted:



```bash

sudo firewall-cmd --zone=public --query-service=cockpit

```



Only expose management services where required.



\---



\# Assign Interface to a Zone



Example:



```bash

sudo firewall-cmd --zone=public --change-interface=ens192

```



Permanent:



```bash

sudo firewall-cmd --zone=public --change-interface=ens192 --permanent

```



NetworkManager integration can also influence zone assignment on RHEL systems, so persistent interface configuration should be validated after changes.



\---



\# Source-Based Rules



A zone can also be associated with a source network.



Example:



```bash

sudo firewall-cmd --zone=internal --add-source=10.1.30.0/24

```



Permanent:



```bash

sudo firewall-cmd --zone=internal --add-source=10.1.30.0/24 --permanent

```



Use source-based configuration only when it matches the intended network design.



\---



\# Rich Rules



`firewalld` supports rich rules for more granular policy.



Example concept:



```text

Allow a particular source

&#x20;       ↓

Specific port

&#x20;       ↓

Specific protocol

```



Example:



```bash

sudo firewall-cmd --zone=public \\

&#x20; --add-rich-rule='rule family="ipv4" source address="10.1.30.1" port port="514" protocol="udp" accept'

```



This could restrict UDP Syslog to a specific source rather than allowing the port from every source reaching that zone.



\---



\# Permanent Rich Rule



```bash

sudo firewall-cmd --zone=public --permanent \\

&#x20; --add-rich-rule='rule family="ipv4" source address="10.1.30.1" port port="514" protocol="udp" accept'

```



Then:



```bash

sudo firewall-cmd --reload

```



\---



\# Display Rich Rules



```bash

sudo firewall-cmd --zone=public --list-rich-rules

```



\---



\# Least Privilege Firewall Policy



Instead of:



```text

Allow Everything

```



prefer:



```text

Allow only required:

Source

Destination

Protocol

Port

Service

```



For example:



```text

pfSense

&#x20;  |

&#x20;  | UDP 514

&#x20;  v

RHEL Syslog Collector

```



does not necessarily require unrelated inbound ports to be exposed.



\---



\# Troubleshooting Blocked Traffic



If a service cannot be reached:



```text

1\. Check IP configuration

2\. Check routing

3\. Check VLAN

4\. Check firewalld state

5\. Check active zone

6\. Check allowed service/port

7\. Check listening process

8\. Capture packets

9\. Check SELinux

10\. Check application logs

```



\---



\# Check Network Configuration



```bash

ip addr

```



and:



```bash

ip route

```



Verify that the server has the expected:



```text

IP address

Subnet

Default gateway

```



\---



\# Test Connectivity



Ping the gateway:



```bash

ping 10.1.30.1

```



If basic network connectivity fails, changing the host firewall may not solve the underlying problem.



\---



\# Test a TCP Port from Windows



From an authorised Windows system:



```powershell

Test-NetConnection <SERVER-IP> -Port <PORT>

```



Example:



```powershell

Test-NetConnection 10.1.30.100 -Port 22

```



This tests TCP connectivity.



\---



\# Packet Capture



If firewall configuration appears correct:



```bash

sudo tcpdump -ni ens192

```



Then narrow the capture:



```bash

sudo tcpdump -ni ens192 port 514

```



This answers:



```text

Are packets reaching the host?

```



\---



\# SELinux



RHEL also uses SELinux.



Check:



```bash

getenforce

```



or:



```bash

sestatus

```



Possible modes include:



```text

Enforcing

Permissive

Disabled

```



A connection problem may involve:



```text

firewalld

```



or:



```text

SELinux

```



or:



```text

Application configuration

```



These should not be treated as the same control.



\---



\# Do Not Disable Security Controls Immediately



When troubleshooting, avoid immediately using:



```bash

systemctl stop firewalld

```



or disabling SELinux simply to make an application work.



Instead identify:



```text

Which traffic is required?

Which port?

Which protocol?

Which source?

Which service?

Which policy is blocking it?

```



Then create the minimum required exception.



\---



\# Logging



Firewall logging can be useful when investigating dropped traffic.



`firewalld` supports logging mechanisms, but logging should be configured carefully because excessive logging can generate significant noise.



For example, review the current configuration and system logs before enabling broad denied-packet logging.



\---



\# firewalld and nftables



Modern RHEL versions commonly use `nftables` as the underlying packet-filtering framework while `firewalld` provides the management layer.



Conceptually:



```text

Administrator

&#x20;    ↓

firewall-cmd

&#x20;    ↓

firewalld

&#x20;    ↓

Underlying packet filtering

```



Where `firewalld` manages the firewall, rules should normally be changed through the supported `firewalld` interface rather than manually creating conflicting low-level rules.



\---



\# Common Firewall Problems



```text

Wrong zone

Wrong interface

Port missing

Wrong protocol

Runtime rule not permanent

Permanent rule not reloaded

Service not listening

Incorrect source restriction

Routing issue

VLAN issue

SELinux restriction

Application configuration issue

```



\---



\# Example – Syslog Not Arriving



Suppose pfSense logs are missing.



Check firewall:



```bash

sudo firewall-cmd --zone=public --query-port=514/udp

```



Check listening port:



```bash

sudo ss -lunp | grep 514

```



Capture:



```bash

sudo tcpdump -ni ens192 udp port 514

```



Check logs:



```bash

sudo tail -f /var/log/network/remote.log

```



This provides four different validation points.



\---



\# Example Diagnostic Logic



```text

Port allowed?

&#x20;  |

&#x20;  +-- NO → Check firewalld

&#x20;  |

&#x20;  +-- YES

&#x20;        ↓

Service listening?

&#x20;  |

&#x20;  +-- NO → Check rsyslog

&#x20;  |

&#x20;  +-- YES

&#x20;        ↓

Packets arriving?

&#x20;  |

&#x20;  +-- NO → Check network/pfSense/VLAN

&#x20;  |

&#x20;  +-- YES

&#x20;        ↓

Log file updating?

&#x20;  |

&#x20;  +-- NO → Check rsyslog/permissions/SELinux

&#x20;  |

&#x20;  +-- YES

&#x20;        ↓

Check AMA / Sentinel pipeline

```



\---



\# Useful Commands



```bash

firewall-cmd --state

```



```bash

firewall-cmd --get-active-zones

```



```bash

firewall-cmd --get-default-zone

```



```bash

sudo firewall-cmd --list-all

```



```bash

sudo firewall-cmd --list-services

```



```bash

sudo firewall-cmd --list-ports

```



```bash

sudo firewall-cmd --permanent --list-all

```



```bash

sudo firewall-cmd --reload

```



```bash

sudo firewall-cmd --query-port=514/udp

```



\---



\# Lab Validation Commands



Check firewall:



```bash

sudo firewall-cmd --zone=public --list-all

```



Check UDP Syslog:



```bash

sudo firewall-cmd --zone=public --query-port=514/udp

```



Check listening service:



```bash

sudo ss -lunp | grep 514

```



Capture traffic:



```bash

sudo tcpdump -ni ens192 port 514

```



Check rsyslog:



```bash

systemctl status rsyslog

```



Check local logs:



```bash

sudo tail -f /var/log/network/remote.log

```



\---



\# Security Checklist



```text

\[ ] firewalld enabled

\[ ] Correct zone assigned

\[ ] Required interfaces verified

\[ ] Only necessary services allowed

\[ ] Only necessary ports allowed

\[ ] TCP/UDP requirements understood

\[ ] Runtime and permanent rules consistent

\[ ] Management access restricted

\[ ] Syslog source restricted where appropriate

\[ ] Unnecessary rules removed

\[ ] SELinux considered

\[ ] Firewall changes documented

```



\---



\# GitHub Security



When documenting firewall configurations publicly, avoid publishing:



```text

Public management addresses

VPN secrets

Credentials

Private keys

Sensitive firewall policies

Production addressing

Authentication information

```



Use sanitised examples where required.



\---



\# Lessons Learned



\- `firewalld` controls host-level network access on RHEL systems.

\- Zones provide a structured way to apply different trust levels.

\- Runtime and permanent configurations are separate concepts.

\- Opening a firewall port does not mean an application is listening on that port.

\- `ss` can verify the listening service while `tcpdump` confirms whether packets reach the server.

\- UDP and TCP must be treated separately when creating port rules.

\- Syslog commonly uses port 514, but the actual transport must be confirmed.

\- SELinux and `firewalld` are separate security controls.

\- Firewall troubleshooting should be performed layer by layer rather than disabling security controls.

\- Least privilege should be applied by allowing only the traffic required for the service.

\- End-to-end validation is essential when troubleshooting a telemetry pipeline such as pfSense → RHEL → Azure Monitor Agent → Microsoft Sentinel.

