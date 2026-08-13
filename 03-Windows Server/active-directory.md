\# Active Directory Domain Services



\## Overview



Active Directory Domain Services (AD DS) is Microsoft's directory service used to centrally manage users, computers, groups, authentication, permissions, and other resources within a Windows domain.



In my lab, Active Directory provides centralised identity and authentication services for Windows servers and client devices.



\---



\## Purpose



Active Directory is used to:



\- Centrally manage users and computers

\- Authenticate domain users

\- Control access to network resources

\- Apply Group Policy

\- Manage security groups

\- Join computers to the domain

\- Provide centralised identity management

\- Support DNS-integrated domain services



\---



\## Check Domain Controller Information



Display information about the current domain controller:



```powershell

Get-ADDomainController

```



Display all domain controllers:



```powershell

Get-ADDomainController -Filter \*

```



\---



\## Check Active Directory Domain



```powershell

Get-ADDomain

```



Display forest information:



```powershell

Get-ADForest

```



\---



\## Check Active Directory Services



Check whether Active Directory Domain Services is running:



```powershell

Get-Service NTDS

```



Check DNS:



```powershell

Get-Service DNS

```



\---



\## Active Directory Health Check



Run Domain Controller diagnostics:



```cmd

dcdiag

```



Run a more detailed diagnostic:



```cmd

dcdiag /v

```



Check DNS specifically:



```cmd

dcdiag /test:dns

```



\---



\## Check Replication



Display replication status:



```cmd

repadmin /replsummary

```



Display detailed replication information:



```cmd

repadmin /showrepl

```



This is particularly useful in environments containing multiple domain controllers.



\---



\## Find the Current Domain Controller



```cmd

echo %LOGONSERVER%

```



PowerShell alternative:



```powershell

$env:LOGONSERVER

```



\---



\## Check Domain Information



```cmd

systeminfo

```



Look for:



```text

Domain:

```



\---



\## Check Computer Domain Membership



PowerShell:



```powershell

Get-CimInstance Win32\_ComputerSystem | Select-Object Name, Domain, PartOfDomain

```



\---



\## Join a Computer to the Domain



PowerShell:



```powershell

Add-Computer -DomainName "yourdomain.local" -Credential (Get-Credential) -Restart

```



Replace:



```text

yourdomain.local

```



with the appropriate Active Directory domain.



> Do not store real administrative passwords or other credentials in the GitHub repository.



\---



\## Test Domain Controller Discovery



```cmd

nltest /dsgetdc:yourdomain.local

```



Check secure channel:



```cmd

nltest /sc\_verify:yourdomain.local

```



\---



\## Test DNS Resolution



Active Directory depends heavily on DNS.



```powershell

Resolve-DnsName yourdomain.local

```



Or:



```cmd

nslookup yourdomain.local

```



Check the Domain Controller:



```cmd

nslookup dc.yourdomain.local

```



\---



\## Check Active Directory Users



```powershell

Get-ADUser -Filter \*

```



Find a specific user:



```powershell

Get-ADUser -Identity username

```



Display additional properties:



```powershell

Get-ADUser -Identity username -Properties \*

```



\---



\## Check Active Directory Computers



```powershell

Get-ADComputer -Filter \*

```



Find a specific computer:



```powershell

Get-ADComputer -Identity COMPUTERNAME

```



\---



\## Check Active Directory Groups



```powershell

Get-ADGroup -Filter \*

```



Check members of a group:



```powershell

Get-ADGroupMember -Identity "Domain Admins"

```



\---



\## Useful Authentication Event IDs



Some important Windows Security Event IDs include:



| Event ID | Description |

|---|---|

| 4624 | Successful logon |

| 4625 | Failed logon |

| 4634 | Account logged off |

| 4648 | Logon using explicit credentials |

| 4672 | Special privileges assigned to new logon |

| 4720 | User account created |

| 4722 | User account enabled |

| 4725 | User account disabled |

| 4726 | User account deleted |

| 4728 | Member added to global security group |

| 4732 | Member added to local security group |

| 4740 | User account locked out |



These events are particularly useful for security monitoring and Microsoft Sentinel detection rules.



\---



\## Troubleshooting



\### Computer Cannot Join the Domain



First verify network connectivity:



```cmd

ping <domain-controller-IP>

```



Then verify DNS:



```cmd

nslookup yourdomain.local

```



Check the client's DNS configuration:



```cmd

ipconfig /all

```



The domain-joined client should normally use the appropriate internal Active Directory DNS server rather than a public DNS resolver for AD name resolution.



\---



\### Domain Controller Cannot Be Located



Run:



```cmd

nltest /dsgetdc:yourdomain.local

```



Then:



```cmd

dcdiag /test:dns

```



Check DNS configuration:



```cmd

ipconfig /all

```



\---



\### Authentication Problems



Check time:



```cmd

w32tm /query /status

```



Check the secure channel:



```cmd

nltest /sc\_verify:yourdomain.local

```



Kerberos authentication is sensitive to significant time differences between systems.



\---



\## Validation



A basic Active Directory health check can include:



```cmd

dcdiag

```



```cmd

dcdiag /test:dns

```



```cmd

repadmin /replsummary

```



```powershell

Get-ADDomain

```



```powershell

Get-ADDomainController

```



```powershell

Get-Service NTDS

```



\---



\## Security Considerations



\- Limit membership of privileged groups such as Domain Admins.

\- Use separate administrative accounts where appropriate.

\- Monitor failed authentication attempts.

\- Audit privileged account changes.

\- Apply least privilege.

\- Keep domain controllers patched.

\- Protect administrative credentials.

\- Monitor account creation and group membership changes.

\- Forward relevant security events to the SIEM.

\- Never store passwords, secrets, tokens or private keys in GitHub.



\---



\## Lessons Learned



\- DNS should be one of the first things checked when Active Directory authentication or domain joining fails.

\- A successful ping does not prove that Active Directory services are functioning correctly.

\- `dcdiag` provides a quick way to identify Domain Controller health problems.

\- `repadmin` is important when troubleshooting replication between multiple Domain Controllers.

\- Windows Security Event Logs provide valuable authentication telemetry for Microsoft Sentinel.

\- Failed logons should be investigated in context rather than automatically treated as malicious activity.

\- Centralising Active Directory logs in a SIEM improves detection, investigation and incident response.

