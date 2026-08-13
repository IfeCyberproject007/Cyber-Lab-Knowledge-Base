\# Windows Server Troubleshooting



\## Overview



This page provides a quick-reference troubleshooting workflow for common Windows Server, Active Directory, DNS, networking, authentication, services, and security issues.



The objective is to troubleshoot systematically rather than making configuration changes before identifying the cause.



\---



\## Basic Troubleshooting Workflow



When investigating an issue, check:



```text

1\. What changed?

2\. Is the server reachable?

3\. Is DNS working?

4\. Is the required service running?

5\. Is the required port listening?

6\. Is the firewall allowing the traffic?

7\. Are there relevant Event Logs?

8\. Is Active Directory authentication working?

9\. Is Group Policy applying?

10\. Is the issue local, network, identity, or application related?

```



\---



\# System Information



\## Hostname



```cmd

hostname

```



PowerShell:



```powershell

$env:COMPUTERNAME

```



\---



\## Operating System Information



```cmd

systeminfo

```



PowerShell:



```powershell

Get-ComputerInfo

```



\---



\## Current User



```cmd

whoami

```



Check groups:



```cmd

whoami /groups

```



Check privileges:



```cmd

whoami /priv

```



\---



\# Network Troubleshooting



\## Check IP Configuration



```cmd

ipconfig /all

```



PowerShell:



```powershell

Get-NetIPConfiguration

```



\---



\## Check Network Adapter



```powershell

Get-NetAdapter

```



\---



\## Test Gateway



```cmd

ping <gateway-IP>

```



\---



\## Test Remote Server



```cmd

ping <server-IP>

```



Remember that ping only tests ICMP connectivity.



\---



\## Test a TCP Port



```powershell

Test-NetConnection <server> -Port <port>

```



Example:



```powershell

Test-NetConnection server01 -Port 443

```



\---



\## Check Routing



```cmd

route print

```



PowerShell:



```powershell

Get-NetRoute

```



\---



\## Trace Network Path



```cmd

tracert <destination>

```



\---



\# DNS Troubleshooting



Check DNS configuration:



```cmd

ipconfig /all

```



Test resolution:



```cmd

nslookup yourdomain.local

```



PowerShell:



```powershell

Resolve-DnsName yourdomain.local

```



Clear DNS cache:



```cmd

ipconfig /flushdns

```



Register DNS:



```cmd

ipconfig /registerdns

```



\---



\# Active Directory Troubleshooting



\## Find Domain Controller



```cmd

nltest /dsgetdc:yourdomain.local

```



\---



\## Check Secure Channel



```cmd

nltest /sc\_verify:yourdomain.local

```



\---



\## Domain Controller Health



```cmd

dcdiag

```



Detailed:



```cmd

dcdiag /v

```



DNS test:



```cmd

dcdiag /test:dns

```



\---



\## Replication



```cmd

repadmin /replsummary

```



Detailed:



```cmd

repadmin /showrepl

```



\---



\# Authentication Troubleshooting



\## Check Logon Server



```cmd

echo %LOGONSERVER%

```



\---



\## Check Failed Logons



Look for:



```text

Event ID 4625

```



PowerShell:



```powershell

Get-WinEvent -FilterHashtable @{

&#x20;   LogName='Security'

&#x20;   Id=4625

} -MaxEvents 20

```



\---



\## Check Account Lockouts



```powershell

Search-ADAccount -LockedOut

```



Relevant event:



```text

4740

```



\---



\## Check Time Synchronisation



```cmd

w32tm /query /status

```



Check source:



```cmd

w32tm /query /source

```



Time synchronisation is important for Kerberos authentication.



\---



\# Group Policy Troubleshooting



Force refresh:



```cmd

gpupdate /force

```



Check applied policies:



```cmd

gpresult /r

```



Generate detailed report:



```cmd

gpresult /h C:\\Temp\\gpresult.html

```



Graphical Resultant Set of Policy:



```cmd

rsop.msc

```



\---



\# Service Troubleshooting



List services:



```powershell

Get-Service

```



Check a service:



```powershell

Get-Service ServiceName

```



Restart:



```powershell

Restart-Service ServiceName

```



Check executable and service account:



```powershell

Get-CimInstance Win32\_Service |

Where-Object {$\_.Name -eq "ServiceName"} |

Select-Object Name, State, StartMode, StartName, PathName

```



\---



\# Port Troubleshooting



Check listening TCP ports:



```powershell

Get-NetTCPConnection -State Listen

```



Alternative:



```cmd

netstat -ano

```



Identify process:



```powershell

Get-Process -Id <PID>

```



\---



\# Firewall Troubleshooting



Check firewall profiles:



```powershell

Get-NetFirewallProfile

```



Check network profile:



```powershell

Get-NetConnectionProfile

```



Check firewall rules:



```powershell

Get-NetFirewallRule

```



Test the application port before considering firewall changes:



```powershell

Test-NetConnection <server> -Port <port>

```



Avoid disabling the Windows Firewall simply to determine whether it is causing the problem.



\---



\# Event Log Troubleshooting



Open Event Viewer:



```cmd

eventvwr.msc

```



Check:



```text

Windows Logs

├── Application

├── Security

└── System

```



Recent System events:



```powershell

Get-WinEvent -LogName System -MaxEvents 50

```



Recent Security events:



```powershell

Get-WinEvent -LogName Security -MaxEvents 50

```



\---



\# Disk Troubleshooting



Check disks:



```powershell

Get-Disk

```



Check volumes:



```powershell

Get-Volume

```



Check filesystem:



```cmd

chkdsk

```



\---



\# CPU and Memory



Check processes:



```powershell

Get-Process |

Sort-Object CPU -Descending |

Select-Object -First 10

```



Check memory-intensive processes:



```powershell

Get-Process |

Sort-Object WorkingSet -Descending |

Select-Object -First 10

```



\---



\# Windows Update



Check Windows Update service:



```powershell

Get-Service wuauserv

```



Restart if appropriate:



```powershell

Restart-Service wuauserv

```



\---



\# Security Troubleshooting



When investigating suspicious activity, consider:



```text

User

↓

Authentication

↓

Process

↓

Network Connection

↓

File / Registry Activity

↓

Persistence

↓

Security Controls

```



Correlate information from:



\- Windows Event Logs

\- Microsoft Defender XDR

\- Microsoft Sentinel

\- Firewall logs

\- Identity logs

\- Network telemetry



\---



\# Useful Security Events



| Event ID | Description |

|---|---|

| 1102 | Security log cleared |

| 4624 | Successful logon |

| 4625 | Failed logon |

| 4648 | Explicit credentials used |

| 4672 | Special privileges assigned |

| 4688 | Process created |

| 4720 | User created |

| 4725 | User disabled |

| 4726 | User deleted |

| 4728 | User added to global security group |

| 4732 | User added to local security group |

| 4740 | Account locked out |

| 7045 | Service installed |



\---



\# Quick Diagnostic Commands



```cmd

hostname

whoami

ipconfig /all

ping <gateway>

nslookup <domain>

tracert <destination>

nltest /dsgetdc:<domain>

gpresult /r

w32tm /query /status

netstat -ano

```



PowerShell:



```powershell

Get-NetIPConfiguration

Get-NetAdapter

Get-Service

Get-NetFirewallProfile

Get-NetConnectionProfile

Get-WinEvent -LogName System -MaxEvents 20

```



\---



\## Troubleshooting Principle



Avoid changing multiple settings simultaneously.



A better approach is:



```text

Observe

&#x20;  ↓

Gather Evidence

&#x20;  ↓

Form a Hypothesis

&#x20;  ↓

Test

&#x20;  ↓

Make One Change

&#x20;  ↓

Validate

&#x20;  ↓

Document

```



This makes it easier to identify the actual root cause and reverse changes if required.



\---



\## Lessons Learned



\- Start with basic connectivity before investigating complex causes.

\- DNS should be checked early in Active Directory problems.

\- A successful ping does not prove that the required application port is available.

\- Event Viewer often provides the evidence needed to identify the actual problem.

\- `Test-NetConnection` is useful for distinguishing basic connectivity from application-port problems.

\- Avoid disabling security controls as the first troubleshooting step.

\- Change one thing at a time and validate the result.

\- Document successful fixes so they can be reused during future incidents.

\- Correlating Windows, identity, endpoint and network telemetry provides better investigation context than examining a single log source.

