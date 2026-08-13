\# Wireshark – Network Packet Analysis



\## Overview



Wireshark is a graphical network protocol analyser used to capture and inspect network traffic.



It provides detailed visibility into packets and protocols and is useful for:



\- Network troubleshooting

\- Packet analysis

\- DNS investigation

\- DHCP troubleshooting

\- TCP connection analysis

\- Syslog validation

\- Security investigations

\- Identifying unusual network behaviour

\- Analysing `.pcap` capture files



Wireshark complements command-line tools such as `tcpdump`.



```text

tcpdump

&#x20;  ↓

Capture Traffic

&#x20;  ↓

.pcap File

&#x20;  ↓

Wireshark

&#x20;  ↓

Detailed Analysis

```



\---



\# Wireshark and the OSI Model



Wireshark can expose information from several layers of network communication.



Example:



```text

Application      DNS / HTTP / DHCP / Syslog

&#x20;     ↓

Transport        TCP / UDP

&#x20;     ↓

Network          IPv4 / IPv6 / ICMP

&#x20;     ↓

Data Link        Ethernet

```



This makes it possible to investigate a connection layer by layer.



\---



\# Packet Capture



Wireshark can capture packets directly from a network interface.



Examples:



```text

Ethernet

Wi-Fi

Virtual adapters

VPN adapters

```



Select the appropriate interface before starting a capture.



\---



\# Opening a PCAP File



Wireshark can analyse packet captures created by other tools.



For example, Linux:



```bash

sudo tcpdump -ni ens192 -w capture.pcap

```



The resulting:



```text

capture.pcap

```



can be opened in Wireshark for graphical analysis.



This is particularly useful when the Linux server does not have a graphical desktop.



\---



\# Wireshark Interface



The main Wireshark window contains three important sections:



```text

Packet List

&#x20;   ↓

Packet Details

&#x20;   ↓

Packet Bytes

```



\---



\# Packet List



The packet list shows information such as:



```text

Packet Number

Timestamp

Source

Destination

Protocol

Length

Information

```



This provides a high-level view of captured traffic.



\---



\# Packet Details



Selecting a packet displays protocol information.



Example:



```text

Frame

Ethernet II

Internet Protocol Version 4

Transmission Control Protocol

Application Protocol

```



Each section can be expanded for deeper analysis.



\---



\# Packet Bytes



The lower pane displays raw packet contents in:



```text

Hexadecimal

ASCII

```



This can be useful when analysing plaintext protocols.



\---



\# Capture Filters vs Display Filters



Wireshark has two different filtering mechanisms.



```text

Capture Filter

=

Controls which packets are captured

```



```text

Display Filter

=

Controls which captured packets are displayed

```



This distinction is important.



\---



\# Display Filters



Display filters allow you to narrow the traffic already captured.



Example:



```text

ip.addr == 10.1.30.1

```



This displays traffic where that IP is either the source or destination.



\---



\# Filter by Source IP



```text

ip.src == 10.1.30.1

```



\---



\# Filter by Destination IP



```text

ip.dst == 10.1.30.100

```



\---



\# Filter by TCP



```text

tcp

```



\---



\# Filter by UDP



```text

udp

```



\---



\# Filter by ICMP



```text

icmp

```



Useful when analysing ping traffic.



\---



\# Filter by DNS



```text

dns

```



This displays DNS traffic recognised by Wireshark.



\---



\# Filter DNS Queries



```text

dns.flags.response == 0

```



This displays DNS queries.



Responses:



```text

dns.flags.response == 1

```



\---



\# Search DNS for a Domain



Example:



```text

dns.qry.name contains "microsoft"

```



This can help investigate DNS requests for a particular domain.



\---



\# Filter by TCP Port



Example HTTPS:



```text

tcp.port == 443

```



SSH:



```text

tcp.port == 22

```



\---



\# Filter by UDP Port



Syslog:



```text

udp.port == 514

```



DNS:



```text

udp.port == 53

```



\---



\# Filter Syslog Traffic



