\# Evidence Collection and Incident Timeline



\## Overview



Security investigations depend on accurate evidence.



An analyst must be able to collect information from multiple sources, preserve important artefacts, correlate timestamps, and reconstruct events in chronological order.



Common evidence sources include:



```text

Microsoft Defender XDR

Microsoft Sentinel

Windows Event Logs

PowerShell Logs

Firewall Logs

Endpoint Files

Registry Activity

Authentication Logs

Network Telemetry

Process Telemetry

Screenshots

KQL Query Results

```



The objective is to transform individual security events into a clear investigation timeline.



```text

Alert

&#x20; ↓

Collect Evidence

&#x20; ↓

Validate Evidence

&#x20; ↓

Normalise Time

&#x20; ↓

Correlate Events

&#x20; ↓

Build Timeline

&#x20; ↓

Determine Scope

&#x20; ↓

Document Findings

```



\---



\# 1. Evidence Sources



Evidence can originate from many locations.



\## Endpoint Evidence



Examples include:



```text

Processes

Command lines

Files

File hashes

Registry changes

Services

Scheduled tasks

Logged-on users

Network connections

Defender alerts

```



\---



\## Authentication Evidence



Examples include:



```text

Successful logons

Failed logons

Source IP addresses

Logon types

Account lockouts

Privileged logons

RemoteInteractive sessions

```



Important Windows Event IDs include:



```text

4624 – Successful logon

4625 – Failed logon

4648 – Explicit credentials

4672 – Special privileges

4740 – Account lockout

```



\---



\## Network Evidence



Examples include:



```text

Firewall logs

Source IP

Destination IP

Source port

Destination port

Protocol

Connection action

DNS queries

URLs

Domains

```



\---



\## Microsoft Defender XDR Evidence



Useful Advanced Hunting tables include:



```text

DeviceProcessEvents

DeviceNetworkEvents

DeviceFileEvents

DeviceRegistryEvents

DeviceLogonEvents

DeviceEvents

```



Each table provides a different part of the endpoint story.



\---



\## Microsoft Sentinel Evidence



Sentinel may provide evidence from:



```text

SecurityEvent

Syslog

CommonSecurityLog

Heartbeat

AzureActivity

Custom tables

Analytics alerts

Incidents

```



Available tables depend on the configured data connectors and ingestion sources.



\---



\# 2. Preserve the Original Alert



Before beginning extensive investigation, record the original alert.



Capture:



```text

Alert Name:

Alert ID:

Incident ID:

Severity:

Detection Source:

Detection Time:

Device:

User:

IP:

Process:

File:

Hash:

MITRE Technique:

```



This establishes the starting point of the investigation.



\---



\# 3. Record Investigation Time



Document:



```text

Investigation Start:

Investigation End:

Analyst:

Time Zone:

```



Prefer consistent timestamps throughout the investigation.



For security investigations involving multiple systems, UTC is often useful because it avoids confusion between different local time zones.



Example:



```text

2026-08-10 14:32:18 UTC

```



\---



\# 4. Timestamp Accuracy



Time correlation is critical.



Two events appearing to occur at different times may actually represent the same activity if systems use different time zones.



Possible sources may record:



```text

UTC

Local time

Browser-localised time

Device local time

Firewall local time

```



Always determine which time basis is being used.



\---



\# UTC Conversion



PowerShell:



```powershell

Get-Date -AsUTC

```



Current local time:



```powershell

Get-Date

```



\---



\# ISO 8601



A useful standard timestamp format is:



```text

YYYY-MM-DDTHH:MM:SSZ

```



Example:



```text

2026-08-10T14:32:18Z

```



The `Z` represents UTC.



\---



\# 5. Preserve Raw Evidence



Where practical, preserve original evidence before modifying or removing suspicious artefacts.



Examples:



```text

Original KQL result

Original event log

Original file hash

Original command line

Original process tree

Original registry value

Original scheduled task

Original firewall log

Original alert

```



Avoid relying only on memory or screenshots.



\---



\# 6. Screenshots



Screenshots can provide useful supporting documentation.



