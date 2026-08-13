\# Troubleshooting DNS Resolution



\## Overview



This document describes a structured approach to troubleshooting DNS resolution problems across Windows, Linux, Active Directory, pfSense, and segmented VLAN environments.



DNS problems can often appear to be general network failures.



A useful first distinction is:



```text

Can the device reach an IP address?

&#x20;       ↓

&#x20;      YES

&#x20;       ↓

Can the device resolve a hostname?

&#x20;       ↓

&#x20;      NO

&#x20;       ↓

Investigate DNS

```



The Cyber Lab uses DNS across multiple VLANs and includes Windows Server Active Directory, pfSense, Windows endpoints, Linux servers, and cloud-connected services.



\---



\# Common Symptoms



DNS-related problems may include:



```text

Websites fail to load

Internal hostnames cannot be resolved

Internet works by IP but not hostname

Domain resources are unavailable

Azure services cannot be resolved

One VLAN works while another fails

nslookup returns timeout

Incorrect IP address returned

Domain-joined devices cannot locate services

```



\---



\# Step 1 – Check the Client IP Configuration



Windows:



```powershell

ipconfig /all

```



Review:



```text

IPv4 Address

Subnet Mask

Default Gateway

DNS Servers

DHCP Enabled

Connection-specific DNS suffix

```



PowerShell alternative:



```powershell

Get-NetIPConfiguration

```



DNS-specific:



```powershell

Get-DnsClientServerAddress

```



Linux:



```bash

ip addr

```



```bash

ip route

```



and:



```bash

cat /etc/resolv.conf

```



\---



\# Step 2 – Test the Local Gateway



Before blaming DNS, confirm basic network connectivity.



Example VLAN 10:



```powershell

ping 10.1.10.1

```



Example VLAN 30:



```bash

ping 10.1.30.1

```



If the gateway cannot be reached, investigate networking first.



\---



\# Step 3 – Test an External IP Address



Example:



```powershell

ping 8.8.8.8

```



Linux:



```bash

ping 8.8.8.8

```



If this succeeds but hostname resolution fails, basic IP routing is probably functioning.



\---



\# Step 4 – Test Hostname Resolution



Windows:



```powershell

nslookup microsoft.com

```



or:



```powershell

Resolve-DnsName microsoft.com

```



Linux:



```bash

nslookup microsoft.com

```



or:



```bash

dig microsoft.com

```



Compare the result with the IP connectivity test.



\---



\# Basic Diagnostic Pattern



```text

ping 8.8.8.8

&#x20;     |

&#x20;     +---- Fails ----> Investigate network/routing/firewall

&#x20;     |

&#x20;     +---- Works

&#x20;             |

&#x20;             v

&#x20;    Resolve microsoft.com

&#x20;             |

&#x20;             +---- Fails ----> Investigate DNS

&#x20;             |

&#x20;             +---- Works ----> DNS likely operational

```



\---



\# Step 5 – Identify the DNS Server Being Used



Windows:



```powershell

Get-DnsClientServerAddress -AddressFamily IPv4

```



or:



```powershell

ipconfig /all

```



Linux:



```bash

cat /etc/resolv.conf

```



With NetworkManager:



```bash

nmcli device show | grep DNS

```



Confirm that the configured DNS server matches the network design.



\---



\# Step 6 – Query a Specific DNS Server



Windows:



```powershell

nslookup microsoft.com <DNS-SERVER-IP>

```



PowerShell:



```powershell

Resolve-DnsName microsoft.com -Server <DNS-SERVER-IP>

```



Linux:



```bash

dig @<DNS-SERVER-IP> microsoft.com

```



This is extremely useful when comparing multiple DNS servers.



\---



\# Step 7 – Compare DNS Servers



If a client is configured to use one DNS server but another server resolves correctly, compare the results.



Example:



```text

Configured DNS

&#x20;     ↓

Resolution fails



Alternative known DNS

&#x20;     ↓

Resolution succeeds

```



This strongly suggests the problem is associated with:



```text

DNS server

DNS forwarding

DNS filtering

DNS policy

DNS reachability

```



rather than general Internet connectivity.



\---



\# Step 8 – Test DNS Port 53



DNS normally uses:



```text

UDP 53

TCP 53

```



Windows:



```powershell

Test-NetConnection <DNS-SERVER-IP> -Port 53

```



Note that `Test-NetConnection -Port` tests TCP connectivity.



DNS commonly uses UDP for normal queries and TCP for some responses and operations.



Therefore, a successful TCP test alone does not completely validate DNS.



\---



\# Step 9 – Check Windows DNS Cache



Display:



```powershell

ipconfig /displaydns

```



Clear the local cache:



```powershell

ipconfig /flushdns

```



Then retry:



```powershell

Resolve-DnsName microsoft.com

```



Clearing the cache should be used as a troubleshooting step, not as a substitute for identifying the root cause.



\---



\# Step 10 – Check Linux Resolver State



On systems using systemd-resolved:



```bash

resolvectl status

```



On RHEL systems using NetworkManager:



