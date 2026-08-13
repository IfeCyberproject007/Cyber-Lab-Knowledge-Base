\# Brute-Force and Failed Logon Investigation



\## Overview



Repeated authentication failures can indicate several different situations, including:



\- Brute-force attacks

\- Password spraying

\- Credential stuffing

\- RDP attacks

\- Stale credentials

\- Misconfigured services

\- Scheduled tasks using old passwords

\- Users repeatedly entering an incorrect password



A failed-logon alert therefore requires investigation before it can be classified as malicious.



This playbook provides a structured workflow for investigating repeated authentication failures using:



```text

Microsoft Defender XDR

Microsoft Sentinel

KQL

Windows Security Events

PowerShell

Firewall and network telemetry

```



The investigation workflow is:



```text

Failed Logon Alert

&#x20;       ↓

Identify Account

&#x20;       ↓

Identify Source IP

&#x20;       ↓

Identify Device

&#x20;       ↓

Determine Logon Type

&#x20;       ↓

Count Failures

&#x20;       ↓

Check Successful Logons

&#x20;       ↓

Review Post-Authentication Activity

&#x20;       ↓

Scope Across Environment

&#x20;       ↓

Classify

&#x20;       ↓

Contain / Tune / Close

```



\---



\# Authentication Attack Types



It is useful to distinguish between several authentication attack patterns.



\---



\# Brute Force



A brute-force attack typically involves many password attempts against an account.



Conceptually:



```text

One Account

&#x20;   ↑

Password 1

Password 2

Password 3

Password 4

Password 5

...

```



Example:



```text

attacker

&#x20;  ↓

admin + password1

admin + password2

admin + password3

admin + password4

```



\---



\# Password Spraying



Password spraying typically involves trying a small number of passwords against many accounts.



Conceptually:



```text

Password123

&#x20;    ↓

user01

user02

user03

user04

user05

```



This may generate fewer failures per individual account than traditional brute force.



\---



\# Credential Stuffing



Credential stuffing involves attempting previously compromised username/password combinations against another service.



Conceptually:



```text

Previously Stolen Credentials

&#x20;           ↓

&#x20;     Authentication

&#x20;           ↓

&#x20;    Target Environment

```



\---



\# RDP Brute Force



Remote Desktop is a common authentication target when exposed or reachable.



RDP commonly uses:



```text

TCP 3389

```



Windows successful and failed authentication events may provide information about RemoteInteractive logons.



\---



\# Important Principle



Repeated failed logons do \*\*not automatically mean an attack occurred\*\*.



Common legitimate causes include:



```text

Expired password

Old saved credentials

Mapped drive

Scheduled task

Windows service

Mobile device

Disconnected RDP session

User typing the wrong password

Application using cached credentials

```



The objective of the investigation is to determine the actual cause.



\---



\# 1. Start with the Alert



Record:



```text

Alert:

Timestamp:

Severity:

Account:

Device:

Source IP:

Destination:

Logon Type:

Failure Count:

Detection Source:

```



Example:



```text

Alert:

Multiple Failed Logons



Device:

<DEVICE>



Account:

<USER>



Source IP:

<SOURCE-IP>



Failed Attempts:

8



Detection Source:

Microsoft Sentinel

```



\---



\# 2. Understand the Detection



Before investigating, review the rule that generated the alert.



A simple Defender XDR hunting query might be:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonFailed"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   RemoteIP,

&#x20;   LogonType

| order by Timestamp desc

```



This provides individual failed authentication events.



\---



\# Threshold Detection



For detecting repeated failures, aggregation is useful.



Example:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1h)

| where ActionType == "LogonFailed"

| summarize

&#x20;   FailedAttempts = count(),

&#x20;   FirstAttempt = min(Timestamp),

&#x20;   LastAttempt = max(Timestamp)

&#x20;   by DeviceName,

&#x20;      AccountName,

&#x20;      RemoteIP,

&#x20;      LogonType

| where FailedAttempts > 5

| order by FailedAttempts desc

```