Useful screenshots may include:



```text

Defender alert

Sentinel incident

Device timeline

Process tree

KQL result

Firewall event

File information

Detection rule

```



Screenshots should support the investigation rather than replace structured evidence.



\---



\# Screenshot Naming



Use descriptive filenames.



Example:



```text

2026-08-10\_defender-powershell-alert.png

2026-08-10\_device-process-tree.png

2026-08-10\_sentinel-failed-logons.png

2026-08-10\_firewall-remote-ip.png

```



Avoid names such as:



```text

Screenshot1.png

Screenshot2.png

NewImage.png

```



\---



\# 7. KQL Evidence



When a query produces important evidence, preserve:



```text

Query

Time range

Result

Timestamp

Table

Purpose

```



Example:



```text

Purpose:

Identify PowerShell execution on WS01.



Table:

DeviceProcessEvents



Time Range:

24 hours



Result:

PowerShell executed at 14:27 UTC.

```



\---



\# Process Evidence Query



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName,

&#x20;   SHA256

| order by Timestamp asc

```



\---



\# Authentication Evidence Query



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



\# Network Evidence Query



```kusto

DeviceNetworkEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessFileName,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   RemoteUrl,

&#x20;   Protocol,

&#x20;   ActionType

| order by Timestamp asc

```



\---



\# File Evidence Query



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

&#x20;   InitiatingProcessFileName

| order by Timestamp asc

```



\---



\# Registry Evidence Query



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

&#x20;   InitiatingProcessFileName

| order by Timestamp asc

```



\---



\# 8. File Evidence



For suspicious files, record:



```text

Filename

Full path

Size

Creation time

Modification time

SHA256

Associated process

Detection status

```



\---



\# Calculate SHA256



```powershell

Get-FileHash `

&#x20;   "C:\\Path\\File.exe" `

&#x20;   -Algorithm SHA256

```



Example documentation:



```text

File:

example.exe



Path:

C:\\ProgramData\\example.exe



SHA256:

<HASH>



Observed:

2026-08-10 14:29 UTC

```



\---



\# Why Hashes Matter



A cryptographic hash can help:



```text

Identify a specific file

Compare files

Search across devices

Create indicators

Correlate security telemetry

```



A hash does not explain what a file does.



It is an identifier used as part of the investigation.



\---



\# 9. Preserve Command Lines



Command lines often contain critical evidence.



Record the complete command where possible.



For example:



```text

Process:

powershell.exe



Parent:

<PARENT>



Command:

<COMPLETE COMMAND LINE>

```



Do not unnecessarily shorten the command because arguments may reveal:



```text

URLs

Files

Encoded content

Persistence

Downloads

Credentials

Network destinations

```



\---



\# 10. Process Relationships



Record parent-child relationships.



Example:



```text

explorer.exe

&#x20;    ↓

cmd.exe

&#x20;    ↓

powershell.exe

&#x20;    ↓

example.exe

```



Or:



```text

management-agent.exe

&#x20;       ↓

powershell.exe

```



This can significantly change how an event is interpreted.



\---



\# Process Evidence Table



| Time | Process | Parent | User | Command | Assessment |

|---|---|---|---|---|---|

| 14:27 | powershell.exe | example.exe | user01 | `<command>` | Investigate |

| 14:29 | payload.exe | powershell.exe | user01 | `<command>` | Suspicious |



\---



\# 11. Network Evidence



Record:



```text

Timestamp

Source

Destination

Port

Protocol

Process

Action

```



Example:



```text

Timestamp:

14:31 UTC



Device:

WS01



Process:

powershell.exe



Destination:

<REMOTE-IP>



Port:

443



Protocol:

TCP



Action:

ConnectionSuccess

```



\---



\# Correlate Endpoint and Firewall Evidence



Endpoint telemetry:



```text

14:31:02

powershell.exe

→ <REMOTE-IP>:443

```



Firewall telemetry:



```text

14:31:03

WS01

→ <REMOTE-IP>:443

ALLOW

```



Together, these provide stronger evidence than either source alone.



\---



\# 12. Authentication Evidence



Record:



```text

