\# DNS – Domain Name System



\## Overview



The Domain Name System (DNS) translates human-readable names into IP addresses.



For example:



```text

www.microsoft.com

&#x20;       ↓

&#x20;      DNS

&#x20;       ↓

IP Address

```



Without DNS, users and applications would generally need to reference systems directly by IP address.



DNS is critical to:



\- Internet access

\- Active Directory

\- Microsoft 365

\- Azure services

\- Internal server communication

\- Security monitoring

\- Application connectivity



\---



\# Basic DNS Resolution



When a user enters:



```text

www.microsoft.com

```



the system needs to determine the corresponding IP address.



Conceptually:



```text

Application

&#x20;   ↓

Operating System

&#x20;   ↓

DNS Resolver

&#x20;   ↓

DNS Server

&#x20;   ↓

IP Address

&#x20;   ↓

Connection

```



\---



\# DNS Uses Port 53



DNS commonly uses:



```text

UDP 53

TCP 53

```



UDP is commonly used for standard DNS queries.



TCP can be used for situations including:



```text

Large responses

Zone transfers

Fallback when required

```



Modern encrypted DNS mechanisms may use other ports and protocols.



\---



\# Common DNS Record Types



Important DNS records include:



```text

A

AAAA

CNAME

MX

NS

PTR

TXT

SOA

SRV

```



\---



\# A Record



An `A` record maps a hostname to an IPv4 address.



Example:



```text

server01.example.local

&#x20;       ↓

10.1.30.20

```



Conceptually:



```text

server01    A    10.1.30.20

```



\---



\# AAAA Record



An `AAAA` record maps a hostname to an IPv6 address.



Example:



```text

server01.example.com

&#x20;       ↓

2001:db8::10

```



\---



\# CNAME Record



A `CNAME` creates an alias for another hostname.



Example:



```text

portal.example.com

&#x20;       ↓

webserver.example.com

```



\---



\# MX Record



An `MX` record identifies mail servers responsible for receiving email for a domain.



Example:



```text

example.com

&#x20;    ↓

MX Record

&#x20;    ↓

Mail Provider

```



MX records are important when troubleshooting inbound email delivery.



\---



\# TXT Record



TXT records can contain text-based information associated with a domain.



They are commonly used for:



```text

SPF

Domain verification

DKIM-related configuration

DMARC-related configuration

Security validation

```



\---



\# NS Record



An `NS` record identifies authoritative name servers for a DNS zone.



Example:



```text

example.com

&#x20;    ↓

NS

&#x20;    ↓

Authoritative DNS Server

```



\---



\# PTR Record



A `PTR` record provides reverse DNS resolution.



Instead of:



```text

Hostname → IP

```



PTR provides:



```text

IP → Hostname

```



Reverse lookup example:



```bash

nslookup 10.1.30.20

```



\---



\# SRV Records



SRV records identify services and their locations.



They are particularly important in Microsoft Active Directory.



Examples include locating:



```text

Domain Controllers

Kerberos services

LDAP services

Global Catalog servers

```



\---



\# DNS and Active Directory



Active Directory depends heavily on DNS.



A domain-joined client uses DNS to locate services such as:



```text

Domain Controller

LDAP

Kerberos

Global Catalog

```



Conceptually:



```text

Windows Client

&#x20;     ↓

Internal DNS

&#x20;     ↓

SRV Records

&#x20;     ↓

Domain Controller

```



Incorrect DNS configuration can therefore cause:



```text

Domain join failures

Authentication failures

Group Policy problems

Login delays

Domain Controller discovery problems

```



\---



\# Domain-Joined Client DNS



A domain-joined Windows client should normally use the appropriate internal DNS service for the Active Directory environment.



Conceptually:



```text

Windows Client

&#x20;     |

&#x20;     v

Active Directory DNS

&#x20;     |

&#x20;     +---- Internal Records

&#x20;     |

&#x20;     +---- External DNS Forwarding

```