This identifies combinations exceeding the chosen threshold.



The threshold should be tuned to the environment.



\---



\# Why Time Window Matters



These two patterns are very different:



```text

6 failures in 2 minutes

```



and:



```text

6 failures in 24 hours

```



The first may indicate automated activity.



The second could represent ordinary user mistakes.



Always consider:



```text

Count

Frequency

Duration

Source

Account

Logon Type

```



\---



\# 3. Identify the Account



Investigate the account involved.



Questions include:



```text

Is this a valid account?

Is it enabled?

Is it privileged?

Is it a service account?

Is it normally used on this device?

Has it generated previous alerts?

```



\---



\# Hunt the Account



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where AccountName =\~ "<USER>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   ActionType,

&#x20;   LogonType,

&#x20;   RemoteIP

| order by Timestamp asc

```



This helps establish the account's recent authentication history.



\---



\# 4. Identify the Source IP



The source IP is one of the most important investigation pivots.



Query:



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where RemoteIP == "<SOURCE-IP>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   ActionType,

&#x20;   LogonType,

&#x20;   RemoteIP

| order by Timestamp asc

```



Ask:



```text

Is the IP internal?

Is it external?

Is it a known firewall?

Is it a VPN address?

Is it another workstation?

Is it expected infrastructure?

```



\---



\# Internal vs External Source



An internal source might indicate:



```text

Misconfigured service

Compromised internal endpoint

Lateral movement

Administrator activity

Application authentication

```



An external source might indicate:



```text

Internet scanning

RDP attack

VPN authentication attempt

Credential attack

```



The source location alone does not determine intent.



\---



\# 5. Identify the Target Device



Determine:



```text

Hostname

Operating system

Device role

IP address

Network segment

Exposure

Criticality

Recent alerts

```



A failed login against a Domain Controller may have a different risk profile from one against a test workstation.



\---



\# Device-Specific Failures



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where ActionType == "LogonFailed"

| project

&#x20;   Timestamp,

&#x20;   AccountName,

&#x20;   RemoteIP,

&#x20;   LogonType

| order by Timestamp asc

```



\---



\# 6. Determine Logon Type



Logon type provides important context.



Common Windows logon types include:



| Logon Type | Description |

|---|---|

| 2 | Interactive |

| 3 | Network |

| 4 | Batch |

| 5 | Service |

| 7 | Unlock |

| 8 | NetworkCleartext |

| 9 | NewCredentials |

| 10 | RemoteInteractive |

| 11 | CachedInteractive |



\---



\# RemoteInteractive



Logon Type:



```text

10

```



commonly represents Remote Desktop or another RemoteInteractive authentication scenario.



Repeated failures with Logon Type 10 should prompt investigation into remote access.



\---



\# Network Logon



Logon Type:



```text

3

```



can be associated with network access such as:



```text

File shares

Network authentication

Remote services

Applications

```



It should not automatically be interpreted as RDP.



\---



\# Service Logon



Logon Type:



```text

5

```



may indicate a Windows service attempting authentication.



Repeated failures may therefore be caused by an outdated service-account password.



\---



\# Batch Logon



Logon Type:



```text

4

```



can be associated with scheduled or batch activity.



Repeated failures may point toward:



```text

Scheduled task

Old credentials

Automation

```



\---



\# 7. Examine the Failure Pattern



Count failures by account:



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where ActionType == "LogonFailed"

| summarize

&#x20;   FailedAttempts = count()

&#x20;   by AccountName

| order by FailedAttempts desc

```



\---



\# Count by Source IP



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where ActionType == "LogonFailed"

| summarize

&#x20;   FailedAttempts = count(),

&#x20;   Accounts = dcount(AccountName),

&#x20;   Devices = dcount(DeviceName)

&#x20;   by RemoteIP

| order by FailedAttempts desc

```



This can help identify a source targeting multiple accounts or devices.



\---



\# Count by Account and Source



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where ActionType == "LogonFailed"

| summarize

&#x20;   FailedAttempts = count(),

&#x20;   FirstSeen = min(Timestamp),

&#x20;   LastSeen = max(Timestamp)

&#x20;   by AccountName,

&#x20;      RemoteIP

| order by FailedAttempts desc

```



