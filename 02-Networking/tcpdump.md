\# tcpdump – Network Packet Capture and Troubleshooting



\## Overview



`tcpdump` is a command-line packet analysis tool commonly used on Linux and Unix-based systems.



It captures network traffic directly from a network interface and is useful for troubleshooting:



\- Network connectivity

\- Firewall traffic

\- DNS

\- DHCP

\- Syslog

\- TCP and UDP communication

\- Source and destination IP addresses

\- Ports and protocols

\- SIEM log forwarding

\- Network security incidents



In the lab, `tcpdump` was particularly useful for validating traffic between:



```text

pfSense Firewall

&#x20;     ↓

RHEL Syslog Collector

&#x20;     ↓

Azure Monitor Agent

&#x20;     ↓

Microsoft Sentinel

```



\---



\# Why tcpdump Is Useful



When troubleshooting network services, application logs alone may not tell us whether packets actually reached the destination.



`tcpdump` allows traffic to be inspected directly.



Example:



```text

pfSense says:

"Logs were sent"

&#x20;      ↓

tcpdump on RHEL

&#x20;      ↓

Packets visible?

&#x20;      ↓

YES → Network path working



NO → Investigate network/firewall

```



This helps determine where a problem exists.



\---



\# Basic Syntax



The basic syntax is:



```bash

tcpdump \[options] \[filter]

```



Example:



```bash

sudo tcpdump -i ens192

```



This captures traffic on interface:



```text

ens192

```



\---



\# Why sudo Is Often Required



Packet capture normally requires elevated privileges.



Example:



```bash

sudo tcpdump

```



Without sufficient permissions, packet capture may fail.



\---



\# List Available Interfaces



Use:



```bash

sudo tcpdump -D

```



This displays interfaces available for capture.



Example:



```text

1.ens192

2.lo

3.any

```



\---



\# Capture Traffic on an Interface



```bash

sudo tcpdump -i ens192

```



This captures traffic passing through `ens192`.



Stop the capture with:



```text

Ctrl + C

```



\---



\# Disable Name Resolution



A useful option is:



```bash

\-n

```



Example:



```bash

sudo tcpdump -n -i ens192

```



This prevents IP addresses from being converted into hostnames.



Benefits include:



```text

Faster output

Clearer troubleshooting

Avoiding extra DNS lookups

```



\---



\# Disable Port Name Resolution



Use:



```bash

\-nn

```



Example:



```bash

sudo tcpdump -nn -i ens192

```



This displays numeric IP addresses and numeric port numbers.



Instead of:



```text

domain

https

ssh

```



you see:



```text

53

443

22

```



This is often preferable during technical troubleshooting.



\---



\# Common Lab Capture Format



A useful general command is:



```bash

sudo tcpdump -ni ens192

```



Where:



```text

\-n = Do not resolve names

\-i = Select interface

ens192 = Network interface

```



\---



\# Capture All Interfaces



```bash

sudo tcpdump -ni any

```



This is useful when you are unsure which Linux interface is receiving the traffic.



\---



\# Capture Traffic for a Host



```bash

sudo tcpdump -ni ens192 host 10.1.30.1

```



This captures traffic where the host is either:



```text

Source

or

Destination

```



\---



\# Capture Traffic From a Source



```bash

sudo tcpdump -ni ens192 src host 10.1.30.1

```



This only displays packets originating from that IP.



\---



\# Capture Traffic to a Destination



```bash

sudo tcpdump -ni ens192 dst host 10.1.30.100

```



This only displays packets destined for that address.



\---



\# Capture Traffic by Port



Example for Syslog:



```bash

sudo tcpdump -ni ens192 port 514

```



This captures traffic using port:



```text

514

```



\---



\# Capture UDP Traffic



```bash

sudo tcpdump -ni ens192 udp

```



For UDP port 514:



```bash

sudo tcpdump -ni ens192 udp port 514

```



This is particularly useful for traditional Syslog.



\---



\# Capture TCP Traffic



```bash

sudo tcpdump -ni ens192 tcp

```



For HTTPS:



```bash

sudo tcpdump -ni ens192 tcp port 443

```



\---



\# Syslog Capture



Traditional Syslog commonly uses:



```text

UDP 514

```



or:



```text

TCP 514

```



Capture both:



```bash

sudo tcpdump -ni ens192 port 514

```



Capture only UDP:



```bash

sudo tcpdump -ni ens192 udp port 514

```



Capture only TCP:



```bash

sudo tcpdump -ni ens192 tcp port 514

```



\---



\# pfSense Syslog Validation



A particularly useful lab command:



```bash

sudo tcpdump -ni ens192 host 10.1.30.1 and port 514

```



Conceptually:



```text

pfSense

10.1.30.1

&#x20;   |

&#x20;   | UDP/TCP 514

&#x20;   v

RHEL Syslog Collector

10.1.30.100

```



If packets appear in `tcpdump`, pfSense traffic is reaching the Linux server.



\---



\# Why This Matters



Suppose pfSense logs do not appear in Microsoft Sentinel.



There are several possible failure points:



```text

pfSense

&#x20;  ↓

Network

&#x20;  ↓

RHEL

&#x20;  ↓

rsyslog

&#x20;  ↓

Azure Monitor Agent

&#x20;  ↓

Data Collection Rule

&#x20;  ↓

Log Analytics

&#x20;  ↓

Microsoft Sentinel

```



`tcpdump` helps validate the first part of that chain.



\---



\# Troubleshooting Logic



If:



```bash

sudo tcpdump -ni ens192 port 514

```



shows packets:



```text

pfSense → RHEL network path is working

```



Then investigate:



```text

rsyslog

Local log files

Azure Monitor Agent

DCR

Log Analytics

Sentinel

```



If no packets appear:



```text

Investigate pfSense

Routing

VLANs

Firewall rules

Destination IP

Port

Network interface

```



\---



\# Capture DNS Traffic



DNS commonly uses port 53.



```bash

sudo tcpdump -ni ens192 port 53

```



UDP only:



```bash

sudo tcpdump -ni ens192 udp port 53

```



This can show DNS queries and responses.



\---



\# Capture Traffic to a DNS Server



```bash

sudo tcpdump -ni ens192 host <DNS-SERVER-IP> and port 53

```



This is useful when troubleshooting name resolution.



\---



\# Capture DHCP Traffic



DHCPv4 commonly uses:



```text

UDP 67

UDP 68

```



Capture:



```bash

sudo tcpdump -ni ens192 'port 67 or port 68'

```



This can help identify:



```text

DHCP Discover

DHCP Offer

DHCP Request

DHCP ACK

```



\---



\# Capture ICMP Traffic



Ping uses ICMP.



Capture:



```bash

sudo tcpdump -ni ens192 icmp

```



Then from another system:



```bash

ping <SERVER-IP>

```



You can observe:



```text

Echo Request

Echo Reply

```



\---



\# Capture SSH Traffic



SSH commonly uses TCP port 22.



```bash

sudo tcpdump -ni ens192 tcp port 22

```



\---



\# Capture HTTPS Traffic



HTTPS commonly uses TCP port 443.



```bash

sudo tcpdump -ni ens192 tcp port 443

```



The payload will normally be encrypted, but connection metadata remains useful.



\---



\# Capture a Network Range



Example:



```bash

sudo tcpdump -ni ens192 net 10.1.30.0/24

```



This captures traffic involving the specified subnet.



\---



\# Exclude Traffic



To exclude SSH while troubleshooting:



```bash

sudo tcpdump -ni ens192 not port 22

```



This is particularly useful when connected to the server through SSH because otherwise your own SSH session can create a large amount of capture output.



\---



\# Combining Filters



tcpdump supports logical operators including:



```text

and

or

not

```



Example:



```bash

sudo tcpdump -ni ens192 host 10.1.30.1 and port 514

```



\---



\# AND Example



```bash

sudo tcpdump -ni ens192 tcp and port 443

```



Both conditions must match.



\---



\# OR Example



```bash

sudo tcpdump -ni ens192 'port 53 or port 514'

```



This captures:



```text

DNS

or

Syslog

```



\---



\# NOT Example



```bash

sudo tcpdump -ni ens192 not port 22

```



This removes SSH traffic from the display.



\---



\# View Packet Contents



Use:



```bash

sudo tcpdump -A -ni ens192 port 514

```



`-A` displays packet payload as ASCII where possible.



This can be useful for plaintext protocols such as traditional Syslog.



Be careful because packet payloads may contain sensitive information.



\---



\# Hex and ASCII Output



Use:



```bash

sudo tcpdump -X -ni ens192 port 514

```



This displays packet data in:



```text

Hexadecimal

\+

ASCII

```



This can provide deeper visibility during protocol troubleshooting.



\---



\# Limit Packet Count



Use:



```bash

sudo tcpdump -c 20 -ni ens192

```



This captures 20 packets and then stops automatically.



For Syslog:



```bash

sudo tcpdump -c 20 -ni ens192 port 514

```



\---



\# Save Capture to a File



Instead of displaying packets on screen:



```bash

sudo tcpdump -ni ens192 -w capture.pcap

```



This creates a packet capture file.



\---



\# Save Only Syslog Traffic



```bash

sudo tcpdump -ni ens192 port 514 -w syslog-capture.pcap

```



The resulting `.pcap` file can later be analysed with tools such as Wireshark.



\---



\# Read a Capture File



Use:



```bash

tcpdump -r capture.pcap

```



Without name resolution:



```bash

tcpdump -nn -r capture.pcap

```



\---



\# tcpdump and Wireshark



These tools complement each other.



```text

tcpdump

&#x20;  ↓

Capture traffic on Linux

&#x20;  ↓

Save .pcap

&#x20;  ↓

Wireshark

&#x20;  ↓

Detailed graphical analysis

```



This is useful when a server has no graphical desktop.



\---



\# Packet Timestamps



Packet captures include timestamps.



These can be correlated with:



```text

Firewall logs

Syslog

Microsoft Sentinel

Microsoft Defender

Windows Event Logs

Application logs

```



This is useful during incident investigations.



\---



\# TCP Flags



tcpdump can expose TCP connection behaviour.



A normal TCP connection begins with:



```text

SYN

&#x20;↓

SYN-ACK

&#x20;↓

ACK

```



Known as the:



```text

TCP Three-Way Handshake

```



\---



\# Connection Troubleshooting



Suppose:



```text

Client → Server TCP 443

```



If you see:



```text

SYN

SYN

SYN

```



but no:



```text

SYN-ACK

```



possible causes include:



```text

Firewall blocking

Service not listening

Routing problem

Host unavailable

Return-path problem

```



\---



\# Successful TCP Connection



Conceptually:



```text

Client                    Server



SYN -------------------->



&#x20;   <---------------- SYN-ACK



ACK -------------------->

```



Packet capture can confirm whether this exchange occurs.



\---



\# Connection Reset



A TCP:



```text

RST

```



may indicate that a connection was actively rejected or reset.



Context is required before determining the cause.



\---



\# Check Listening Service First



Packet capture should be combined with host-level checks.



For example, before troubleshooting Syslog:



```bash

ss -lunp | grep 514

```



or:



```bash

ss -ltnp | grep 514

```



This answers:



```text

Are packets arriving?

```



versus:



```text

Is an application actually listening?

```



These are different questions.



\---



\# Example Syslog Troubleshooting



Check whether rsyslog is listening:



```bash

sudo ss -lunp | grep 514

```



Then capture:



```bash

sudo tcpdump -ni ens192 udp port 514

```



Then inspect local logs.



Conceptually:



```text

Port Listening?

&#x20;     ↓

Packets Arriving?

&#x20;     ↓

rsyslog Processing?

&#x20;     ↓

File Written?

&#x20;     ↓

AMA Collecting?

&#x20;     ↓

Sentinel Receiving?

```



\---



\# Example DNS Troubleshooting



First test:



```bash

ping 8.8.8.8

```



Then:



```bash

nslookup microsoft.com

```



Then capture:



```bash

sudo tcpdump -ni ens192 port 53

```



Check whether:



```text

DNS Query leaves host

DNS Response returns

```



\---



\# Example DHCP Troubleshooting



Run:



```bash

sudo tcpdump -ni ens192 'port 67 or port 68'

```



Then renew the client lease.



Look for:



```text

Discover

Offer

Request

ACK

```



If Discover appears but no Offer returns, investigate the DHCP server or network path.



\---



\# Packet Capture Troubleshooting Model



Use:



```text

Application Problem

&#x20;      ↓

Is Service Listening?

&#x20;      ↓

Is Traffic Leaving Source?

&#x20;      ↓

Is Traffic Reaching Destination?

&#x20;      ↓

Is Destination Responding?

&#x20;      ↓

Is Response Returning?

&#x20;      ↓

Application Processing?

```



This makes troubleshooting much more systematic.



\---



\# Security Investigation Uses



tcpdump can help investigate:



```text

Unexpected outbound connections

Suspicious DNS requests

Repeated connection attempts

Port scanning

Command-and-control traffic

Unexpected protocols

Lateral movement

Unusual source IP addresses

```