```bash

nmcli device show

```



Review:



```text

DNS servers

Search domains

Active interface

Connection profile

```



\---



\# Step 11 – Check Windows DNS Service



If a Windows Server provides DNS:



```powershell

Get-Service DNS

```



Expected:



```text

Running

```



Restart only when justified:



```powershell

Restart-Service DNS

```



Do not restart services randomly when there is no evidence of a service problem.



\---



\# Step 12 – Check DNS Zones



On a Windows DNS server, review:



```text

Forward Lookup Zones

Reverse Lookup Zones

Active Directory-integrated zones

Host records

Service records

```



For an internal host:



```powershell

Resolve-DnsName <HOSTNAME>

```



For an Active Directory environment, DNS is critical for locating domain services.



\---



\# Step 13 – Check DNS Forwarders



Internal DNS servers often forward external queries to upstream resolvers.



Review configured forwarders.



PowerShell:



```powershell

Get-DnsServerForwarder

```



Confirm that the forwarder addresses are:



```text

Correct

Reachable

Allowed through the firewall

```



\---



\# Step 14 – Test from the DNS Server



If clients cannot resolve external names, test directly from the DNS server.



```powershell

Resolve-DnsName microsoft.com

```



If the DNS server itself cannot resolve external domains, investigate:



```text

Forwarders

Internet connectivity

Firewall

Root hints

DNS service

Upstream filtering

```



\---



\# Step 15 – Check pfSense DNS



If pfSense provides DNS services, review the configured DNS Resolver or DNS Forwarder.



Confirm:



```text

Service enabled

Listening interfaces

Upstream DNS

Access control

DNSSEC configuration

Interface bindings

```



The exact configuration depends on whether pfSense is being used as the client resolver or whether clients query an internal DNS server.



\---



\# Step 16 – Check DHCP DNS Assignment



Clients often receive DNS configuration through DHCP.



Review the DHCP configuration for the affected VLAN.



Confirm the expected DNS server is being distributed.



For example:



```text

VLAN 10

&#x20;  ↓

DHCP

&#x20;  ↓

Internal DNS server

```



After changing DHCP DNS settings, existing clients may retain the old configuration until their lease is renewed.



Windows:



```powershell

ipconfig /release

ipconfig /renew

```



Then verify:



```powershell

ipconfig /all

```



\---



\# Step 17 – Compare VLANs



If DNS works on one VLAN but not another, compare:



```text

DHCP DNS settings

Firewall rules

Routing

DNS server reachability

Resolver configuration

Client configuration

```



Example:



```text

VLAN 10 → DNS failure

VLAN 30 → DNS works

```



This suggests the DNS server itself may not be completely unavailable.



The problem may be specific to VLAN 10.



\---



\# Step 18 – Check Firewall Rules



A DNS server on another VLAN requires network access.



For example:



```text

VLAN 10 Client

&#x20;     ↓

UDP/TCP 53

&#x20;     ↓

DNS Server on VLAN 30

```



Review pfSense rules on the source VLAN.



Confirm that required DNS traffic is permitted.



\---



\# Step 19 – Use Packet Capture



Packet capture can determine whether DNS queries reach the server.



Linux:



```bash

sudo tcpdump -ni ens192 port 53

```



Specific client:



```bash

sudo tcpdump -ni ens192 host <CLIENT-IP> and port 53

```



This can reveal:



```text

Query arrives

Response leaves

Query arrives but no response

No query arrives

```



Each result points to a different troubleshooting path.



\---



\# Step 20 – Check Which Address Is Returned



DNS may be responding successfully but returning an unexpected address.



Windows:



```powershell

Resolve-DnsName <HOSTNAME>

```



Linux:



```bash

dig <HOSTNAME>

```



Verify that the returned IP address matches the intended host.



DNS success does not automatically mean DNS correctness.



\---



\# Step 21 – Check the Hosts File



Windows:



```text

C:\\Windows\\System32\\drivers\\etc\\hosts

```



Linux:



```text

/etc/hosts

```



A manual hosts entry can override normal DNS resolution.



Review it when a single hostname behaves differently from other systems.



Do not add hosts entries as a permanent workaround for a DNS infrastructure problem unless there is a specific design requirement.



\---



\# Step 22 – Check DNS Suffixes



Internal short-name resolution may depend on a DNS suffix.



Windows:



```powershell

ipconfig /all

```



Review:



```text

Primary DNS Suffix

Connection-specific DNS Suffix

DNS Suffix Search List

```



Test the fully qualified domain name:



```powershell

Resolve-DnsName server.example.local

```



If the FQDN works but the short hostname does not, investigate suffix/search configuration.



\---



\# Step 23 – Active Directory Considerations



Domain-joined Windows systems should generally use the DNS infrastructure that hosts or can resolve the Active Directory DNS namespace.



Using arbitrary public DNS directly on domain clients can cause problems locating:



```text

Domain Controllers

Kerberos services

LDAP services

Global Catalog

Domain resources

```



External Internet names can be resolved through appropriate forwarding from the internal DNS infrastructure.



\---