\---



\# Identify Password-Spray Pattern



One useful approach is to look for a source IP attempting many different accounts:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1h)

| where ActionType == "LogonFailed"

| summarize

&#x20;   FailedAttempts = count(),

&#x20;   TargetAccounts = dcount(AccountName),

&#x20;   AccountList = make\_set(AccountName, 20)

&#x20;   by RemoteIP

| where TargetAccounts >= 5

| order by TargetAccounts desc

```



Thresholds should be adjusted to the environment.



\---



\# Identify Brute-Force Pattern



A possible brute-force pattern is many failures against the same account from the same source:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1h)

| where ActionType == "LogonFailed"

| summarize

&#x20;   FailedAttempts = count(),

&#x20;   FirstAttempt = min(Timestamp),

&#x20;   LastAttempt = max(Timestamp)

&#x20;   by AccountName,

&#x20;      RemoteIP,

&#x20;      DeviceName

| where FailedAttempts > 5

| order by FailedAttempts desc

```



\---



\# 8. Check for Successful Authentication



This is one of the most important investigation steps.



Ask:



```text

Did the authentication failures eventually succeed?

```



A sequence such as:



```text

Failed

Failed

Failed

Failed

Success

```



can significantly increase the severity of the incident.



\---



\# Review All Authentication Activity



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where AccountName =\~ "<USER>"

| where RemoteIP == "<SOURCE-IP>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   ActionType,

&#x20;   LogonType,

&#x20;   RemoteIP

| order by Timestamp asc

```



Review the actual `ActionType` values returned in the environment.



\---



\# Search for Successful Logons



Where the telemetry uses `LogonSuccess`:



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where AccountName =\~ "<USER>"

| where ActionType == "LogonSuccess"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   RemoteIP,

&#x20;   LogonType

| order by Timestamp asc

```



If no results appear, inspect the available `ActionType` values rather than assuming there were no successful logons.



\---



\# Discover Available Action Types



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| summarize Count = count() by ActionType

| order by Count desc

```



This is useful when working with unfamiliar telemetry.



\---



\# 9. Windows Event ID 4625



Windows Security Event ID:



```text

4625

```



represents a failed logon.



Local query:



```powershell

Get-WinEvent `

&#x20;   -FilterHashtable @{

&#x20;       LogName   = "Security"

&#x20;       Id        = 4625

&#x20;       StartTime = (Get-Date).AddDays(-1)

&#x20;   }

```



\---



\# Recent 4625 Events



```powershell

Get-WinEvent `

&#x20;   -FilterHashtable @{

&#x20;       LogName = "Security"

&#x20;       Id      = 4625

&#x20;   } `

&#x20;   -MaxEvents 50 |

Select-Object TimeCreated,

&#x20;             Id,

&#x20;             Message

```



The event message may contain information such as:



```text

Account name

Logon type

Source workstation

Source network address

Failure reason

Status

Substatus

```



\---



\# 10. Windows Event ID 4624



Event ID:



```text

4624

```



represents a successful logon.



Query:



```powershell

Get-WinEvent `

&#x20;   -FilterHashtable @{

&#x20;       LogName   = "Security"

&#x20;       Id        = 4624

&#x20;       StartTime = (Get-Date).AddDays(-1)

&#x20;   }

```



Use this to determine whether failed authentication was followed by successful access.



\---



\# Correlate 4625 and 4624



Conceptually:



```text

4625

&#x20; ↓

4625

&#x20; ↓

4625

&#x20; ↓

4624

&#x20; ↓

Investigate Successful Access

```



This sequence should receive more attention than isolated authentication failures.



\---



\# 11. Microsoft Sentinel SecurityEvent



If Windows Security events are being collected into Sentinel, query:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

| project

&#x20;   TimeGenerated,

&#x20;   Computer,

&#x20;   Account,

