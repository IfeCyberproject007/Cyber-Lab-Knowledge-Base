\# Troubleshooting Syslog Not Received on RHEL



\## Overview



This document describes a structured troubleshooting process for situations where a Linux Syslog collector is not receiving expected logs from a network device.



The lab architecture uses pfSense to forward firewall logs to a RHEL 9 Syslog server.



```text

pfSense Firewall

&#x20;     ↓

UDP/TCP 514

&#x20;     ↓

Network / VLAN

&#x20;     ↓

RHEL Server

&#x20;     ↓

rsyslog

&#x20;     ↓

Local Log File

```



The RHEL Syslog collector uses:



```text

IP Address: 10.1.30.100

Interface: ens192

```



The objective is to determine whether the problem exists with:



```text

Sender

Network

Firewall

Listening Port

rsyslog

Log Routing

```



\---



\# Problem



Expected pfSense firewall events are not appearing on the RHEL Syslog collector.



For example:



```bash

sudo tail -f /var/log/pfsense.log

```



returns no new firewall events.



Before changing the rsyslog configuration, determine whether the packets are reaching the server.



\---



\# Step 1 – Verify RHEL Network Configuration



Check the network interface:



```bash

ip addr

```



Or:



```bash

ip addr show ens192

```



Confirm the expected address:



```text

10.1.30.100

```



Check interface status:



```bash

ip link show ens192

```



The interface should be:



```text

UP

```



\---



\# Step 2 – Verify Routing



Run:



```bash

ip route

```



Confirm:



```text

Connected network

Default gateway

Correct interface

```



Example lab network:



```text

10.1.30.0/24

```



Gateway:



```text

10.1.30.1

```



\---



\# Step 3 – Test Gateway Connectivity



Run:



```bash

ping 10.1.30.1

```



If this fails, investigate networking before troubleshooting rsyslog.



Possible causes include:



```text

Incorrect IP address

Incorrect subnet mask

Incorrect VLAN

Switch configuration

Gateway configuration

Firewall rules

Interface down

```



\---



\# Step 4 – Verify pfSense Remote Logging



On pfSense, confirm remote logging is configured.



Verify:



```text

Remote logging enabled

Destination = 10.1.30.100

Correct port

Correct protocol

Firewall events selected

```



Typical Syslog port:



```text

514

```



The sender and receiver must agree on the transport protocol.



For example:



```text

pfSense → UDP 514

RHEL    → UDP 514 listener

```



\---



\# Step 5 – Check Whether Packets Reach RHEL



This is one of the most important troubleshooting steps.



Run:



```bash

sudo tcpdump -ni ens192 port 514

```



Then generate network/firewall activity through pfSense.



If packets appear, the path is:



```text

pfSense

&#x20;  ↓

Network

&#x20;  ↓

RHEL NIC

&#x20;  ✓

```



This significantly narrows the problem.



\---



\# Filter by pfSense Address



If the pfSense interface communicating with the collector uses `10.1.30.1`:



```bash

sudo tcpdump -ni ens192 host 10.1.30.1 and port 514

```



This removes unrelated traffic.



\---



\# UDP-Specific Capture



```bash

sudo tcpdump -ni ens192 udp port 514

```



TCP:



```bash

sudo tcpdump -ni ens192 tcp port 514

```



\---



\# Interpreting tcpdump



\## No packets



If no packets appear:



```text

Possible sender/network problem

```



Investigate:



```text

pfSense remote logging

Destination IP

Transport protocol

Firewall policy

Routing

VLAN configuration

Switch configuration

```



\## Packets visible



If packets appear:



```text

Network delivery to RHEL confirmed

```



Continue with:



```text

firewalld

Listening port

rsyslog

Log-routing rules

```



\---



\# Step 6 – Check firewalld



Check status:



```bash

sudo firewall-cmd --state

```



Display configuration:



```bash

sudo firewall-cmd --list-all

```



Check ports:



```bash

sudo firewall-cmd --list-ports

```



If UDP 514 is required:



```bash

sudo firewall-cmd --permanent --add-port=514/udp

```



Reload:



```bash

sudo firewall-cmd --reload

```



Verify:



```bash

sudo firewall-cmd --list-ports

```



For TCP:



```bash

sudo firewall-cmd --permanent --add-port=514/tcp

sudo firewall-cmd --reload

```



Only enable protocols actually required by the environment.



\---



\# Step 7 – Check rsyslog Service



Run:



```bash

systemctl status rsyslog

```



Expected:



```text

active (running)

```