Pointing a domain client directly to a public DNS resolver can prevent it from correctly resolving internal AD records.



\---



\# DNS Forwarding



An internal DNS server may forward external queries to another resolver.



Example:



```text

Client

&#x20; ↓

Internal DNS

&#x20; ↓

Does internal record exist?

&#x20; |

&#x20; +--- Yes → Return internal answer

&#x20; |

&#x20; +--- No

&#x20;       ↓

&#x20;   Forward query

&#x20;       ↓

&#x20;External Resolver

```



This allows internal systems to resolve both:



```text

Internal names

External Internet names

```



\---



\# pfSense DNS Resolver



pfSense commonly provides DNS services through the DNS Resolver.



In pfSense this is typically based on:



```text

Unbound

```



Conceptually:



```text

Client

&#x20; ↓

pfSense DNS Resolver

&#x20; ↓

DNS Resolution

&#x20; ↓

Internet DNS

```



The exact design depends on whether Active Directory DNS, pfSense, or another resolver is authoritative for the client network.



\---



\# DNS Resolver vs DNS Forwarder



pfSense can provide different DNS service models.



Conceptually:



```text

Resolver

=

Performs recursive DNS resolution

```



while:



```text

Forwarder

=

Forwards DNS requests to another DNS server

```



The selected design should be understood before troubleshooting DNS behaviour.



\---



\# Windows DNS Configuration



Display the current configuration:



```powershell

ipconfig /all

```



Look for:



```text

DNS Servers

Primary DNS Suffix

Connection-specific DNS Suffix

```



\---



\# Windows DNS Lookup



Use:



```powershell

nslookup microsoft.com

```



Example output may show:



```text

Server:

DNS server being queried



Address:

DNS server IP



Name:

Resolved hostname



Addresses:

Returned IP addresses

```



\---



\# Query a Specific DNS Server



```powershell

nslookup microsoft.com <DNS-SERVER-IP>

```



This is useful for comparing responses from different DNS servers.



\---



\# PowerShell DNS Lookup



Windows PowerShell also provides:



```powershell

Resolve-DnsName microsoft.com

```



Query a particular DNS server:



```powershell

Resolve-DnsName microsoft.com -Server <DNS-SERVER-IP>

```



\---



\# Linux DNS Lookup



Using:



```bash

nslookup microsoft.com

```



or:



```bash

dig microsoft.com

```



or:



```bash

host microsoft.com

```



\---



\# dig



`dig` provides detailed DNS information.



Example:



```bash

dig microsoft.com

```



Useful sections include:



```text

QUESTION

ANSWER

AUTHORITY

ADDITIONAL

```



\---



\# Query a Specific DNS Server with dig



```bash

dig @<DNS-SERVER-IP> microsoft.com

```



Example:



```bash

dig @10.1.30.1 microsoft.com

```



This sends the query directly to the specified resolver.



\---



\# Query Record Types



MX:



```bash

dig microsoft.com MX

```



TXT:



```bash

dig microsoft.com TXT

```



NS:



```bash

dig microsoft.com NS

```



\---



\# Windows DNS Cache



Windows maintains a local DNS cache.



Display it:



```powershell

ipconfig /displaydns

```



Clear it:



```powershell

ipconfig /flushdns

```



Clearing the cache can help when testing a DNS change.



\---



\# Linux DNS Configuration



Depending on the distribution and resolver configuration, inspect:



```bash

cat /etc/resolv.conf

```



This may show:



```text

nameserver

search

options

```



On systems using `systemd-resolved`, additional tools may provide the effective resolver configuration.



\---



\# Test DNS vs Network Connectivity



A useful troubleshooting technique is to separate \*\*IP connectivity\*\* from \*\*DNS resolution\*\*.



First:



```bash

ping 8.8.8.8

```



Then:



```bash

ping google.com

```



If:



```text

8.8.8.8 works

```



but:



