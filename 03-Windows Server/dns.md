\# Windows Server DNS



\## Overview



Domain Name System (DNS) translates hostnames into IP addresses.



In an Active Directory environment, DNS is particularly important because domain-joined computers use DNS to locate Domain Controllers and Active Directory services.



\---



\## Purpose



Windows Server DNS can provide:



\- Hostname resolution

\- Active Directory service discovery

\- Forward and reverse DNS lookups

\- DNS zones and records

\- Dynamic DNS registration

\- Internal name resolution



\---



\## Check DNS Configuration



Display the current network configuration:



```cmd

ipconfig /all

```



PowerShell:



```powershell

Get-DnsClientServerAddress

```



\---



\## Test DNS Resolution



Using `nslookup`:



```cmd

nslookup server01

```



Check a fully qualified domain name:



```cmd

nslookup server01.yourdomain.local

```



PowerShell alternative:



```powershell

Resolve-DnsName server01.yourdomain.local

```



\---



\## Check the DNS Server



```cmd

nslookup

```



The output should show the DNS server currently being queried.



Exit with:



```text

exit

```



\---



\## Check DNS Service



On the DNS server:



```powershell

Get-Service DNS

```



Detailed status:



```powershell

Get-Service DNS | Format-List \*

```



Restart the DNS service:



```powershell

Restart-Service DNS

```



\---



\## View DNS Zones



PowerShell:



```powershell

Get-DnsServerZone

```



\---



\## View DNS Records



Display records within a zone:



```powershell

Get-DnsServerResourceRecord -ZoneName "yourdomain.local"

```



\---



\## Create an A Record



Example:



```powershell

Add-DnsServerResourceRecordA `

\-Name "server01" `

\-ZoneName "yourdomain.local" `

\-IPv4Address "10.1.30.50"

```



This creates a hostname-to-IP mapping.



\---



\## Reverse DNS Lookup



Test reverse resolution:



```cmd

nslookup 10.1.30.50

```



Reverse lookup zones map:



```text

IP Address → Hostname

```



\---



\## Clear DNS Cache



Client:



```cmd

ipconfig /flushdns

```



PowerShell:



```powershell

Clear-DnsClientCache

```



\---



\## Display DNS Cache



```cmd

ipconfig /displaydns

```



\---



\## Register DNS Records



Force the computer to register its DNS records:



```cmd

ipconfig /registerdns

```



\---



\## Renew Network Configuration



Release DHCP address:



```cmd

ipconfig /release

```



Renew:



```cmd

ipconfig /renew

```



\---



\## Test DNS Port



DNS normally uses TCP and UDP port 53.



PowerShell:



```powershell

Test-NetConnection <DNS-Server-IP> -Port 53

```



Example:



```powershell

Test-NetConnection 10.1.30.10 -Port 53

```



\---



\## Active Directory DNS Test



Run:



```cmd

dcdiag /test:dns

```



This checks DNS configuration related to the Domain Controller.



\---



\## Check Active Directory SRV Records



Active Directory uses SRV records to locate services such as Domain Controllers.



Example:



```cmd

nslookup -type=SRV \_ldap.\_tcp.dc.\_msdcs.yourdomain.local

```



These records are important when troubleshooting domain authentication and Domain Controller discovery.



\---



\## Troubleshooting



\### Hostname Does Not Resolve



Check:



```cmd

ipconfig /all

```



Then:



```cmd

nslookup hostname

```



Clear the local cache:



```cmd

ipconfig /flushdns

```



Try again.



\---



\### IP Address Works but Hostname Does Not



For example:



```cmd

ping 10.1.30.10

```



works, but:



```cmd

ping dc.yourdomain.local

```



fails.



This strongly suggests a DNS or name-resolution issue.



Check:



```cmd

nslookup dc.yourdomain.local

```



\---



\### Domain Join Fails



Check which DNS server the client is using:



```cmd

ipconfig /all

```



Then test the domain:



```cmd

nslookup yourdomain.local

```



Check Domain Controller discovery:



```cmd

nltest /dsgetdc:yourdomain.local

```



\---



\## Validation



A useful DNS validation sequence is:



```cmd

ipconfig /all

```



```cmd

nslookup yourdomain.local

```



```powershell

Resolve-DnsName yourdomain.local

```



```cmd

nltest /dsgetdc:yourdomain.local

```



```cmd

dcdiag /test:dns

```



\---



\## Security Considerations



\- Restrict unnecessary DNS zone transfers.

\- Keep DNS servers patched.

\- Monitor unexpected DNS configuration changes.

\- Protect Active Directory-integrated DNS zones.

\- Monitor suspicious DNS queries where appropriate.

\- Use secure dynamic updates for AD-integrated zones.

\- Avoid exposing internal DNS unnecessarily to external networks.



\---



\## Lessons Learned



\- DNS is critical to Active Directory and should be checked early when authentication or domain joining fails.

\- Successful IP connectivity does not guarantee DNS is functioning.

\- `nslookup` and `Resolve-DnsName` are useful first-line troubleshooting tools.

\- `ipconfig /flushdns` can resolve issues caused by stale cached records.

\- `dcdiag /test:dns` is useful for diagnosing DNS problems affecting a Domain Controller.

\- Active Directory SRV records are essential for Domain Controller and service discovery.

