\# Security Investigation Playbook



\## Overview



This playbook provides a repeatable workflow for investigating security alerts using Microsoft Defender XDR, Microsoft Sentinel, KQL, Windows Event Logs, PowerShell, and network telemetry.



The objective is to answer:



```text

What happened?

Who was involved?

Which device was affected?

When did it happen?

How did the activity start?

What happened before and after?

Is the activity malicious?

How widespread is it?

Does containment need to occur?

```



The investigation workflow is:



```text

Alert

&#x20; ↓

Initial Triage

&#x20; ↓

Identify Entities

&#x20; ↓

Validate Detection

&#x20; ↓

Build Timeline

&#x20; ↓

Investigate Process

&#x20; ↓

Investigate User

&#x20; ↓

Investigate Network

&#x20; ↓

Investigate Files

&#x20; ↓

Investigate Persistence

&#x20; ↓

Determine Scope

&#x20; ↓

Classify

&#x20; ↓

Contain / Close / Escalate

```



\---



\# 1. Start with the Alert



Begin with the original security alert.



Possible sources include:



```text

Microsoft Defender XDR

Microsoft Sentinel

Custom Detection

Analytics Rule

Microsoft Defender Antivirus

Firewall Alert

User Report

```



Record the original alert before beginning deeper analysis.



\---



\# Initial Alert Information



Capture:



```text

Alert Name:

Alert ID:

Incident ID:

Severity:

Detection Source:

Timestamp:

Device:

User:

IP Address:

Process:

File:

Hash:

MITRE Technique:

```



Not every alert will contain all these fields.



\---



\# Example Investigation Notes



```text

Alert:

Suspicious PowerShell Execution



Severity:

Medium



Device:

<DEVICE>



User:

<USER>



Detection Time:

2026-08-10 14:32 UTC



Process:

powershell.exe



Parent Process:

<PROCESS>



Initial Status:

Under Investigation

```



\---



\# 2. Understand Why the Alert Triggered



Before searching through large volumes of telemetry, determine exactly what caused the detection.



For example, a PowerShell detection may trigger because the command contains:



```text

\-EncodedCommand

\-ExecutionPolicy Bypass

\-WindowStyle Hidden

DownloadString

Invoke-WebRequest

IEX

FromBase64String

```



A failed-logon rule may trigger because:



```text

FailedAttempts > 5

```



Understanding the detection logic prevents the investigation from becoming unfocused.



\---



\# Review Detection Logic



If the alert came from a custom detection or Sentinel analytics rule, review its query.



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(15m)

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

```



Ask:



```text

Which condition matched?

Was the rule expected to detect this activity?

Could normal administration trigger it?

Has the rule previously generated noise?

```



\---



\# 3. Identify the Entities



Identify every entity connected to the alert.



Typical entities include:



```text

Device

User

IP Address

Process

File

Hash

Domain

URL

Application

```



Create a working list.



Example:



```text

Device: WS01

User: user01

Process: powershell.exe

Parent: example.exe

Remote IP: <REMOTE-IP>

File: script.ps1

SHA256: <HASH>

```



These become pivots for the investigation.



\---



\# 4. Establish the Time Window



Start with a reasonable period around the alert.



Example:



```text

Alert: 14:32 UTC



Initial investigation:



14:02 UTC ───────── 15:02 UTC

&#x20;          Alert

```



If evidence begins earlier, expand the window.



For example:



```text

1 hour

6 hours

24 hours

7 days

```



Do not restrict the investigation to the exact alert timestamp.



The alert may represent only one stage of a longer sequence.



\---



\# 5. Investigate the Device



In Defender XDR, review the affected device.



Check:



```text

Device status

Operating system

Logged-on users

Risk level

Exposure level

Active alerts

Device timeline

Security recommendations

Recent activity

```



Ask:



```text

Is this a server or workstation?

Is it business critical?

Are there other alerts?

Has similar activity occurred previously?

```



\---



\# Device Timeline



The Defender device timeline can help reconstruct activity around the alert.



Look for:



```text

Logons

Process creation

PowerShell

File creation

Registry modification

Network connections

Scheduled tasks

Defender changes

```



Start around the alert timestamp and move both backwards and forwards.



\---



\# 6. Investigate Process Execution



Process information is often one of the most important pieces of endpoint evidence.



Collect:



```text