&#x20;   IpAddress,

&#x20;   LogonType

| order by TimeGenerated desc

```



\---



\# Failed Logon Threshold in Sentinel



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| where EventID == 4625

| summarize

&#x20;   FailedAttempts = count(),

&#x20;   FirstAttempt = min(TimeGenerated),

&#x20;   LastAttempt = max(TimeGenerated)

&#x20;   by Account,

&#x20;      IpAddress,

&#x20;      Computer

| where FailedAttempts > 5

| order by FailedAttempts desc

```



\---



\# Check Successful Logons in Sentinel



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4624

| project

&#x20;   TimeGenerated,

&#x20;   Computer,

&#x20;   Account,

&#x20;   IpAddress,

&#x20;   LogonType

| order by TimeGenerated desc

```



\---



\# Correlate a Specific Account and IP



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID in (4624, 4625)

| where Account has "<USER>"

| where IpAddress == "<SOURCE-IP>"

| project

&#x20;   TimeGenerated,

&#x20;   EventID,

&#x20;   Computer,

&#x20;   Account,

&#x20;   IpAddress,

&#x20;   LogonType

| order by TimeGenerated asc

```



This creates a simple authentication timeline.



\---



\# 12. Investigate RDP



If the evidence suggests RemoteInteractive authentication, investigate RDP activity.



Relevant information includes:



```text

Source IP

Destination device

Account

Timestamp

Logon Type

Successful/failed status

```



\---



\# RDP Port



RDP commonly uses:



```text

TCP 3389

```



From an authorised test system, TCP reachability can be checked with:



```powershell

Test-NetConnection <SERVER> -Port 3389

```



A successful TCP connection does not mean authentication succeeded.



It only confirms the port was reachable.



\---



\# Check Local Listening Port



On the server:



```powershell

Get-NetTCPConnection -State Listen |

Where-Object LocalPort -eq 3389

```



\---



\# Firewall Rule Review



```powershell

Get-NetFirewallRule |

Where-Object DisplayName -like "\*Remote Desktop\*"

```



This can help determine whether local Windows Firewall permits RDP.



\---



\# 13. Check What Happened After Successful Access



If suspicious authentication succeeded, immediately investigate activity after the successful login.



Look for:



```text

PowerShell

cmd.exe

Account discovery

Network discovery

File creation

Downloads

Scheduled tasks

Registry changes

External connections

New accounts

Privilege changes

```



\---



\# Process Activity After Login



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

&#x20;   Timestamp,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName

| order by Timestamp asc

```



Focus on activity immediately following the suspicious authentication.



\---



\# Network Activity After Login



```kusto

DeviceNetworkEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

&#x20;   Timestamp,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   RemoteUrl,

&#x20;   ActionType

| order by Timestamp asc

```



\---



\# File Activity After Login



```kusto

DeviceFileEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

&#x20;   Timestamp,

&#x20;   ActionType,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   SHA256,

&#x20;   InitiatingProcessFileName

| order by Timestamp asc

```



\---



\# Registry Activity After Login



```kusto

DeviceRegistryEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

&#x20;   Timestamp,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName

| order by Timestamp asc

```



\---



\# 14. Look for Reconnaissance



After gaining access, an attacker may perform discovery.



Examples include:



```text

whoami

hostname

ipconfig

arp -a

net user

net localgroup

systeminfo

route print

```



These commands also have legitimate administrative uses.



Context matters.



\---



\# Hunt for Reconnaissance Commands



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where ProcessCommandLine has\_any (

&#x20;   "whoami",

&#x20;   "hostname",

&#x20;   "ipconfig",

&#x20;   "arp -a",

&#x20;   "net user",

&#x20;   "net localgroup",

&#x20;   "systeminfo",

&#x20;   "route print"

)

| project

&#x20;   Timestamp,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName

| order by Timestamp asc

```



\---



\# 15. Check for Account Manipulation



If an attacker gains access, they may attempt to create or modify accounts.



Useful Windows Event IDs include:



```text

4720 – User account created

4722 – User account enabled

4725 – User account disabled

4726 – User account deleted

4732 – Member added to local group

4733 – Member removed from local group

```



\---



\# Local Account Review



```powershell

Get-LocalUser

```



Administrators:



```powershell

Get-LocalGroupMember -Group "Administrators"

```



Unexpected accounts or administrator membership should be investigated.



\---



\# 16. Check for Persistence



Review:



```text

Scheduled tasks

Services

Registry Run keys

Startup locations

New accounts

Remote-access software

```



Scheduled tasks:



```powershell

Get-ScheduledTask

```



Services:



```powershell

Get-CimInstance Win32\_Service |

Select-Object Name,

&#x20;             State,

&#x20;             StartMode,

&#x20;             PathName

```



Registry:



```powershell

Get-ItemProperty `

"HKLM:\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"

```



\---



\# 17. Scope the Source IP



Determine whether the source IP targeted other accounts.



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where RemoteIP == "<SOURCE-IP>"

| summarize

&#x20;   Attempts = count(),

&#x20;   Accounts = dcount(AccountName),

&#x20;   Devices = dcount(DeviceName),

&#x20;   FirstSeen = min(Timestamp),

&#x20;   LastSeen = max(Timestamp)

```



\---



\# Accounts Targeted by Source



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where RemoteIP == "<SOURCE-IP>"

| summarize

&#x20;   Attempts = count()

&#x20;   by AccountName

| order by Attempts desc

```



\---



\# Devices Targeted by Source



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where RemoteIP == "<SOURCE-IP>"

| summarize

&#x20;   Attempts = count()

&#x20;   by DeviceName

| order by Attempts desc

```



\---



\# 18. Scope the Account



Determine whether the same account experienced authentication attempts from other sources.



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where AccountName =\~ "<USER>"

| summarize

&#x20;   Attempts = count()

&#x20;   by RemoteIP,

&#x20;      DeviceName,

&#x20;      ActionType

| order by Attempts desc

```



\---



\# 19. Check Network Activity from the Source IP



Where endpoint network telemetry contains the relevant source/destination relationship:



```kusto

DeviceNetworkEvents

| where Timestamp > ago(7d)

| where RemoteIP == "<SOURCE-IP>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessFileName,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   Protocol,

&#x20;   ActionType

| order by Timestamp asc

```



\---



\# 20. Firewall Correlation



Firewall logs may provide independent evidence.



Look for:



```text

Source IP

Destination IP

Destination Port

Protocol

Action

Timestamp

```



Conceptually:



```text

Authentication Failure

&#x20;       ↓

Source IP

&#x20;       ↓

Firewall Logs

&#x20;       ↓

Was connection allowed?

&#x20;       ↓

Which destination?

```



\---



\# NAT Considerations



Be careful when interpreting IP addresses.



Depending on the environment, telemetry may show:



```text

Public IP

Private IP

NAT address

Firewall address

VPN address

Proxy address

```



An IP address should therefore be interpreted within the network architecture.



\---



\# 21. Determine Whether the Source Is Legitimate



Before blocking an IP, determine whether it belongs to:



```text

Corporate network

VPN

Firewall

Domain Controller

Management server

Monitoring system

Security scanner

Cloud service

Known administrator

```



Blocking trusted infrastructure could create an outage.



\---



\# 22. Classification



After investigation, classify the activity.



Possible outcomes:



```text

True Positive – Brute Force

True Positive – Password Spray

True Positive – Compromised Account

Benign Positive

False Positive

Misconfiguration

Inconclusive

```



\---



\# Example – Brute Force



Evidence:



```text

Single account

&#x20;     ↓

Hundreds of failures

&#x20;     ↓

Single external IP

&#x20;     ↓

Short time period

&#x20;     ↓

No legitimate explanation

```



Possible classification:



```text

True Positive – Brute Force Attempt

```



\---



\# Example – Password Spray



Evidence:



```text

Single source IP

&#x20;     ↓

Many different accounts

&#x20;     ↓