Timestamp

Account

Source IP

Destination

Logon Type

Success/Failure

```



Example:



```text

14:21 Failed login

14:22 Failed login

14:24 Successful login

```



This may become an important part of the incident timeline.



\---



\# 13. Registry Evidence



Record:



```text

Timestamp

Registry Key

Value Name

Value Data

Action

Initiating Process

```



Example:



```text

Registry Key:

HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run



Value:

Updater



Data:

C:\\ProgramData\\example.exe



Initiating Process:

powershell.exe

```



Do not remove the value before documenting it where evidence preservation is required and operationally safe.



\---



\# 14. Scheduled Task Evidence



Capture:



```text

Task Name

Task Path

Executable

Arguments

Trigger

Account

Creation Time

```



PowerShell:



```powershell

Get-ScheduledTask |

ForEach-Object {



&#x20;   \[PSCustomObject]@{

&#x20;       TaskName   = $\_.TaskName

&#x20;       TaskPath   = $\_.TaskPath

&#x20;       State      = $\_.State

&#x20;       Executable = ($\_.Actions.Execute -join ", ")

&#x20;       Arguments  = ($\_.Actions.Arguments -join ", ")

&#x20;   }

}

```



\---



\# 15. Service Evidence



Capture:



```text

Service Name

Display Name

Executable

Startup Type

Account

Current State

```



PowerShell:



```powershell

Get-CimInstance Win32\_Service |

Select-Object Name,

&#x20;             DisplayName,

&#x20;             State,

&#x20;             StartMode,

&#x20;             StartName,

&#x20;             PathName

```



\---



\# 16. Distinguish Evidence from Interpretation



This is extremely important.



An investigation should separate:



```text

Fact

```



from:



```text

Assessment

```



Example fact:



```text

14:27 UTC – powershell.exe executed with

\-ExecutionPolicy Bypass.

```



Interpretation:



```text

The execution requires further investigation because

ExecutionPolicy Bypass is monitored by the detection.

```



Do not write:



```text

14:27 UTC – attacker executed malicious PowerShell.

```



unless the evidence supports both \*\*attacker attribution\*\* and \*\*malicious intent\*\*.



\---



\# Evidence vs Assessment Example



| Evidence | Assessment |

|---|---|

| 8 failed logons from one IP | Possible brute-force activity |

| Successful RemoteInteractive logon | Access requires investigation |

| PowerShell launched | Execution observed |

| EncodedCommand used | Command requires decoding |

| External connection observed | Destination requires validation |

| Run key created | Possible persistence |



This keeps investigation notes defensible.



\---



\# 17. Build the Timeline



Once evidence is collected, place events in chronological order.



Example:



```text

14:21 Failed authentication

14:22 Failed authentication

14:24 Successful authentication

14:27 PowerShell execution

14:28 Discovery command

14:29 File creation

14:31 External connection

14:33 Registry modification

14:35 Scheduled task creation

14:38 Defender alert

```



\---



\# Timeline Table



| Time UTC | Source | Event | Entity | Assessment |

|---|---|---|---|---|

| 14:21 | Authentication | Failed logon | user01 | Investigate |

| 14:22 | Authentication | Failed logon | user01 | Repeated failure |

| 14:24 | Authentication | Successful logon | user01 | Correlate |

| 14:27 | Defender | PowerShell executed | WS01 | Suspicious context |

| 14:29 | File | File created | example.exe | Investigate |

| 14:31 | Network | External connection | Remote IP | Investigate |

| 14:33 | Registry | Run key created | WS01 | Possible persistence |



\---



\# 18. Start Before the Alert



Do not begin the timeline at the alert.



Example:



```text

&#x20;                   ALERT

&#x20;                     ↓

────────────────────────────────────

&#x20;  ↑          ↑       ↑

&#x20;Login     Execution  Detection

```



The compromise may have started well before the security product generated an alert.



Investigate both:



```text

Before Alert

After Alert

```



\---



\# 19. Expand the Timeline



If the earliest suspicious event occurs at the beginning of the current search window, expand backwards.



Example:



```text

