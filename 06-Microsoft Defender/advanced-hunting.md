\# Microsoft Defender XDR Advanced Hunting



\## Overview



Advanced Hunting in Microsoft Defender XDR provides KQL-based access to security telemetry across endpoints and other supported Microsoft security services.



I use Advanced Hunting to investigate suspicious activity, validate alerts, develop detection logic, correlate endpoint events, and identify activity that may not have generated an alert.



The basic investigation approach is:



```text

Security Question

&#x20;     ↓

Identify Data Source

&#x20;     ↓

Select Table

&#x20;     ↓

Start Broad

&#x20;     ↓

Filter

&#x20;     ↓

Build Timeline

&#x20;     ↓

Correlate Events

&#x20;     ↓

Validate Findings

```



\---



\# Core Endpoint Tables



Some of the most useful Defender for Endpoint tables are:



| Table | Purpose |

|---|---|

| `DeviceProcessEvents` | Process execution |

| `DeviceNetworkEvents` | Network activity |

| `DeviceLogonEvents` | Authentication |

| `DeviceFileEvents` | File activity |

| `DeviceRegistryEvents` | Registry activity |

| `DeviceEvents` | Miscellaneous device/security events |

| `DeviceInfo` | Device information |



A single investigation will often use several tables.



\---



\# Start Broad



When troubleshooting or beginning an investigation, avoid adding too many filters immediately.



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| take 50

```



Then progressively narrow the query.



```text

Broad Query

&#x20;   ↓

Confirm Data

&#x20;   ↓

Filter Device

&#x20;   ↓

Filter Activity

&#x20;   ↓

Investigate Context

```



\---



\# Check Reporting Devices



```kusto

DeviceInfo

| where Timestamp > ago(1d)

| summarize LastSeen=max(Timestamp) by DeviceName

| order by LastSeen desc

```



This is useful before investigating a device that may have stopped reporting.



\---



\# Process Hunting



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



Process telemetry helps answer:



```text

What executed?

Who executed it?

Where did it execute?

What command line was used?

What launched it?

```



\---



\# Hunt a Specific Device



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

| project

&#x20;   Timestamp,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



\---



\# Process Tree Thinking



Do not investigate only the suspicious process.



Consider:



```text

Parent Process

&#x20;     ↓

Suspicious Process

&#x20;     ↓

Child Process

&#x20;     ↓

Network / File / Registry Activity

```



The initiating process can completely change the interpretation of an event.



\---



\# Suspicious PowerShell



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



PowerShell itself is not malicious.



The objective is to identify suspicious behaviour associated with PowerShell.



\---



\# PowerShell Indicators



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| where ProcessCommandLine has\_any (

&#x20;   "-EncodedCommand",

&#x20;   "-ExecutionPolicy Bypass",

&#x20;   "-WindowStyle Hidden",

&#x20;   "DownloadString",

&#x20;   "Invoke-WebRequest",

&#x20;   "IEX",

&#x20;   "FromBase64String"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessAccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



These indicators can also occur during legitimate administration, deployment, or management activity.



\---



\# PowerShell False-Positive Investigation



If suspicious PowerShell is detected, review:



```text

Device

User

Initiating process

Initiating process path

Command line

Script

Network connections

Files created

Digital signature

Expected management software

```



A known legitimate management process should only be excluded after validation.



\---



\# Example Narrow Tuning



After validating expected activity:



```kusto

| where InitiatingProcessFileName !\~ "gc\_worker.exe"

```



Avoid excluding all PowerShell from a particular server simply because one legitimate process triggered the query.



\---



\# Authentication Hunting



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   RemoteIP,

&#x20;   LogonType,

&#x20;   ActionType

| order by Timestamp desc

```



\---



\# Failed Logons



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



\---



\# Failed Logon Count



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonFailed"

| summarize FailedAttempts=count()

&#x20;   by DeviceName, AccountName, RemoteIP

| order by FailedAttempts desc

```



This can help identify:



```text

Repeated authentication failures

Password spraying

Brute-force activity

Misconfigured services

Stale credentials

User error

```



Further investigation is required to distinguish between them.



\---



\# Remote Logons



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where LogonType contains "Remote"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   RemoteIP,

&#x20;   LogonType,

&#x20;   ActionType

| order by Timestamp desc

```



Always verify the actual values present in `LogonType` in your environment before relying on a specific filter.