Process name

Process ID

Command line

Executable path

User

Parent process

Parent command line

SHA256

Timestamp

```



\---



\# Defender XDR Process Query



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   SHA256,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp asc

```



Using ascending order can make timeline reconstruction easier.



\---



\# Investigate a Specific Process



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where FileName =\~ "powershell.exe"

| project

&#x20;   Timestamp,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine,

&#x20;   SHA256

| order by Timestamp asc

```



\---



\# Questions for Process Analysis



Ask:



```text

Is the executable expected?

Is the path legitimate?

Is it digitally signed?

Who launched it?

What was its parent?

What command was executed?

Did it create another process?

Did it connect to the network?

Did it create files?

```



\---



\# Parent-Child Relationships



The process tree can significantly change the meaning of an event.



Example:



```text

explorer.exe

&#x20;   ↓

powershell.exe

```



may indicate interactive administration.



Another relationship:



```text

document-application.exe

&#x20;         ↓

&#x20;    powershell.exe

&#x20;         ↓

&#x20;    external connection

```



may warrant deeper investigation.



Do not classify activity solely from the parent-child relationship.



\---



\# Local Process Investigation



If local access to the device is appropriate:



```powershell

Get-CimInstance Win32\_Process |

Select-Object Name,

&#x20;             ProcessId,

&#x20;             ParentProcessId,

&#x20;             ExecutablePath,

&#x20;             CommandLine

```



Remember that local PowerShell shows primarily the \*\*current state\*\*.



Defender XDR is generally better for historical process activity.



\---



\# 7. Investigate the User



Determine whether the account activity is expected.



Review:



```text

Account

Device

Logon time

Logon type

Remote IP

Recent authentication

Privilege level

Other devices accessed

```



\---



\# Defender Logon Query



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   ActionType,

&#x20;   LogonType,

&#x20;   RemoteIP

| order by Timestamp asc

```



\---



\# Investigate a Specific Account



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



This can help identify activity across multiple devices.



\---



\# Failed Authentication



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where ActionType == "LogonFailed"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   RemoteIP,

&#x20;   LogonType

| order by Timestamp asc

```



\---



\# Successful Authentication



Depending on the available telemetry:



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where ActionType == "LogonSuccess"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   RemoteIP,

&#x20;   LogonType

| order by Timestamp asc

```



Always confirm available `ActionType` values in the environment when a query returns unexpected results.



\---



\# Windows Authentication Events



Local or Sentinel Windows Security events can provide additional evidence.



Important Event IDs include:



```text

4624 – Successful logon

4625 – Failed logon

4648 – Explicit credentials

4672 – Special privileges

4740 – Account lockout

```



\---



\# Authentication Questions



Ask:



```text

Is the source IP expected?

Is the logon type expected?

Was there a successful login after failures?

Is the account privileged?

Did the account access other systems?

Was the activity outside its normal pattern?

```



\---



\# 8. Investigate Network Activity



If a suspicious process communicated over the network, investigate the destination.



Use:



```kusto

DeviceNetworkEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine,

&#x20;   LocalIP,

&#x20;   LocalPort,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   RemoteUrl,

&#x20;   Protocol,

&#x20;   ActionType

| order by Timestamp asc

```



\---



\# Process-Specific Network Activity



```kusto

DeviceNetworkEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where InitiatingProcessFileName =\~ "powershell.exe"

| project

&#x20;   Timestamp,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   RemoteUrl,

&#x20;   Protocol,

&#x20;   ActionType

| order by Timestamp asc

```



\---



\# Investigate a Specific Remote IP



```kusto

DeviceNetworkEvents

| where Timestamp > ago(7d)

| where RemoteIP == "<REMOTE-IP>"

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



This is an important scoping query.



If several devices contacted the same suspicious destination, the incident may be larger than initially believed.



\---



\# Network Investigation Questions



Ask:



```text

Is the IP internal or external?

Is the destination known?

Which process created the connection?

Was it successful?

Which port was used?

How often did communication occur?

Did other devices contact it?

Do firewall logs contain the same connection?

```



\---



\# Firewall Correlation



Where firewall telemetry is available, compare endpoint evidence with firewall logs.



Conceptually:



```text

DeviceNetworkEvents

&#x20;       ↓

Remote IP / Port