Initial search:

1 hour



Earliest suspicious event:

Beginning of window



Action:

Expand to 6 hours

```



Repeat until the likely beginning of the incident is understood or available telemetry is exhausted.



\---



\# 20. Correlate Multiple Sources



A strong timeline may combine:



```text

DeviceLogonEvents

&#x20;      ↓

DeviceProcessEvents

&#x20;      ↓

DeviceFileEvents

&#x20;      ↓

DeviceNetworkEvents

&#x20;      ↓

DeviceRegistryEvents

&#x20;      ↓

Firewall Logs

&#x20;      ↓

Windows Event Logs

```



Example:



```text

4625

&#x20; ↓

4624

&#x20; ↓

PowerShell

&#x20; ↓

File Creation

&#x20; ↓

External Connection

&#x20; ↓

Run Key

```



This creates an attack narrative.



\---



\# 21. Correlation Does Not Automatically Mean Causation



Events occurring close together may be related, but proximity alone does not prove causation.



For example:



```text

14:30 PowerShell execution

14:31 External connection

```



does not automatically prove PowerShell created the connection.



Verify the initiating process where telemetry allows.



\---



\# 22. Create an Evidence Register



For larger investigations, maintain an evidence register.



| ID | Time UTC | Evidence | Source | Relevance |

|---|---|---|---|---|

| E001 | 14:21 | Failed login | DeviceLogonEvents | Initial access |

| E002 | 14:24 | Successful login | DeviceLogonEvents | Possible access |

| E003 | 14:27 | PowerShell execution | DeviceProcessEvents | Execution |

| E004 | 14:29 | File created | DeviceFileEvents | Payload |

| E005 | 14:31 | External connection | DeviceNetworkEvents | Possible C2 |

| E006 | 14:33 | Run key created | DeviceRegistryEvents | Persistence |



This makes it easier to reference evidence in the final report.



\---



\# 23. Record Query Purpose



Do not collect queries without explaining why they were used.



Example:



```text

Query:

DeviceNetworkEvents search for <REMOTE-IP>



Purpose:

Determine whether other devices communicated with the

same destination.



Result:

Three devices contacted the IP.



Next Action:

Investigate the additional endpoints.

```



This documents the analyst's reasoning process.



\---



\# 24. Record Negative Findings



Negative findings can also be useful.



Examples:



```text

No successful authentication identified.

No additional devices contacted the destination.

No persistence identified.

No Defender exclusions were added.

No additional copy of the hash was identified.

```



Avoid claiming something definitively did not happen if the telemetry source could not observe it.



Prefer:



```text

No evidence was identified in the available telemetry.

```



\---



\# 25. Document Evidence Gaps



Examples:



```text

PowerShell Script Block Logging was not enabled.

Firewall logs were unavailable before the retention period.

The endpoint was offline.

Historical process telemetry had expired.

The file had already been deleted.

```



Evidence gaps affect confidence in the final assessment.



\---



\# 26. Evidence Confidence



Useful assessment levels can include:



```text

Confirmed

High Confidence

Moderate Confidence

Low Confidence

Inconclusive

```



Confidence should reflect the quality and completeness of available evidence.



\---



\# 27. Scope the Evidence



Once an indicator is identified, search across the environment.



Useful pivots include:



```text

Account

Device

IP

Domain

URL

Hash

Filename

Command line

Registry path

Scheduled task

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

&#x20;   by DeviceName,

&#x20;      FileName

```



\---



\# Scope by IP



```kusto

DeviceNetworkEvents

| where Timestamp > ago(7d)

| where RemoteIP == "<REMOTE-IP>"

| summarize

&#x20;   Connections = count(),

&#x20;   FirstSeen = min(Timestamp),

&#x20;   LastSeen = max(Timestamp)

&#x20;   by DeviceName

```



\---



\# Scope by User



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where AccountName =\~ "<USER>"

| summarize

&#x20;   Events = count(),

&#x20;   FirstSeen = min(Timestamp),

&#x20;   LastSeen = max(Timestamp)

&#x20;   by DeviceName,

&#x20;      RemoteIP,

&#x20;      ActionType

```