Check whether the service is enabled:



```bash

systemctl is-enabled rsyslog

```



If required:



```bash

sudo systemctl enable --now rsyslog

```



\---



\# Step 8 – Check Listening Port



For UDP:



```bash

ss -lunp | grep 514

```



For TCP:



```bash

ss -ltnp | grep 514

```



Or both:



```bash

ss -tulpn | grep 514

```



If UDP is expected but no UDP listener appears, inspect the rsyslog input configuration.



\---



\# Step 9 – Review rsyslog Input Configuration



Main configuration:



```text

/etc/rsyslog.conf

```



Additional configuration:



```text

/etc/rsyslog.d/

```



List files:



```bash

ls -la /etc/rsyslog.d/

```



\---



\# UDP Input



A modern rsyslog configuration can use:



```text

module(load="imudp")

input(type="imudp" port="514")

```



This enables UDP Syslog reception.



\---



\# TCP Input



For TCP:



```text

module(load="imtcp")

input(type="imtcp" port="514")

```



Do not enable both merely because they exist.



Enable what the logging architecture requires.



\---



\# Step 10 – Validate Configuration



Before restarting rsyslog:



```bash

sudo rsyslogd -N1

```



This validates the configuration.



If syntax errors are returned, correct them before restarting.



\---



\# Step 11 – Restart rsyslog



After a valid configuration change:



```bash

sudo systemctl restart rsyslog

```



Then:



```bash

systemctl status rsyslog

```



Check the listener again:



```bash

ss -lunp | grep 514

```



\---



\# Step 12 – Review rsyslog Logs



Run:



```bash

journalctl -u rsyslog

```



Recent entries:



```bash

journalctl -u rsyslog --since "1 hour ago"

```



Follow live:



```bash

sudo journalctl -u rsyslog -f

```



Look for:



```text

Configuration errors

Module errors

Permission problems

File errors

Service restarts

```



\---



\# Step 13 – Check Local Log Files



Common locations include:



```text

/var/log/messages

/var/log/remote.log

/var/log/pfsense.log

```



Check:



```bash

sudo tail -50 /var/log/messages

```



Then:



```bash

sudo tail -50 /var/log/remote.log

```



And:



```bash

sudo tail -50 /var/log/pfsense.log

```



\---



\# Monitor Live Logs



```bash

sudo tail -f /var/log/pfsense.log

```



Then generate firewall traffic.



If new entries appear:



```text

pfSense

&#x20;  ↓

Network

&#x20;  ↓

RHEL

&#x20;  ↓

rsyslog

&#x20;  ↓

Log file

&#x20;  ✓

```



The local Syslog pipeline is working.



\---



\# Step 14 – Generate a Local Test Message



Use `logger`:



```bash

logger "Local rsyslog test message"

```



Then search:



```bash

sudo grep "Local rsyslog test message" /var/log/messages

```



On distributions/configurations using another file, search the appropriate log.



You can also use:



```bash

sudo grep -R "Local rsyslog test message" /var/log 2>/dev/null

```



\---



\# Why the Local Test Matters



If:



```text

logger test works

```



but:



```text

remote pfSense logs do not

```



then local logging is functional.



The investigation should focus on:



```text

Remote input

Network

Firewall

Protocol

Remote-routing rule

```



rather than basic local rsyslog functionality.



\---



\# Step 15 – Test Remote Syslog



From another authorised Linux system:



```bash

logger -n 10.1.30.100 -P 514 -d "Remote UDP Syslog test"

```



Where supported, this sends a UDP Syslog test message.



Then monitor:



```bash

sudo tcpdump -ni ens192 udp port 514

```



and the relevant log file.



\---



\# Step 16 – Check File Permissions



If rsyslog receives events but cannot write them:



```bash

ls -l /var/log/pfsense.log

```



Check directory permissions:



```bash

ls -ld /var/log

```



Review rsyslog errors:



```bash

journalctl -u rsyslog

```



Avoid changing permissions broadly without identifying the actual cause.



\---



\# Step 17 – Check SELinux



RHEL commonly uses SELinux.



Check status:



```bash

getenforce

```



Possible results:



```text

Enforcing

Permissive

Disabled

```



Do not disable SELinux simply because a logging problem exists.



Check for relevant denials:



```bash

sudo ausearch -m AVC -ts recent

```



If SELinux is involved, correct the policy/context rather than permanently disabling the security control.



\---



\# Step 18 – Check Disk Space



A full filesystem can prevent logs from being written.



Run:



```bash

df -h

```