&#x20;       ↓

Firewall Log

&#x20;       ↓

Connection Confirmation

```



This provides independent network evidence.



\---



\# 9. Investigate Files



Use:



```kusto

DeviceFileEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   SHA256,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp asc

```



\---



\# Investigate a Specific File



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

| order by Timestamp asc

```



\---



\# Investigate a Hash



```kusto

DeviceFileEvents

| where Timestamp > ago(30d)

| where SHA256 == "<SHA256>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   SHA256

| order by Timestamp asc

```



This can answer:



```text

Was the same file present on another device?

```



\---



\# Local File Hash



```powershell

Get-FileHash `

&#x20;   "C:\\Path\\File.exe" `

&#x20;   -Algorithm SHA256

```



\---



\# File Investigation Questions



Ask:



```text

Where did the file come from?

Which process created it?

Was it executed?

Is it signed?

What is its hash?

Was it seen on other devices?

Was it deleted?

Did it create additional files?

```



\---



\# 10. Investigate Registry Activity



Use:



```kusto

DeviceRegistryEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp asc

```



\---



\# Persistence Locations



Pay particular attention to relevant changes involving locations such as:



```text

Run

RunOnce

Services

```



Do not assume every modification is malicious.



\---



\# Search for Run-Key Activity



```kusto

DeviceRegistryEvents

| where Timestamp > ago(7d)