Packet capture should be combined with endpoint and SIEM telemetry for context.



\---



\# Capture Traffic for a Suspicious IP



```bash

sudo tcpdump -ni ens192 host <SUSPICIOUS-IP>

```



For a particular port:



```bash

sudo tcpdump -ni ens192 host <SUSPICIOUS-IP> and port <PORT>

```



\---



\# Metadata vs Payload



Even when traffic is encrypted, packet capture can still reveal metadata such as:



```text

Source IP

Destination IP

Source Port

Destination Port

Protocol

Timestamp

Packet Size

Connection Behaviour

```



This can still be valuable during investigations.



\---



\# Packet Capture Security



Packet captures can contain sensitive information.



Depending on the protocol, captures may expose:



```text

Usernames

Hostnames

Internal IP addresses

DNS queries

Application data

Session information

Authentication material

```



Capture files should therefore be handled securely.



\---



\# GitHub Warning



Do \*\*not\*\* upload real packet captures to a public repository without reviewing and sanitising them.



A `.pcap` may reveal far more information than expected.



For documentation, prefer:



```text

Example commands

Sanitised screenshots

Synthetic packet captures

Redacted output

```



\---



\# Common tcpdump Options



| Option | Purpose |

|---|---|

| `-i` | Select interface |

| `-n` | Disable hostname resolution |

| `-nn` | Disable hostname and port-name resolution |

| `-c` | Limit number of packets |

| `-A` | Display ASCII payload |

| `-X` | Display hex and ASCII |

| `-w` | Write packets to a file |

| `-r` | Read packets from a capture file |

| `-D` | List available interfaces |



\---



\# Useful Commands



General capture:



```bash

sudo tcpdump -ni ens192

```



All interfaces:



```bash

sudo tcpdump -ni any

```



Syslog:



```bash

sudo tcpdump -ni ens192 port 514

```



DNS:



```bash

sudo tcpdump -ni ens192 port 53

```



DHCP:



```bash

sudo tcpdump -ni ens192 'port 67 or port 68'

```



ICMP:



```bash

sudo tcpdump -ni ens192 icmp

```



HTTPS:



```bash

sudo tcpdump -ni ens192 tcp port 443

```



Specific host:



```bash

sudo tcpdump -ni ens192 host <IP-ADDRESS>

```



Save capture:



```bash

sudo tcpdump -ni ens192 -w capture.pcap

```



\---



\# Troubleshooting Checklist



```text

\[ ] Correct interface selected

\[ ] Correct source IP

\[ ] Correct destination IP

\[ ] Correct protocol

\[ ] Correct port

\[ ] Traffic leaves source

\[ ] Traffic reaches destination

\[ ] Response generated

\[ ] Response returns

\[ ] Service listening

\[ ] Firewall checked

\[ ] Routing checked

\[ ] VLAN checked

\[ ] Application logs checked

```



\---



\# Lab Example



For the Syslog pipeline:



```text

pfSense

&#x20;  |

&#x20;  | Syslog :514

&#x20;  v

RHEL Collector

&#x20;  |

&#x20;  | rsyslog

&#x20;  v

Local Log

&#x20;  |

&#x20;  | Azure Monitor Agent

&#x20;  v

Log Analytics

&#x20;  |

&#x20;  v

Microsoft Sentinel

```



A useful validation sequence is:



```bash

sudo tcpdump -ni ens192 port 514

```



then:



```bash

sudo tail -f /var/log/network/remote.log

```



and finally query Sentinel:



```kusto

Syslog

| where TimeGenerated > ago(30m)

| order by TimeGenerated desc

```



This validates the pipeline one stage at a time.



\---



\# Lessons Learned



\- `tcpdump` provides direct visibility into network traffic.

\- Packet capture can determine whether a problem is occurring before or after the network layer.

\- `-n` or `-nn` makes troubleshooting output easier to interpret.

\- Filters prevent large amounts of unrelated traffic from obscuring the investigation.

\- Port 514 captures are useful for validating Syslog forwarding.

\- Port 53 captures can help diagnose DNS problems.

\- Ports 67 and 68 can help diagnose DHCP.

\- TCP handshake behaviour can help identify connectivity and firewall problems.

\- Captures can be saved as `.pcap` files for analysis in Wireshark.

\- Packet captures can contain sensitive data and should not be uploaded publicly without sanitisation.

\- Troubleshooting a telemetry pipeline one stage at a time makes it easier to identify exactly where data stops flowing.