\# Step 24 – Check Active Directory SRV Records



Example:



```powershell

nslookup -type=SRV \_ldap.\_tcp.dc.\_msdcs.<DOMAIN>

```



Or:



```powershell

Resolve-DnsName -Type SRV \_ldap.\_tcp.dc.\_msdcs.<DOMAIN>

```



These records help domain clients locate Domain Controllers.



\---



\# Step 25 – Check Name Resolution Before Azure Troubleshooting



Cloud-connected services such as Azure Arc require DNS.



Before troubleshooting the agent:



```powershell

Resolve-DnsName management.azure.com

```



or Linux:



```bash

dig management.azure.com

```



A DNS problem can appear as:



```text

Azure Arc failure

Agent connectivity problem

Cloud service unavailable

```



when the underlying cause is name resolution.



\---



\# Step 26 – DNSSEC Considerations



DNSSEC provides validation of DNS data authenticity.



A DNSSEC configuration problem can result in resolution failures even when basic network connectivity is functioning.



When troubleshooting DNSSEC, distinguish between:



```text

DNS record configuration

Registrar DS record

Authoritative DNS configuration

Resolver validation

Propagation

```



Avoid disabling DNSSEC permanently simply to make a resolution problem disappear without identifying the actual configuration issue.



\---



\# Step 27 – Browser Failure Does Not Automatically Mean DNS Failure



A website may fail because of:



```text

DNS

TLS

Proxy

Web filtering

Firewall

Application issue

Server outage

Browser cache

```



Test DNS independently:



```powershell

Resolve-DnsName <DOMAIN>

```



Then test HTTPS:



```powershell

Test-NetConnection <DOMAIN> -Port 443

```



This separates name resolution from application connectivity.



\---



\# Troubleshooting Matrix



| Observation | Likely Investigation Area |

|---|---|

| Gateway unreachable | Network/VLAN |

| IP works, hostname fails | DNS |

| DNS server unreachable | Routing/firewall |

| One DNS server works, another fails | Resolver/server configuration |

| External names fail on DNS server | Forwarders/upstream connectivity |

| One VLAN affected | DHCP/firewall/VLAN configuration |

| FQDN works, short name fails | DNS suffix/search list |

| DNS returns wrong IP | DNS record/cache |

| Query reaches server, no reply | DNS service/firewall/configuration |

| DNS works, website still fails | HTTPS/proxy/filtering/application |



\---



\# Example Lab Troubleshooting Scenario



\## Symptom



A client had general network connectivity but a website was not accessible when using its existing DNS configuration.



The investigation separated:



```text

Network connectivity

&#x20;       from

DNS resolution

```



rather than immediately changing firewall or VLAN configuration.



\---



\## Test 1 – Network



```powershell

ping 8.8.8.8

```



If successful:



```text

Basic Internet routing is available.

```



\---



\## Test 2 – Existing DNS



```powershell

nslookup <DOMAIN>

```



Review the DNS server being queried and the returned result.



\---



\## Test 3 – Alternative Internal DNS



Configure or query the intended internal DNS server and repeat the test.



Example:



```powershell

Resolve-DnsName <DOMAIN> -Server <INTERNAL-DNS-IP>

```



If resolution succeeds through the internal DNS server, investigate the original resolver configuration.



\---



\## Test 4 – DHCP



If clients should use the internal DNS server, verify the DHCP configuration for that VLAN.



Then renew:



```powershell

ipconfig /release

ipconfig /renew

```



Confirm:



```powershell

ipconfig /all

```



\---



\# Validation



After correcting a DNS problem, validate:



```text

Correct IP configuration

&#x20;       ↓

Correct DNS server assigned

&#x20;       ↓

DNS server reachable

&#x20;       ↓

Internal names resolve

&#x20;       ↓

External names resolve

&#x20;       ↓

Required application works

```



Test both DNS and the application that originally failed.



\---



\# Root Cause Examples



Possible confirmed causes include:



```text

Incorrect DHCP DNS setting

Incorrect static DNS configuration

DNS server unreachable across VLAN

Firewall blocking DNS

DNS service stopped

Incorrect forwarder

Stale DNS cache

Incorrect DNS record

Missing DNS suffix

Hosts file override

DNSSEC configuration issue

Upstream resolver failure

```



Record the cause supported by evidence rather than simply recording the workaround.



\---



\# Lessons Learned



\- Separate DNS problems from general network connectivity problems.

\- Test an IP address before testing a hostname.

\- Identify which DNS server the client is actually using.

\- Query DNS servers directly when comparing resolver behaviour.

\- Verify DHCP DNS settings after network changes.

\- Remember that TCP port 53 testing does not completely validate UDP DNS.

\- Check forwarding when internal DNS works for local names but not external names.

\- Use packet capture when necessary to confirm DNS query and response flow.

\- Domain clients should use DNS capable of resolving the Active Directory namespace.

\- Do not use hosts-file entries to hide infrastructure problems.

\- DNS success does not guarantee the returned address is correct.

\- Validate the original application after resolving the DNS issue.