\---



\# Scope by Command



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



\# 28. Evidence Preservation Before Containment



Containment may change the state of the system.



For example:



```text

Kill process

Delete file

Remove scheduled task

Delete registry value

Disable account

Isolate endpoint

```



Before taking destructive actions, preserve relevant evidence where operationally practical.



Security containment takes priority when delaying action would create unacceptable risk.



\---



\# 29. Chain of Custody



For routine SOC investigations, detailed forensic chain-of-custody procedures may not always be required.



However, incidents involving:



```text

Legal action

Law enforcement

Regulatory investigation

Insider threat

Disciplinary action

Formal digital forensics

```



may require strict evidence-handling procedures.



This can include recording:



```text

Who collected the evidence

When it was collected

Where it came from

How it was collected

Where it was stored

Who accessed it

Whether it was modified

```



Follow organisational and legal procedures where applicable.



\---



\# 30. Preserve Evidence Integrity



Where formal evidence preservation is required:



```text

Avoid modifying original evidence

Work from copies where appropriate

Calculate hashes

Restrict access

Record collection details

Maintain secure storage

Document transfers

```



\---



\# Evidence Hash Example



```powershell

Get-FileHash `

&#x20;   "C:\\Evidence\\suspicious-file.exe" `

&#x20;   -Algorithm SHA256

```



Record:



```text

Evidence ID:

E007



Filename:

suspicious-file.exe



SHA256:

<HASH>



Collected:

<TIMESTAMP>



Collected By:

<ANALYST>

```



\---



\# 31. Timeline and MITRE ATT\&CK



Once the timeline is established, relevant behaviour can be mapped to ATT\&CK.



Example:



| Time | Activity | ATT\&CK Stage |

|---|---|---|

| 14:24 | Remote login | Initial Access |

| 14:27 | PowerShell | Execution |

| 14:28 | System discovery | Discovery |

| 14:31 | External connection | Command and Control |

| 14:33 | Run key | Persistence |



ATT\&CK should help describe behaviour, not replace evidence.



\---



\# 32. Investigation Notes Template



```text

Incident:

<INCIDENT>



Analyst:

<ANALYST>



Investigation Start:

<TIMESTAMP>



Time Zone:

UTC



Affected Device:

<DEVICE>



Affected User:

<USER>



Initial Alert:

<ALERT>



Initial Evidence:

<DETAILS>



Investigation Actions:

<ACTIONS>



Key Findings:

<FINDINGS>



Evidence:

<EVIDENCE REFERENCES>



Timeline:

<TIMELINE>



Scope:

<SCOPE>



Evidence Gaps:

<GAPS>



Classification:

<CLASSIFICATION>



Confidence:

<CONFIDENCE>



Containment:

<ACTIONS>



Remediation:

<ACTIONS>



Recommendations:

<RECOMMENDATIONS>

```



\---



\# 33. Final Timeline Template



```text

Incident Timeline



YYYY-MM-DD HH:MM:SS UTC

Source:

Event:

Entity:

Evidence ID:

Assessment:



YYYY-MM-DD HH:MM:SS UTC

Source:

Event:

Entity:

Evidence ID:

Assessment:



YYYY-MM-DD HH:MM:SS UTC

Source:

Event:

Entity:

Evidence ID:

Assessment:

```



\---



\# 34. Example Incident Timeline



```text

2026-08-10 14:21:12 UTC

Source: DeviceLogonEvents

Event: Failed RemoteInteractive logon

Entity: user01 / <SOURCE-IP>

Evidence: E001

Assessment: First identified suspicious authentication event



2026-08-10 14:24:43 UTC

Source: DeviceLogonEvents

Event: Successful RemoteInteractive logon

Entity: user01 / WS01

Evidence: E002

Assessment: Requires correlation with subsequent endpoint activity



2026-08-10 14:27:06 UTC

Source: DeviceProcessEvents

Event: PowerShell executed

Entity: WS01

Evidence: E003

Assessment: Suspicious execution following remote authentication