\---



\# Network Hunting



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1d)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   RemoteUrl,

&#x20;   Protocol,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



Network telemetry helps answer:



```text

Which device connected?

Where did it connect?

Which port?

Which process initiated it?

Was the connection expected?

```



\---



\# Hunt a Specific IP



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1d)

| where RemoteIP == "<IP-ADDRESS>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



\---



\# Hunt by Process



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName =\~ "powershell.exe"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   RemoteUrl,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



This can help correlate suspicious PowerShell with outbound communication.



\---



\# File Hunting



```kusto

DeviceFileEvents

| where Timestamp > ago(1d)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   SHA1,

&#x20;   SHA256,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



\---



\# Search for a File



```kusto

DeviceFileEvents

| where Timestamp > ago(7d)

| where FileName =\~ "<FILE-NAME>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   SHA256,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



\---



\# Search by Hash



```kusto

DeviceFileEvents

| where Timestamp > ago(30d)

| where SHA256 == "<SHA256>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   ActionType

| order by Timestamp desc

```



Hash hunting can help determine whether the same artefact exists across multiple devices.



\---



\# Registry Hunting



```kusto

DeviceRegistryEvents

| where Timestamp > ago(1d)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



Registry activity can help identify:



```text

Persistence

Configuration changes

Security-control changes

Startup modifications

Defender exclusions

```



\---



\# Run-Key Persistence



```kusto

DeviceRegistryEvents

| where Timestamp > ago(7d)

| where RegistryKey has\_any (

&#x20;   @"\\Software\\Microsoft\\Windows\\CurrentVersion\\Run",

&#x20;   @"\\Software\\Microsoft\\Windows\\CurrentVersion\\RunOnce"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



Not every Run-key modification is malicious.



\---



\# Defender Exclusion Hunting



```kusto

DeviceRegistryEvents

| where Timestamp > ago(7d)

| where RegistryKey contains "Windows Defender"

| where RegistryKey contains "Exclusions"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



Unexpected Defender exclusions deserve investigation because they can reduce endpoint protection.



\---



\# DeviceEvents



`DeviceEvents` contains several categories of endpoint activity not represented by the more specialised tables.



Start by exploring:



```kusto

DeviceEvents

| where Timestamp > ago(1d)

| summarize Events=count() by ActionType

| order by Events desc

```



Then investigate interesting action types.



\---



\# Search Across a Device Timeline



A useful investigation technique is to establish a suspicious timestamp and examine activity around it.



Example:



```text

14:05 Suspicious logon

&#x20;     ↓

14:06 PowerShell execution

&#x20;     ↓

14:07 File creation

&#x20;     ↓

14:08 Registry modification

&#x20;     ↓

14:09 External connection

```



This creates an investigation narrative rather than a collection of isolated events.



\---



\# Time-Bounded Investigation



If suspicious activity occurred around a known time:



```kusto

let StartTime = datetime(2026-01-01 14:00:00);

let EndTime   = datetime(2026-01-01 14:15:00);



DeviceProcessEvents

| where Timestamp between (StartTime .. EndTime)

| where DeviceName =\~ "<DEVICE-NAME>"

| order by Timestamp asc

```



Replace the example date and device with the actual investigation values.



\---



\# Correlating Tables



Advanced Hunting becomes more powerful when evidence from several tables is correlated.



```text

DeviceLogonEvents

&#x20;      ↓

Who logged on?



DeviceProcessEvents

&#x20;      ↓

What executed?



DeviceFileEvents

&#x20;      ↓

What changed on disk?



DeviceRegistryEvents

&#x20;      ↓

Was persistence/configuration modified?



DeviceNetworkEvents

&#x20;      ↓

Where did the device communicate?

```



\---



\# Investigation Pivoting



A common hunting workflow is:



```text

Alert

&#x20;↓

Device

&#x20;↓

User

&#x20;↓

Process

&#x20;↓

Command Line

&#x20;↓

Hash

&#x20;↓

File

&#x20;↓

Remote IP

&#x20;↓

Other Devices

```



Each discovered artefact becomes a pivot for the next query.



\---



\# Search for a User Across Devices



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where AccountName =\~ "<ACCOUNT>"

| summarize

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp),

&#x20;   Events=count()

&#x20;   by DeviceName, RemoteIP, LogonType

| order by LastSeen desc

```



\---



\# Search a Process Across Devices



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where FileName =\~ "<PROCESS-NAME>"

| summarize

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp),