Small number of attempts per account

&#x20;     ↓

Common password pattern

```



Possible classification:



```text

True Positive – Password Spraying

```



\---



\# Example – Stale Service Credential



Evidence:



```text

Repeated failures

&#x20;     ↓

Internal server

&#x20;     ↓

Service Logon

&#x20;     ↓

Known service account

&#x20;     ↓

Password recently changed

```



Possible classification:



```text

Benign / Misconfiguration

```



The underlying configuration should still be corrected.



\---



\# Example – User Password Mistake



Evidence:



```text

5 failed attempts

&#x20;     ↓

Known workstation

&#x20;     ↓

Normal user

&#x20;     ↓

Successful login shortly afterwards

&#x20;     ↓

No suspicious post-login activity

```



Possible classification:



```text

Benign Positive

```



\---



\# Example – Successful Compromise



Evidence:



```text

External source

&#x20;     ↓

Repeated failures

&#x20;     ↓

Successful RemoteInteractive logon

&#x20;     ↓

PowerShell execution

&#x20;     ↓

External network connection

&#x20;     ↓

Persistence created

```



Possible classification:



```text

Confirmed Compromise

```



Immediate response may be required.



\---



\# 23. Containment



If compromise is confirmed or strongly suspected, containment may include:



```text

Isolate endpoint

Disable account

Reset password

Revoke sessions

Block malicious IP

Restrict RDP

Review MFA

Remove persistence

```



Actions should follow organisational incident-response procedures.



\---



\# Account Containment



Potential actions:



```text

Disable account

Reset password

Revoke active sessions

Review MFA methods

Review privilege membership

Review sign-in history

```



For privileged accounts, escalation should normally occur quickly.



\---



\# Device Containment



Microsoft Defender for Endpoint can provide device isolation capabilities for supported endpoints.



Isolation can limit further:



```text

Command and control

Lateral movement

Data transfer

Remote access

```



Consider operational impact before isolating critical systems.



\---



\# Network Containment



Possible controls include:



```text

Firewall block

RDP restriction

VPN restriction

Network segmentation

Source IP blocking

```



Avoid relying solely on IP blocking because attacker infrastructure can change.



\---



\# 24. Remediation



After containment:



```text

Reset compromised credentials

Remove persistence

Remove unauthorised accounts

Patch exposed systems

Review firewall configuration

Restrict remote access

Apply MFA

Review account privileges

Validate Defender health

```



\---



\# RDP Security Improvements



Where RDP is required:



```text

Restrict source networks

Require VPN where appropriate

Use MFA where supported

Use Network Level Authentication

Apply strong account policies

Limit administrative access

Monitor failed logons

Avoid unnecessary Internet exposure

```



\---



\# 25. Detection Tuning



A failed-logon detection may generate noise from legitimate systems.



Do not immediately exclude the entire source.



First determine:



```text

Why are failures occurring?

Which account?

Which logon type?

Which source?

Which destination?

How frequently?

```



Then fix the underlying problem where possible.



\---



\# Poor Tuning Example



Broadly excluding an internal IP:



```kusto

| where RemoteIP != "<INTERNAL-IP>"

```



may hide legitimate attacks originating from that system.



\---



\# Better Approach



If an exclusion is genuinely required, make it as specific as practical.



Consider:



```text

Source IP

Account

Device

Logon Type

Expected process

Expected service

```



The exact implementation depends on the telemetry available.



\---



\# Detection Thresholds



Thresholds should reflect normal activity.



For example:



```text

> 5 failures in 1 hour

```



may be useful in a small environment but noisy in a large enterprise.



Detection engineering requires:



```text

Baseline

Threshold

Testing

Tuning

Monitoring

```



\---



\# 26. Incident Timeline



Example:



```text

18:02  Failed RDP login

18:02  Failed RDP login

18:03  Failed RDP login

18:03  Failed RDP login

18:04  Failed RDP login

18:05  Successful RDP login

18:07  whoami executed

18:08  ipconfig executed

18:10  PowerShell started