```text

google.com fails

```



the network may have IP connectivity while DNS resolution is failing.



\---



\# Troubleshooting Flow



Use:



```text

Does the device have an IP?

&#x20;         ↓

Can it reach its gateway?

&#x20;         ↓

Can it reach a remote IP?

&#x20;         ↓

Can it reach the DNS server?

&#x20;         ↓

Can DNS resolve a hostname?

&#x20;         ↓

Can the application connect?

```



This prevents DNS from being blamed for unrelated network failures.



\---



\# DNS Troubleshooting Example



Suppose:



```text

ping 8.8.8.8

```



works, but:



```text

nslookup microsoft.com

```



fails.



Check:



```text

Configured DNS server

DNS server availability

Port 53

Firewall rules

DNS Resolver service

Forwarding configuration

```



\---



\# Check Port 53



Windows:



```powershell

Test-NetConnection <DNS-SERVER-IP> -Port 53

```



This tests TCP port 53.



Remember that normal DNS queries commonly use UDP, so this test alone does not prove all DNS functionality is working.



\---



\# Packet Capture DNS Traffic



Linux:



```bash

sudo tcpdump -ni any port 53

```



For a particular DNS server:



```bash

sudo tcpdump -ni any host <DNS-SERVER-IP> and port 53

```



This can confirm whether DNS requests and responses are traversing the network.



\---



\# DNS and VLANs



DNS traffic may cross VLAN boundaries.



Example:



```text

Client VLAN

&#x20;   ↓

pfSense

&#x20;   ↓

Firewall Rule

&#x20;   ↓

DNS Server VLAN

```



If DNS is located in another VLAN, firewall policy must allow the required DNS traffic.



\---



\# DNS and DHCP



DHCP commonly provides clients with:



```text

IP address

Subnet mask

Default gateway

DNS server

```



Therefore, incorrect DHCP configuration can appear as a DNS problem.



Check:



```powershell

ipconfig /all

```



and verify which DNS server the client received.



\---



\# DNS Resolution Order



A system may use several name-resolution mechanisms.



Depending on the operating system and configuration these can include:



```text

Local cache

Hosts file

DNS

Other local name-resolution mechanisms

```



Understanding the effective resolver path can help explain unexpected results.



\---



\# Hosts File



Windows:



```text

C:\\Windows\\System32\\drivers\\etc\\hosts

```



Linux:



```text

/etc/hosts

```



Example entry:



```text

10.1.30.20 server01

```



Hosts-file entries should be used carefully because they can override expected DNS behaviour.



\---



\# DNS TTL



DNS records have a Time To Live:



```text

TTL

```



TTL determines how long a resolver or client may cache a record.



This means a DNS change may not appear everywhere immediately.



Conceptually:



```text

DNS Change

&#x20;  ↓

Old Cached Record

&#x20;  ↓

TTL Expires

&#x20;  ↓

New Query

&#x20;  ↓

Updated Record

```



\---



\# DNSSEC



DNSSEC provides mechanisms for validating the authenticity and integrity of DNS data.



Conceptually:



```text

DNS Record

&#x20;   +

Cryptographic Signature

&#x20;   ↓

Validation

```



DNSSEC does not encrypt DNS traffic.



Its primary purpose is to help protect against forged DNS responses.



\---



\# DNSSEC Delegation



For a signed public DNS zone, configuration can involve a chain of trust between:



```text

Parent Zone

&#x20;   ↓

DS Record

&#x20;   ↓

Child Zone

&#x20;   ↓

DNSSEC Keys

```



When enabling DNSSEC through a DNS provider, a DS record may need to be added at the domain registrar.



Changes may take time to propagate.



\---



\# DNS and Email



Public DNS is essential for email delivery.



Important records can include:



```text

MX

SPF

DKIM

DMARC

```



A mail-flow problem may therefore originate from DNS rather than the mail server itself.



\---



\# MX Troubleshooting