Traditional Syslog commonly uses port 514.



Use:



```text

udp.port == 514

```



or:



```text

tcp.port == 514

```



depending on the transport protocol.



\---



\# pfSense Syslog Analysis



For the lab Syslog pipeline:



```text

pfSense

10.1.30.1

&#x20;     |

&#x20;     | Syslog

&#x20;     v

RHEL Collector

10.1.30.100

```



A useful display filter is:



```text

ip.addr == 10.1.30.1 \&\& udp.port == 514

```



This isolates UDP Syslog traffic involving the firewall.



\---



\# Combining Filters



Wireshark supports logical operators.



AND:



```text

\&\&

```



OR:



```text

||

```



NOT:



```text

!

```



Example:



```text

ip.addr == 10.1.30.1 \&\& udp.port == 514

```



\---



\# Exclude a Protocol



For example:



```text

!arp

```



or:



```text

!mdns

```



This can help remove noisy background traffic from the display.



\---



\# DHCP Analysis



Modern Wireshark typically uses the `dhcp` display filter for DHCPv4 traffic.



Use:



```text

dhcp

```



The DHCP process can then be analysed as:



```text

Discover

&#x20;  ↓

Offer

&#x20;  ↓

Request

&#x20;  ↓

ACK

```



This is the DHCP DORA process.



\---



\# DHCP Troubleshooting



If a client cannot obtain an address, inspect whether:



```text

Discover exists

Offer returns

Request follows

ACK returns

```



Example:



```text

Discover

&#x20;  ↓

NO OFFER

```



may indicate:



```text

DHCP server problem

VLAN problem

Relay problem

Firewall problem

Network path problem

```



\---



\# ARP Analysis



Display ARP:



```text

arp

```



ARP maps IPv4 addresses to MAC addresses on a local network.



Conceptually:



```text

Who has 10.1.30.1?

&#x20;       ↓

ARP Request

&#x20;       ↓

10.1.30.1 is at <MAC>

&#x20;       ↓

ARP Reply

```



Unexpected ARP behaviour can help identify network configuration problems.



\---



\# TCP Three-Way Handshake



A normal TCP connection starts with:



```text

Client                    Server



SYN -------------------->



&#x20;   <---------------- SYN-ACK



ACK -------------------->

```



Wireshark allows these packets to be inspected individually.



\---



\# TCP SYN Filter



Display SYN packets:



```text

tcp.flags.syn == 1

```



To display initial SYN packets without SYN-ACK:



```text

tcp.flags.syn == 1 \&\& tcp.flags.ack == 0

```



This can help identify connection attempts.



\---



\# TCP Reset



Filter:



```text

tcp.flags.reset == 1

```



A TCP reset can indicate that a connection was rejected or terminated.



Context is required before determining the cause.



\---



\# TCP Retransmissions



Wireshark can identify possible retransmissions.



Filter:



```text

tcp.analysis.retransmission

```



Large numbers of retransmissions may indicate:



```text

Packet loss

Network congestion

Connectivity problems

Application delays

```



Further investigation is required.



\---



\# Follow TCP Stream



One of Wireshark's useful analysis features is:



```text

Follow TCP Stream

```



This reconstructs a TCP conversation.



Conceptually:



```text

Client

&#x20;  ↓

TCP Conversation

&#x20;  ↓

Server

```



It can make application-level communication easier to understand.



\---



\# Follow UDP Stream



Wireshark can also follow UDP conversations where appropriate.



This can be useful when analysing protocols such as:



```text

DNS

Syslog

Other UDP applications

```



\---



\# Encrypted Traffic



For encrypted protocols such as HTTPS, Wireshark will not normally reveal application plaintext without appropriate session-key/decryption material.



However, useful metadata remains visible:



```text

Source IP

Destination IP

Ports

Protocol

Packet size

Timing

Connection behaviour

```



\---



\# TLS Traffic



Display TLS:



```text

tls

```



TLS analysis can provide information about encrypted sessions without necessarily exposing application payload.