2026-08-10 14:29:17 UTC

Source: DeviceFileEvents

Event: File created

Entity: example.exe

Evidence: E004

Assessment: Potential payload



2026-08-10 14:31:22 UTC

Source: DeviceNetworkEvents

Event: External connection

Entity: <REMOTE-IP>:443

Evidence: E005

Assessment: Destination requires validation



2026-08-10 14:33:40 UTC

Source: DeviceRegistryEvents

Event: Run key modified

Entity: WS01

Evidence: E006

Assessment: Possible persistence

```



\---



\# 35. Final Incident Narrative



After building the timeline, summarise the incident in plain language.



Example:



```text

The investigation identified repeated authentication failures

against the affected account followed by a successful

RemoteInteractive logon.



Shortly after authentication, PowerShell execution was observed

on the affected endpoint.



Endpoint telemetry subsequently recorded file creation, external

network communication, and modification of a registry Run key.



The events were correlated chronologically and scoped across the

environment using the account, file hash, and remote network

destination.



The final incident classification was based on the combined

authentication, process, file, network, and registry evidence

rather than any individual alert.

```



\---



\# 36. Investigation Documentation Principles



Good incident documentation should be:



```text

Accurate

Chronological

Objective

Repeatable

Evidence-based

Concise

Understandable

```



Avoid unnecessary assumptions.



\---



\# Poor Documentation



```text

Hacker got into server and ran malicious PowerShell.

```



Problems:



```text

No timestamp

No evidence

No source

No account

No process context

No explanation

Unsupported attribution

```



\---



\# Better Documentation



```text

At 14:24 UTC, DeviceLogonEvents recorded a successful

RemoteInteractive authentication for user01 from <SOURCE-IP>.



At 14:27 UTC, DeviceProcessEvents recorded powershell.exe

executing on WS01 under the same account.



The PowerShell command and subsequent endpoint activity were

reviewed to determine whether the execution was related to the

authentication event.

```



This separates observation from conclusion.



\---



\# Evidence Checklist



```text

\[ ] Original alert preserved

\[ ] Alert ID recorded

\[ ] Incident ID recorded

\[ ] Detection timestamp recorded

\[ ] Investigation time zone recorded

\[ ] Device recorded

\[ ] Account recorded

\[ ] Authentication evidence collected

\[ ] Process evidence collected

\[ ] Command lines preserved

\[ ] Parent processes recorded

\[ ] File evidence collected

\[ ] SHA256 hashes recorded

\[ ] Network evidence collected

\[ ] Firewall evidence correlated where available

\[ ] Registry evidence collected

\[ ] Scheduled tasks documented where relevant

\[ ] Services documented where relevant

\[ ] Security-control changes documented

\[ ] KQL queries preserved

\[ ] Query purpose documented

\[ ] Screenshots named clearly

\[ ] Negative findings recorded

\[ ] Evidence gaps recorded

\[ ] Evidence scoped across environment

\[ ] Timeline created

\[ ] Facts separated from assessments

\[ ] Confidence recorded

\[ ] Containment actions recorded

\[ ] Final narrative written

```



\---



\# Key Lessons



\- Preserve important evidence before destructive remediation where practical.

\- Record the original alert and investigation context.

\- Use consistent timestamps throughout the investigation.

\- UTC can simplify correlation across multiple systems.

\- Process command lines should be preserved because arguments may contain critical evidence.

\- Cryptographic hashes help identify and scope files.

\- Parent-child process relationships provide valuable execution context.

\- Endpoint and firewall telemetry can provide independent evidence of network communication.

\- Facts should be clearly separated from analyst interpretation.

\- Events occurring close together are not automatically causally related.

\- Start the investigation before the alert timestamp and expand the time window when necessary.

\- Record negative findings and evidence gaps.

\- Use environment-wide pivots to determine incident scope.

\- Formal incidents may require chain-of-custody procedures beyond normal SOC documentation.

\- ATT\&CK mapping should describe observed behaviour rather than replace evidence.

\- A professional incident timeline converts disconnected telemetry into a clear security narrative.