Check:



```bash

dig example.com MX

```



or:



```powershell

Resolve-DnsName example.com -Type MX

```



Verify that the expected mail destination is returned.



\---



\# SPF



SPF is commonly published using a TXT record.



Example structure:



```text

v=spf1 include:<MAIL-PROVIDER> -all

```



Do not copy an example SPF record into a real domain without understanding which systems are authorised to send mail for that domain.



\---



\# DKIM



DKIM uses DNS records to publish public-key information used to validate signed email.



Conceptually:



```text

Outgoing Mail

&#x20;    ↓

DKIM Signature

&#x20;    ↓

Receiver

&#x20;    ↓

DNS Public Key

&#x20;    ↓

Signature Validation

```



\---



\# DMARC



DMARC builds on SPF and DKIM and provides policy and reporting mechanisms.



It can help domain owners specify how receivers should handle authentication failures.



\---



\# Common DNS Problems



```text

Wrong DNS server

DNS server unavailable

Incorrect DNS record

Stale cache

Incorrect DHCP DNS option

Firewall blocking DNS

Missing AD DNS records

Incorrect DNS forwarding

DNSSEC misconfiguration

Expired or incorrect public record

Incorrect MX configuration

```



\---



\# DNS Security



DNS can also be abused by attackers.



Examples include:



```text

DNS tunnelling

Malicious domain resolution

Command-and-control lookup

Phishing infrastructure

Domain generation algorithms

DNS spoofing

```



DNS telemetry can therefore be useful during security investigations.



\---



\# Security Investigation Questions



When reviewing suspicious DNS activity, consider:



```text

Which device made the query?

Which user was active?

Which domain was requested?

How frequently?

When was it first seen?

When was it last seen?

Did the device connect to the resolved IP?

Is the domain expected for the application?

```



\---



\# DNS Troubleshooting Commands



Windows:



```powershell

ipconfig /all

ipconfig /displaydns

ipconfig /flushdns

nslookup microsoft.com

Resolve-DnsName microsoft.com

```



Linux:



```bash

cat /etc/resolv.conf

dig microsoft.com

nslookup microsoft.com

host microsoft.com

```



Packet capture:



```bash

sudo tcpdump -ni any port 53

```



\---



\# Troubleshooting Checklist



```text

\[ ] Device has valid IP configuration

\[ ] Default gateway reachable

\[ ] DNS server configured

\[ ] DNS server reachable

\[ ] Correct DNS server being queried

\[ ] Internal names resolve

\[ ] External names resolve

\[ ] Port 53 permitted where required

\[ ] DHCP DNS options correct

\[ ] DNS cache considered

\[ ] Forwarding/resolver configuration checked

\[ ] Active Directory DNS considered

```



\---



\# Security Considerations



\- Restrict access to DNS administration.

\- Protect Active Directory-integrated DNS.

\- Monitor unexpected DNS changes.

\- Avoid unnecessary public exposure of internal DNS information.

\- Use DNS logging where appropriate.

\- Validate public mail-related DNS records carefully.

\- Consider DNSSEC where appropriate.

\- Never publish credentials, API tokens, or private keys in DNS documentation or GitHub.



\---



\# Lessons Learned



\- DNS translates names into addresses and is critical to both internal and Internet services.

\- Active Directory depends heavily on correctly configured DNS.

\- Domain clients should use the appropriate internal DNS infrastructure.

\- DHCP can cause DNS problems when incorrect DNS server information is distributed.

\- Testing an IP address before a hostname helps distinguish connectivity problems from DNS failures.

\- `nslookup`, `dig`, and `Resolve-DnsName` are useful DNS troubleshooting tools.

\- DNS caching means configuration changes may not be visible immediately.

\- DNSSEC validates DNS data integrity but does not encrypt DNS traffic.

\- Email delivery depends heavily on correctly configured public DNS records.

\- DNS telemetry can provide valuable information during security investigations.