\---



\# ICMP Analysis



Filter:



```text

icmp

```



A successful ping commonly shows:



```text

Echo Request

&#x20;    ↓

Echo Reply

```



If requests leave but replies never return, investigate:



```text

Firewall

Routing

Destination availability

Return path

```



\---



\# Identify Conversations



Wireshark provides conversation statistics that can help identify communication between endpoints.



This can reveal:



```text

High-volume connections

Unexpected peers

Repeated communication

Potential beaconing

Large data transfers

```



\---



\# Endpoints



Endpoint statistics can show systems participating in the capture.



Examples:



```text

MAC addresses

IPv4 addresses

IPv6 addresses

TCP endpoints

UDP endpoints

```



This is useful for quickly understanding who is communicating.



\---



\# Protocol Hierarchy



Wireshark can display protocol statistics.



This can show the proportion of traffic associated with:



```text

TCP

UDP

DNS

TLS

ICMP

ARP

Other protocols

```



This provides a useful overview of a packet capture.



\---



\# Security Investigation Workflow



During an investigation:



```text

Identify suspicious IP

&#x20;       ↓

Filter traffic

&#x20;       ↓

Review timestamps

&#x20;       ↓

Identify protocol

&#x20;       ↓

Review ports

&#x20;       ↓

Follow conversation

&#x20;       ↓

Correlate with endpoint logs

&#x20;       ↓

Correlate with SIEM

```



\---



\# Investigating a Suspicious IP



Example filter:



```text

ip.addr == <SUSPICIOUS-IP>

```



Then investigate:



```text

Which host communicated with it?

Which ports were used?

Which protocol?

How often?

How much data?

When did communication start?

When did it stop?

```



\---



\# Potential Port Scanning



A host attempting connections to many ports may warrant investigation.



Example concept:



```text

Source

&#x20; |

&#x20; +-- Port 22

&#x20; +-- Port 80

&#x20; +-- Port 443

&#x20; +-- Port 445

&#x20; +-- Port 3389

```



This does not automatically prove malicious scanning.



Context is required.



\---



\# Potential Beaconing



Command-and-control traffic may sometimes produce repeated connections at regular intervals.



Example:



```text

10:00 → External IP

10:05 → External IP

10:10 → External IP

10:15 → External IP

```



Wireshark timing information can help identify this pattern.



Endpoint and SIEM telemetry should be used to provide additional context.



\---



\# Large Data Transfers



Packet and conversation statistics can help identify unexpectedly large transfers.



Potential investigation questions include:



```text

Which systems communicated?

How much data was transferred?

Was the destination expected?

Which application generated it?

Was the transfer authorised?

```



\---



\# Correlation with Microsoft Sentinel



Packet timestamps can be compared with Sentinel events.



Example:



```text

Wireshark

10:32:15

Suspicious connection

&#x20;      ↓

Microsoft Sentinel

10:32:16

Firewall / Syslog event

&#x20;      ↓

Microsoft Defender

10:32:14

Process execution

```



This can help build an investigation timeline.



\---



\# Correlation with Defender XDR



Network activity can also be compared with endpoint telemetry such as:



```text

DeviceNetworkEvents

DeviceProcessEvents

DeviceLogonEvents

```



Conceptually:



```text

Process

&#x20;  ↓

Network Connection

&#x20;  ↓

Packet Capture

&#x20;  ↓

Firewall Log

```



Combining these sources provides stronger evidence than relying on a packet capture alone.



\---



\# Wireshark and tcpdump



A useful workflow is:



```text

Linux Server

&#x20;    ↓

tcpdump

&#x20;    ↓

capture.pcap

&#x20;    ↓

Wireshark

&#x20;    ↓

Detailed investigation

```



For example:



```bash

sudo tcpdump -ni ens192 port 514 -w syslog.pcap

```



Then open:



```text

syslog.pcap

```



in Wireshark.



\---



\# Useful Display Filters



```text

ip.addr == <IP>

```