| where RegistryKey has\_any (

&#x20;   @"\\CurrentVersion\\Run",

&#x20;   @"\\CurrentVersion\\RunOnce"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName

| order by Timestamp asc

```



\---



\# 11. Investigate Scheduled Tasks



Scheduled tasks can provide persistence or automated execution.



Locally:



```powershell

Get-ScheduledTask |

Select-Object TaskName,

&#x20;             TaskPath,

&#x20;             State

```



Inspect actions:



```powershell

Get-ScheduledTask |

ForEach-Object {



&#x20;   \[PSCustomObject]@{

&#x20;       TaskName  = $\_.TaskName

&#x20;       TaskPath  = $\_.TaskPath

&#x20;       Executable = ($\_.Actions.Execute -join ", ")

&#x20;       Arguments  = ($\_.Actions.Arguments -join ", ")

&#x20;   }

}

```



Investigate unexpected tasks rather than automatically removing them.



\---



\# Scheduled Task Questions



Ask:



```text

When was it created?

Which account created it?

What does it execute?

When does it run?

Is the executable expected?

Does the task exist on other systems?

```



\---



\# 12. Investigate Services



Locally:



```powershell

Get-CimInstance Win32\_Service |

Select-Object Name,

&#x20;             DisplayName,

&#x20;             State,

&#x20;             StartMode,

&#x20;             StartName,

&#x20;             PathName

```



Look for:



```text

Unexpected executable paths

Recently introduced services

Unknown service accounts

Executables in user-writable directories

```



\---



\# 13. Review Security Controls



Attackers may attempt to weaken endpoint protection.



Check Defender:



```powershell

Get-MpComputerStatus

```



Review exclusions:



```powershell

Get-MpPreference |

Select-Object ExclusionPath,

&#x20;             ExclusionProcess,

&#x20;             ExclusionExtension

```



Ask:



```text

Was real-time protection affected?

Were exclusions introduced?

Were firewall rules modified?

Was logging changed?

Was Tamper Protection active?

```



\---



\# 14. Build the Timeline



At this stage, combine findings into chronological order.



Example:



```text

14:21 Failed remote login

14:22 Failed remote login

14:24 Successful remote login

14:27 PowerShell started

14:28 File created

14:29 External connection

14:31 Registry Run key modified

14:32 Defender alert

```



The timeline should separate:



```text

Observed fact

```



from:



```text

Analyst interpretation

```



\---



\# Example Evidence Table



| Time | Source | Activity | Entity | Assessment |

|---|---|---|---|---|

| 14:21 | Authentication | Failed login | user01 | Suspicious |

| 14:24 | Authentication | Successful login | user01 | Investigate |

| 14:27 | Defender | PowerShell execution | WS01 | Suspicious |

| 14:29 | Network | External connection | Remote IP | Suspicious |

| 14:31 | Registry | Run key modified | WS01 | Possible persistence |



Avoid stating that something is malicious unless the evidence supports that conclusion.



\---



\# 15. Determine Scope



Once suspicious activity is identified, determine whether it exists elsewhere.



Pivot on:



```text

User

IP

Hash

File

Process

Command line

Domain

URL

Registry path

```



\---



\# Scope by User



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where AccountName =\~ "<USER>"

| summarize

&#x20;   FirstSeen = min(Timestamp),

&#x20;   LastSeen = max(Timestamp),

&#x20;   Devices = dcount(DeviceName)

&#x20;   by DeviceName

```



\---



\# Scope by Remote IP



```kusto

DeviceNetworkEvents

| where Timestamp > ago(7d)

| where RemoteIP == "<REMOTE-IP>"

| summarize

&#x20;   FirstSeen = min(Timestamp),

&#x20;   LastSeen = max(Timestamp),

&#x20;   Connections = count()

&#x20;   by DeviceName

```



\---



\# Scope by Hash



```kusto

DeviceFileEvents

| where Timestamp > ago(30d)

| where SHA256 == "<SHA256>"

| summarize

&#x20;   FirstSeen = min(Timestamp),

&#x20;   LastSeen = max(Timestamp)

&#x20;   by DeviceName, FileName

```



\---



\# Scope by Process Command



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where ProcessCommandLine has "<SEARCH-TERM>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine

| order by Timestamp asc

```



\---



\# 16. Validate Legitimate Activity



Before containment, determine whether the activity could have a legitimate explanation.



Possible legitimate sources include:



```text

Administrator

Software deployment

Azure management agent

Endpoint-management platform

Monitoring agent

Backup software

Security scanner

Scheduled maintenance

Approved script

```



\---



\# Validate the Parent Process



A management agent launching PowerShell may explain why a detection occurred.



Validate:



```text

Executable path

Digital signature

Publisher

Command line

Expected function

Affected devices

Frequency

Change record

```



Do not whitelist a process solely because its name looks familiar.



\---



\# 17. Classify the Alert



At the end of the investigation, assign an outcome.



Possible classifications include:



```text

True Positive – Malicious

Benign Positive

False Positive

Inconclusive

```



\---



\# True Positive – Malicious



Evidence confirms malicious or unauthorised activity.



Example:



```text

Unauthorised remote login

&#x20;     ↓

Suspicious PowerShell

&#x20;     ↓

External connection

&#x20;     ↓

Persistence

```



Containment and remediation are required.



\---



\# Benign Positive



The rule correctly detected the targeted behaviour, but the activity was authorised.



Example:



```text

Approved management software

&#x20;       ↓

Launches PowerShell

&#x20;       ↓

Command contains monitored parameter

&#x20;       ↓

Detection correctly fires

&#x20;       ↓

Activity validated as legitimate

```



This may require detection tuning if it repeatedly creates unnecessary analyst workload.



\---



\# False Positive



The detection incorrectly interpreted activity as matching the intended threat condition.



Review the detection logic and determine whether tuning is appropriate.



\---



\# Inconclusive



Evidence is insufficient to confidently determine whether the activity was malicious.



Document:



```text

What was checked

What evidence was unavailable

What additional information is required

```



Do not force a verdict when evidence does not support one.



\---



\# 18. Decide the Response



Based on classification and scope:



```text

Confirmed Malicious

&#x20;      ↓

Contain

&#x20;      ↓

Eradicate

&#x20;      ↓

Recover

```



or:



```text

Legitimate Activity

&#x20;      ↓

Document

&#x20;      ↓

Consider Detection Tuning

&#x20;      ↓

Close

```



\---



\# Containment Options



Depending on severity and authorisation:



```text

Isolate device

Disable account

Revoke sessions

Block IP/domain

Block indicator

Stop malicious process

Remove network access

```



Do not take disruptive containment action without considering business impact and incident-response procedures.



\---



\# 19. Document the Investigation



A strong investigation record should contain:



```text

Alert

Date/Time

Analyst

Affected Device

Affected User

Detection Source

Severity

Initial Evidence

Queries Used

Timeline

Scope

Findings

Classification

Containment

Remediation

Recommendations

```



\---



\# Investigation Summary Template



```text

Incident:

<INCIDENT NAME>



Detection:

<ALERT / RULE>



Affected Device:

<DEVICE>



Affected User:

<USER>



Investigation Window:

<START> – <END>



Summary:

<WHAT HAPPENED>



Evidence:

<KEY EVIDENCE>



Scope:

<AFFECTED DEVICES / USERS>



Classification:

<TRUE POSITIVE / BENIGN POSITIVE / FALSE POSITIVE / INCONCLUSIVE>



Actions:

<ACTIONS TAKEN>



Recommendations:

<FOLLOW-UP ACTIONS>

```



\---



\# Example Analyst Conclusion



```text

The alert was generated after PowerShell executed with a

command-line parameter monitored by the custom detection.



Process-tree analysis identified the parent process as an

authorised management component.



The executable path and surrounding activity were consistent

with expected administrative behaviour.



No suspicious file creation, persistence, authentication

activity, or external network communication was identified

within the investigation window.



Classification: Benign Positive



Recommendation:

Consider narrowly tuning the detection for the validated

management activity while preserving detection coverage for

other PowerShell execution.

```



The conclusion should explain \*\*why\*\* the classification was reached.



\---



\# 20. Detection Tuning



Tuning should happen only after legitimate activity has been validated.



A poor exclusion might be:



```kusto

| where InitiatingProcessFileName != "example.exe"

```



because an attacker could potentially execute a process with the same filename.



A stronger tuning decision should consider additional context such as:



```text

Executable path

Signer

Command line

Device role

Expected behaviour

Frequency

```



\---



\# Tuning Principle



```text

Detection Noise

&#x20;     ↓

Investigate

&#x20;     ↓

Validate Legitimate Activity

&#x20;     ↓

Identify Reliable Characteristics

&#x20;     ↓

Create Narrow Exclusion

&#x20;     ↓

Test Detection

&#x20;     ↓

Monitor

```



Avoid broad exclusions that unnecessarily reduce visibility.



\---



\# Investigation Escalation



Escalate when:



```text

Multiple devices affected

Privileged account compromised

Lateral movement suspected

Credential theft suspected

Persistence identified

Security controls disabled

Sensitive data involved

Data exfiltration suspected

Active attacker present

Scope cannot be determined

```



\---



\# Investigation Checklist



```text

\[ ] Alert reviewed

\[ ] Detection logic understood

\[ ] Timestamp recorded

\[ ] Investigation window established

\[ ] Device identified

\[ ] User identified

\[ ] Process identified

\[ ] Parent process identified

\[ ] Command line reviewed

\[ ] Process path reviewed

\[ ] Hash collected where applicable

\[ ] Authentication reviewed

\[ ] Network activity reviewed

\[ ] File activity reviewed

\[ ] Registry activity reviewed

\[ ] Scheduled tasks reviewed where relevant

\[ ] Services reviewed where relevant

\[ ] Defender configuration reviewed

\[ ] Timeline created

\[ ] Scope determined

\[ ] Legitimate activity considered

\[ ] Alert classified

\[ ] Response decision documented

\[ ] Detection tuning considered

\[ ] Investigation documented

```



\---



\# Investigation Mindset



Do not begin with:



```text

"This is malicious."

```



Begin with:



```text

"What does the evidence show?"

```



Then move through:



```text

Observation

&#x20;   ↓

Validation

&#x20;   ↓

Correlation

&#x20;   ↓

Scope

&#x20;   ↓

Assessment

&#x20;   ↓

Action

```



\---



\# Key Lessons



\- Understand why a detection triggered before beginning broad investigation.

\- Start with the alert entities and use them as pivots.

\- Always establish an investigation time window.

\- Process names alone are insufficient; investigate command lines, paths, parents, users, and hashes.

\- Parent-child relationships provide valuable execution context.

\- Authentication activity can reveal how an attacker reached the device.

\- Network telemetry can connect endpoint execution with external infrastructure.

\- File hashes provide a useful pivot for determining whether the same file exists elsewhere.

\- Registry, scheduled-task, and service activity should be reviewed when persistence is suspected.

\- Defender configuration changes may indicate attempts to weaken security controls.

\- Build a timeline before reaching a final conclusion.

\- Scope the activity across other users and devices.

\- Legitimate administrative activity can generate genuine security detections.

\- Detection tuning should be narrow and evidence-based.

\- A good investigation conclusion explains the evidence behind the classification.

\- Incident response should be driven by evidence rather than assumptions.