&#x20;   Devices=dcount(DeviceName)

&#x20;   by FileName, SHA1

```



\---



\# Search Command-Line Keywords



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where ProcessCommandLine has\_any (

&#x20;   "certutil",

&#x20;   "bitsadmin",

&#x20;   "DownloadString",

&#x20;   "Invoke-WebRequest"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



These utilities and strings can have legitimate uses, so context is essential.



\---



\# Base64 / Encoded Activity



PowerShell encoded commands deserve additional inspection.



Example hunting:



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| where ProcessCommandLine has\_any (

&#x20;   "-EncodedCommand",

&#x20;   "-enc"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



Encoded content is not automatically malicious, but it can be used for obfuscation.



\---



\# Hunt Before Detect



A useful detection-engineering principle is:



```text

HUNT

&#x20;↓

Understand Behaviour

&#x20;↓

Validate Telemetry

&#x20;↓

Identify False Positives

&#x20;↓

Tune Query

&#x20;↓

CREATE DETECTION

```



Do not turn every interesting hunting query immediately into an alert.



\---



\# Hunting vs Detection



```text

Advanced Hunting

&#x20;     =

Analyst-driven investigation



Custom Detection

&#x20;     =

Automatically executes detection logic

```



Hunting is exploratory.



Detection is operational.



\---



\# No Results



If a hunting query returns no results:



```text

1\. Increase time range

2\. Remove filters

3\. Confirm table contains data

4\. Check device name

5\. Check field values

6\. Confirm endpoint is reporting

7\. Confirm activity actually occurred

```



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| take 20

```



If that works, add filters one at a time.



\---



\# Useful Operators



Common KQL operators include:



```text

where

project

summarize

count

distinct

sort / order

top

extend

join

union

let

has

contains

in

in\~

=\~

```



\---



\# Case-Insensitive Matching



Example:



```kusto

| where FileName =\~ "powershell.exe"

```



For multiple values:



```kusto

| where FileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

```



\---



\# `has` vs `contains`



Example:



```kusto

ProcessCommandLine has "powershell"

```



and:



```kusto

ProcessCommandLine contains "powershell"

```



can behave differently.



Choose operators based on the data structure and intended match rather than using them interchangeably without testing.



\---



\# Project Only Useful Columns



Instead of returning every field:



```kusto

DeviceProcessEvents

```



use:



```kusto

DeviceProcessEvents

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   FileName,

&#x20;   ProcessCommandLine

```



This makes investigation output easier to read.



\---



\# Summarise Activity



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| summarize Count=count() by FileName

| order by Count desc

```



This can help establish normal activity and identify unusual processes.



\---



\# Security Considerations



\- Hunting results require context.

\- Do not classify activity as malicious based on one field.

\- Validate exclusions before implementing them.

\- Treat hashes and IP reputation as supporting evidence rather than absolute proof.

\- Preserve important timestamps and evidence.

\- Avoid exposing sensitive investigation data in public repositories.

\- Never place credentials, tokens, internal secrets, or sensitive personal information in GitHub.



\---



\# Hunting Checklist



```text

\[ ] Identify investigation question

\[ ] Identify appropriate table

\[ ] Start with a broad time range

\[ ] Confirm telemetry exists

\[ ] Filter by device/user

\[ ] Review initiating process

\[ ] Review command line

\[ ] Review network activity

\[ ] Review file activity

\[ ] Review registry activity

\[ ] Review authentication

\[ ] Establish timeline

\[ ] Pivot on discovered indicators

\[ ] Check other affected devices

\[ ] Document findings

\[ ] Decide whether detection logic is justified

```



\---



\# Lessons Learned



\- Start broad and progressively narrow hunting queries.

\- A process name alone rarely provides enough context to determine intent.

\- Parent and initiating processes are important investigation fields.

\- Authentication, process, network, file, and registry events should be correlated.

\- Timelines can expose attack sequences that individual events do not reveal.

\- PowerShell is both a legitimate administrative tool and a common attack mechanism.

\- Encoded commands require investigation but are not automatically malicious.

\- Known management agents can generate activity that resembles attacker behaviour.

\- Hunting should normally precede custom detection development.

\- Detection logic should be tested against real environmental telemetry before being automated.