18:12  External connection

18:15  Scheduled task created

```



This tells a much stronger story than:



```text

6 failed logons detected

```



\---



\# 27. Investigation Summary Template



```text

Incident:

Repeated Failed Authentication



Detection Time:

<TIMESTAMP>



Target Device:

<DEVICE>



Target Account:

<USER>



Source IP:

<SOURCE-IP>



Logon Type:

<LOGON-TYPE>



Failed Attempts:

<COUNT>



Successful Authentication:

<YES / NO>



Post-Login Activity:

<DETAILS>



Scope:

<DEVICES / ACCOUNTS>



Classification:

<CLASSIFICATION>



Containment:

<ACTIONS>



Root Cause:

<ROOT CAUSE>



Recommendations:

<RECOMMENDATIONS>

```



\---



\# Example Analyst Conclusion



```text

Multiple failed authentication attempts were identified against

the target account within a short period.



The attempts originated from a single source IP and used a

RemoteInteractive logon type.



Authentication telemetry was reviewed to determine whether the

failed attempts were followed by successful access.



Process, network, file, and persistence telemetry were then

reviewed for activity occurring after the authentication events.



The source IP and account were scoped across the environment to

identify additional affected devices.



The final classification was based on the authentication pattern,

source context, successful-logon evidence, and post-authentication

activity rather than the failed-login count alone.

```



\---



\# Investigation Checklist



```text

\[ ] Alert reviewed

\[ ] Detection rule reviewed

\[ ] Time window established

\[ ] Account identified

\[ ] Device identified

\[ ] Source IP identified

\[ ] Source classified as internal/external

\[ ] Logon type identified

\[ ] Failure count established

\[ ] Failure frequency established

\[ ] Successful logons checked

\[ ] Windows 4625 events reviewed

\[ ] Windows 4624 events reviewed

\[ ] RDP investigated if relevant

\[ ] Post-login processes reviewed

\[ ] Network activity reviewed

\[ ] File activity reviewed

\[ ] Registry activity reviewed

\[ ] Account changes reviewed

\[ ] Persistence reviewed

\[ ] Source IP scoped

\[ ] Account scoped

\[ ] Other devices scoped

\[ ] Firewall evidence reviewed where available

\[ ] Legitimate causes considered

\[ ] Incident classified

\[ ] Containment considered

\[ ] Detection tuning considered

\[ ] Investigation documented

```



\---



\# Key Investigation Questions



```text

How many failures occurred?

Over what period?

Which account was targeted?

Which device was targeted?

Where did the attempts originate?

What logon type was used?

Were multiple accounts targeted?

Were multiple devices targeted?

Did authentication eventually succeed?

What happened after successful authentication?

Was PowerShell executed?

Were files created?

Was persistence established?

Was there external communication?

Is the source legitimate infrastructure?

Does this represent an attack or a configuration problem?

```



\---



\# Lessons Learned



\- Failed logons should be investigated in context rather than treated as automatic evidence of an attack.

\- Failure frequency is often as important as the total number of failures.

\- Brute-force attacks and password spraying produce different authentication patterns.

\- Logon Type provides valuable context about how authentication was attempted.

\- RemoteInteractive activity commonly warrants RDP investigation.

\- The most important question after repeated failures is often whether authentication eventually succeeded.

\- A successful login after repeated failures should be correlated with process, network, file, and persistence activity.

\- Windows Event IDs 4625 and 4624 provide valuable local authentication evidence.

\- Defender XDR `DeviceLogonEvents` enables authentication investigation and environment-wide scoping.

\- Sentinel `SecurityEvent` can provide additional Windows authentication visibility where the relevant logs are ingested.

\- Source IP addresses should be interpreted within the network architecture because NAT, VPNs, firewalls, and proxies can affect what is recorded.

\- Legitimate services and scheduled tasks can generate repeated failures when stored credentials become stale.

\- Detection exclusions should be narrow and evidence-based.

\- A complete authentication investigation should move from detection to successful-login validation, post-login activity, scoping, and final classification.