```text

ip.src == <IP>

```



```text

ip.dst == <IP>

```



```text

tcp

```



```text

udp

```



```text

dns

```



```text

dhcp

```



```text

arp

```



```text

icmp

```



```text

tls

```



```text

tcp.port == 443

```



```text

udp.port == 514

```



```text

tcp.flags.reset == 1

```



```text

tcp.analysis.retransmission

```



\---



\# Troubleshooting Syslog



For the lab:



```text

pfSense

&#x20;  ↓

UDP/TCP 514

&#x20;  ↓

RHEL

```



Filter:



```text

udp.port == 514

```



Then check:



```text

Correct source IP?

Correct destination IP?

Correct destination port?

Packets arriving?

Payload present?

```



\---



\# Troubleshooting DNS



Filter:



```text

dns

```



Check:



```text

Query sent?

Correct DNS server?

Response received?

Expected domain?

Error response?

```



\---



\# Troubleshooting DHCP



Filter:



```text

dhcp

```



Check:



```text

Discover?

Offer?

Request?

ACK?

Correct address offered?

Correct gateway?

Correct DNS?

```



\---



\# Troubleshooting TCP Connections



Filter:



```text

tcp

```



Look for:



```text

SYN

SYN-ACK

ACK

RST

Retransmission

```



This can help determine where a TCP connection is failing.



\---



\# Packet Capture Limitations



Wireshark does not automatically tell you:



```text

Whether activity is malicious

Which user initiated every connection

Which process generated every packet

Why an application behaved a certain way

```



This is why packet data should be correlated with:



```text

Endpoint telemetry

Firewall logs

Authentication logs

Application logs

SIEM data

Threat intelligence

```



\---



\# Capture Security



Packet captures may contain sensitive information including:



```text

Internal IP addresses

Hostnames

DNS queries

Usernames

Session information

Application payloads

Authentication data

```



Packet captures must therefore be handled securely.



\---



\# GitHub Warning



Do not upload real `.pcap` files to a public GitHub repository without carefully reviewing them.



A capture may expose:



```text

Internal addressing

Domain names

Device names

Credentials

Session data

Infrastructure information

```



For public documentation, prefer:



```text

Sanitised screenshots

Synthetic captures

Redacted examples

Documentation of filters

```



\---



\# Wireshark Investigation Checklist



```text

\[ ] Correct capture selected

\[ ] Time range identified

\[ ] Source IP identified

\[ ] Destination IP identified

\[ ] Protocol identified

\[ ] Ports identified

\[ ] DNS activity reviewed

\[ ] TCP behaviour reviewed

\[ ] Conversations reviewed

\[ ] Suspicious peers investigated

\[ ] Endpoint telemetry correlated

\[ ] Firewall logs correlated

\[ ] SIEM events correlated

\[ ] Sensitive information protected

```



\---



\# Troubleshooting Workflow



```text

Identify Problem

&#x20;     ↓

Capture Traffic

&#x20;     ↓

Apply Filter

&#x20;     ↓

Identify Source/Destination

&#x20;     ↓

Inspect Protocol

&#x20;     ↓

Inspect Conversation

&#x20;     ↓

Check Timing

&#x20;     ↓

Correlate Logs

&#x20;     ↓

Determine Cause

&#x20;     ↓

Document Findings

```



\---



\# Lessons Learned



\- Wireshark provides detailed graphical analysis of network traffic.

\- Display filters make large packet captures easier to investigate.

\- `tcpdump` and Wireshark work well together for remote Linux troubleshooting.

\- DNS, DHCP, ICMP, TCP and Syslog traffic can be isolated using filters.

\- TCP handshake behaviour can help identify connection failures.

\- Conversation and endpoint statistics help identify important communication patterns.

\- Encrypted traffic still exposes useful connection metadata.

\- Packet captures should be correlated with endpoint, firewall and SIEM telemetry.

\- A packet capture alone does not prove malicious activity.

\- `.pcap` files can contain sensitive information and should be protected carefully.