Check `/var` specifically if it is a separate filesystem:



```bash

df -h /var

```



Also check inode utilisation:



```bash

df -i

```



\---



\# Step 19 – Check Log Rotation



If a log appears to have disappeared, inspect:



```text

/etc/logrotate.conf

/etc/logrotate.d/

```



List rotated files:



```bash

ls -lh /var/log/pfsense\*

```



The current log may have been rotated.



\---



\# Step 20 – Confirm Message Source



When logs are received, verify that they actually originate from the expected device.



Example:



```bash

sudo tail -50 /var/log/pfsense.log

```



Review:



```text

Hostname

Source address

Process

Timestamp

Message

```



For pfSense firewall logs, a commonly observed process is:



```text

filterlog

```



\---



\# Troubleshooting Decision Tree



```text

Are pfSense logs missing?

&#x20;       |

&#x20;       v

Is pfSense configured to send?

&#x20;  |                 |

&#x20; No                Yes

&#x20;  |                 |

Fix sender      Run tcpdump

&#x20;                    |

&#x20;            Are packets visible?

&#x20;               |          |

&#x20;              No         Yes

&#x20;               |          |

&#x20;         Check network   Check firewalld

&#x20;         VLAN/routing         |

&#x20;                              v

&#x20;                      Check port 514

&#x20;                              |

&#x20;                              v

&#x20;                      Check rsyslog

&#x20;                              |

&#x20;                              v

&#x20;                      Check local logs

```



\---



\# Troubleshooting Matrix



| Observation | Likely Area |

|---|---|

| Cannot ping gateway | Network/VLAN |

| No port 514 traffic in tcpdump | Sender/network |

| Packets reach RHEL but no listener | rsyslog input configuration |

| Listener exists but no log written | rsyslog rules/permissions |

| rsyslog fails after change | Configuration syntax |

| Local logger works but remote logs fail | Remote input/network/firewall |

| Log file cannot be written | Permissions, disk or SELinux |

| Logs suddenly disappear | Service, disk, rotation or sender |



\---



\# Example Investigation



\## Symptom



```text

pfSense firewall logs are not appearing in

/var/log/pfsense.log.

```



\## Check 1 – Network



```bash

ip addr show ens192

```



Result:



```text

RHEL collector address confirmed.

```



\## Check 2 – Packet Capture



```bash

sudo tcpdump -ni ens192 port 514

```



Result:



```text

Syslog packets observed from pfSense.

```



Conclusion:



```text

pfSense is transmitting and traffic reaches RHEL.

```



\## Check 3 – Service



```bash

systemctl status rsyslog

```



Result:



```text

active (running)

```



\## Check 4 – Listener



```bash

ss -lunp | grep 514

```



Confirm the expected UDP listener.



\## Check 5 – Local File



```bash

sudo tail -f /var/log/pfsense.log

```



Generate firewall activity.



Result:



```text

New filterlog events appear.

```



Conclusion:



```text

pfSense → RHEL Syslog reception is operational.

```



\---



\# Validation



A successful fix should be validated from beginning to end:



```text

Generate network activity

&#x20;       ↓

pfSense creates firewall event

&#x20;       ↓

pfSense sends Syslog

&#x20;       ↓

tcpdump observes packet

&#x20;       ↓

RHEL accepts packet

&#x20;       ↓

rsyslog processes message

&#x20;       ↓

pfsense.log receives event

```



Do not consider the problem resolved merely because:



```text

rsyslog restarted successfully

```



The original symptom must be retested.



\---



\# Root Cause Examples



Possible confirmed root causes include:



```text

Incorrect destination IP

Incorrect transport protocol

UDP 514 blocked

Missing imudp module

TCP input configured while sender uses UDP

Incorrect rsyslog routing rule

VLAN/routing problem

File permission issue

SELinux denial

Disk full

rsyslog configuration error

```



Record only the root cause supported by evidence.



\---



\# Lessons Learned



\- Verify the sender before troubleshooting the receiver.

\- Use `tcpdump` to determine whether traffic actually reaches the server.

\- Check the required protocol as well as the port number.

\- A running rsyslog service does not prove remote reception is configured.

\- A port listener does not prove messages are being written to the expected file.

\- Use `rsyslogd -N1` before restarting after configuration changes.

\- Use `logger` to separate local logging problems from remote logging problems.

\- Do not disable firewalls or SELinux as a first troubleshooting step.

\- Check disk capacity and log rotation when logs unexpectedly stop.

\- Change one component at a time and retest.

\- Validate the original symptom after implementing a fix.

