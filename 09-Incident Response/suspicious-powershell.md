\# Suspicious PowerShell Investigation



\## Overview



PowerShell is a legitimate Windows administration and automation framework, but its capabilities can also be abused by attackers.



Security monitoring may identify PowerShell activity containing indicators such as:



```text

\-EncodedCommand

\-ExecutionPolicy Bypass

\-WindowStyle Hidden

Invoke-WebRequest

DownloadString

IEX

FromBase64String

```



The presence of one of these indicators does not automatically mean malicious activity occurred.



Legitimate software, management agents, deployment platforms, administrators, and security tools can also use PowerShell.



The objective of this playbook is to determine:



```text

Why did PowerShell execute?

Who executed it?

What launched it?

What command was executed?

Was the command encoded?

Did it download or create anything?

Did it communicate externally?

Did it modify the system?

Was persistence established?

Was the activity seen elsewhere?

Is the behaviour authorised?

```



Investigation workflow:



```text

PowerShell Alert

&#x20;      ↓

Review Detection

&#x20;      ↓

Identify Device/User

&#x20;      ↓

Inspect Command Line

&#x20;      ↓

Identify Parent Process

&#x20;      ↓

Decode if Required

&#x20;      ↓

Review Child Processes

&#x20;      ↓

Review Network Activity

&#x20;      ↓

Review File Activity

&#x20;      ↓

Review Registry Activity

&#x20;      ↓

Check Persistence

&#x20;      ↓

Scope Environment

&#x20;      ↓

Validate Legitimate Activity

&#x20;      ↓

Classify

&#x20;      ↓

Contain / Tune / Close

```



\---



\# Why PowerShell Is Monitored



PowerShell provides access to:



```text

Windows APIs

WMI/CIM

Registry

File system

Networking

Processes

Services

Active Directory

Remote administration

.NET Framework

```



This makes it extremely useful for administration.



The same functionality can also be abused for:



```text

Execution

Discovery

Downloading payloads

Persistence

Credential access

Security-control modification

Lateral movement

Command and control

```



Therefore, PowerShell should be investigated based on \*\*behaviour and context\*\*, not merely its presence.



\---



\# 1. Start with the Alert



Record:



```text

Alert:

Timestamp:

Severity:

Device:

Account:

Process:

Command Line:

Parent Process:

Detection Source:

Rule Name:

```



Example:



```text

Alert:

Suspicious PowerShell Execution



Device:

<DEVICE>



Account:

<USER>



Process:

powershell.exe



Parent Process:

<PARENT-PROCESS>



Detection Source:

Microsoft Defender XDR

```



\---



\# 2. Review the Detection Logic



Understand exactly why the alert triggered.



Example custom detection:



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

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

```



Determine which condition matched.



\---



\# Detection Indicators



Common investigation indicators include:



```text

\-EncodedCommand

\-enc

\-ExecutionPolicy Bypass

\-WindowStyle Hidden

\-NoProfile

Invoke-WebRequest

Invoke-RestMethod

DownloadString

DownloadFile

FromBase64String

IEX

Invoke-Expression

```



None should be treated as malicious in isolation.



\---



\# 3. Identify the Device



Determine:



```text

Hostname

Operating system

Device role

Risk level

Exposure level

Network segment

Logged-on users

Recent alerts

```



Ask:



```text

Is this a workstation?

Server?

Domain Controller?

Management server?

Security system?

```



Device role can significantly change the interpretation of PowerShell activity.



\---



\# 4. Identify the Account



Determine:



```text

Account name

Account type

Privilege level

Expected device

Recent logons

Normal administrative role

```



Ask:



```text

Should this user be running PowerShell?

```



PowerShell executed by an administrator may be legitimate, but administrator accounts can also be compromised.



\---



\# Account Authentication History



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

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



Look for suspicious authentication before the PowerShell event.



\---



\# 5. Investigate the PowerShell Process



Query:



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine,

&#x20;   SHA256

| order by Timestamp asc

```



\---



\# Questions to Answer



```text

Which PowerShell executable ran?

Where was it located?

Who executed it?

What was the command line?

What was the parent process?

Was the execution interactive?

Was the command hidden?

Was content encoded?

Was anything downloaded?

```



\---



\# Expected PowerShell Paths



Common Windows PowerShell path:



```text

C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe

```



PowerShell 7 commonly uses:



```text

C:\\Program Files\\PowerShell\\7\\pwsh.exe

```



An executable named `powershell.exe` outside an expected location should receive additional scrutiny.



Do not rely solely on filename.



\---



\# 6. Investigate the Parent Process



The parent process is one of the most important investigation pivots.



Example:



```text

explorer.exe

&#x20;    ↓

powershell.exe

```



could indicate interactive execution.



Another example:



```text

management-agent.exe

&#x20;       ↓

powershell.exe

```



could represent legitimate automation.



Another:



```text

document-application.exe

&#x20;       ↓

powershell.exe

&#x20;       ↓

external connection

```



may warrant deeper investigation.



\---



\# Query Parent Process Information



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| project

&#x20;   Timestamp,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath,

&#x20;   InitiatingProcessCommandLine,

&#x20;   InitiatingProcessSHA256

| order by Timestamp asc

```



\---



\# Parent Process Validation



Investigate:



```text

Filename

Path

SHA256

Digital signature

Publisher

Command line

Expected purpose

Frequency

Other devices using it

```



A familiar filename alone is insufficient evidence of legitimacy.



\---



\# Management Agents



Management platforms frequently execute PowerShell for:



```text

Configuration

Inventory

Compliance

Software deployment

Remediation

Monitoring

```



Examples may include:



```text

Microsoft management components

Azure agents

Endpoint-management agents

Configuration-management tools

Security platforms

```



If PowerShell is launched by a management agent, validate the \*\*full path and purpose\*\* before deciding the activity is benign.



\---



\# 7. Examine the Command Line



Review the complete:



```text

ProcessCommandLine

```



Look for:



```text

Script path

URLs

IP addresses

Encoded data

Hidden execution

Downloaded files

Registry commands

Defender changes

Scheduled tasks

Credentials

Network discovery

```



\---



\# EncodedCommand



PowerShell supports:



```text

\-EncodedCommand

```



which allows a Base64-encoded command to be supplied.



This feature is legitimate but frequently monitored because it can obscure command content.



\---



\# Important Encoding Principle



Base64 is \*\*encoding\*\*, not encryption.



It should not automatically be described as malicious obfuscation.



The analyst should decode the content and inspect what it actually does.



\---



\# Decode Base64 with PowerShell



For a known Base64 string:



```powershell

$Encoded = "<BASE64>"



\[System.Text.Encoding]::Unicode.GetString(

&#x20;   \[System.Convert]::FromBase64String($Encoded)

)

```



PowerShell `-EncodedCommand` commonly uses UTF-16LE/Unicode encoding.



\---



\# Decode Base64 with KQL



Where appropriate:



```kusto

print Encoded = "<BASE64>"

| extend Decoded = base64\_decode\_tostring(Encoded)

```



Be aware that encoding assumptions can affect the result.



\---



\# Safety When Decoding



Decoding a string is different from executing it.



The investigation goal is:



```text

Decode

&#x20; ↓

Read

&#x20; ↓

Analyse

```



not:



```text

Decode

&#x20; ↓

Execute

```



Never execute unknown decoded content simply to determine what it does.



\---



\# 8. Investigate Child Processes



PowerShell may launch additional processes.



Look for processes occurring around the same timestamp.



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

&#x20;   Timestamp,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessId,

&#x20;   ProcessId

| order by Timestamp asc

```



Review the process tree in Defender XDR where available.



\---



\# Potential Child Processes



Examples requiring context include:



```text

cmd.exe

certutil.exe

bitsadmin.exe

rundll32.exe

reg.exe

schtasks.exe

net.exe

net1.exe

whoami.exe

ipconfig.exe

curl.exe

```



These are legitimate Windows tools and are not inherently malicious.



\---



\# 9. Investigate Network Activity



Determine whether PowerShell created network connections.



```kusto

DeviceNetworkEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where InitiatingProcessFileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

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



\# Network Questions



Ask:



```text

Did PowerShell contact the Internet?

Which destination?

Which port?

Was the connection successful?

Was a URL involved?

Is the destination expected?

Was the same destination contacted repeatedly?

Did other devices contact it?

```



\---



\# Scope a Remote IP



```kusto

DeviceNetworkEvents

| where Timestamp > ago(7d)

| where RemoteIP == "<REMOTE-IP>"

| summarize

&#x20;   FirstSeen = min(Timestamp),

&#x20;   LastSeen = max(Timestamp),

&#x20;   Connections = count()

&#x20;   by DeviceName,

&#x20;      InitiatingProcessFileName

| order by Connections desc

```



\---



\# Scope a Domain or URL



```kusto

DeviceNetworkEvents

| where Timestamp > ago(7d)

| where RemoteUrl has "<DOMAIN>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessFileName,

&#x20;   RemoteIP,

&#x20;   RemoteUrl,

&#x20;   ActionType

| order by Timestamp asc

```



\---



\# Firewall Correlation



Where firewall logs are available, compare:



```text

Timestamp

Source IP

Destination IP

Destination port

Protocol

Action

```



Conceptually:



```text

PowerShell

&#x20;   ↓

DeviceNetworkEvents

&#x20;   ↓

Remote IP

&#x20;   ↓

Firewall Logs

&#x20;   ↓

Connection Correlation

```



\---



\# 10. Investigate File Activity



PowerShell can create, modify, rename, or delete files.



Query:



```kusto

DeviceFileEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where InitiatingProcessFileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

| project

&#x20;   Timestamp,

&#x20;   ActionType,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   SHA256,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp asc

```



\---



\# File Questions



Ask:



```text

What file was created?

Where?

Was it executed?

What is the hash?

Did Defender detect it?

Was it deleted afterwards?

Was the same file seen elsewhere?

```



\---



\# Scope a Hash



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



\---



\# Local File Hash



```powershell

Get-FileHash `

&#x20;   "C:\\Path\\File.exe" `

&#x20;   -Algorithm SHA256

```



\---



\# 11. Investigate Registry Activity



PowerShell may modify the registry.



Query:



```kusto

DeviceRegistryEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where InitiatingProcessFileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

| project

&#x20;   Timestamp,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp asc

```



\---



\# Registry Areas of Interest



Depending on the incident, investigate changes involving:



```text

Run keys

RunOnce

Services

Security configuration

Defender settings

Firewall settings

Application configuration

```



\---



\# Run-Key Persistence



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

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName

| order by Timestamp asc

```



\---



\# 12. Investigate Scheduled Tasks



PowerShell may be used to create scheduled tasks.



Local inspection:



```powershell

Get-ScheduledTask |

Select-Object TaskName,

&#x20;             TaskPath,

&#x20;             State

```



Inspect task actions:



```powershell

Get-ScheduledTask |

ForEach-Object {



&#x20;   \[PSCustomObject]@{

&#x20;       TaskName   = $\_.TaskName

&#x20;       TaskPath   = $\_.TaskPath

&#x20;       Executable = ($\_.Actions.Execute -join ", ")

&#x20;       Arguments  = ($\_.Actions.Arguments -join ", ")

&#x20;   }

}

```



Investigate unexpected tasks rather than removing them immediately.



\---



\# Scheduled Task Questions



```text

When was it created?

Who created it?

What does it execute?

Does it launch PowerShell?

What arguments are supplied?

Is the task expected?

```



\---



\# 13. Investigate Services



PowerShell can also interact with Windows services.



Review:



```powershell

Get-CimInstance Win32\_Service |

Select-Object Name,

&#x20;             DisplayName,

&#x20;             State,

&#x20;             StartMode,

&#x20;             StartName,

&#x20;             PathName

```



Look for unexpected services or unusual executable paths.



\---



\# 14. Investigate Defender Changes



Attackers may attempt to weaken endpoint protection.



Check local status:



```powershell

Get-MpComputerStatus

```



Review preferences:



```powershell

Get-MpPreference

```



Review exclusions:



```powershell

Get-MpPreference |

Select-Object ExclusionPath,

&#x20;             ExclusionProcess,

&#x20;             ExclusionExtension

```



\---



\# Hunt Defender-Related Registry Activity



```kusto

DeviceRegistryEvents

| where Timestamp > ago(7d)

| where RegistryKey has "Windows Defender"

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



Interpret results carefully because legitimate management platforms also configure Defender.



\---



\# Defender Exclusion Investigation



An unexpected exclusion should trigger questions such as:



```text

When was it created?

Which process created it?

Which account was involved?

Was it deployed by policy?

Does the path make sense?

Was suspicious activity observed afterwards?

```



Do not automatically delete an exclusion before determining its source.



\---



\# 15. Review PowerShell Event Logs



PowerShell activity may be available in:



```text

Microsoft-Windows-PowerShell/Operational

```



Query:



```powershell

Get-WinEvent `

&#x20;   -LogName "Microsoft-Windows-PowerShell/Operational" `

&#x20;   -MaxEvents 100

```



\---



\# Event ID 4104



When Script Block Logging is enabled:



```text

4104

```



can provide script-block content.



```powershell

Get-WinEvent `

&#x20;   -FilterHashtable @{

&#x20;       LogName = "Microsoft-Windows-PowerShell/Operational"

&#x20;       Id      = 4104

&#x20;   } `

&#x20;   -MaxEvents 100

```



\---



\# Search Script Blocks



```powershell

Get-WinEvent `

&#x20;   -FilterHashtable @{

&#x20;       LogName   = "Microsoft-Windows-PowerShell/Operational"

&#x20;       Id        = 4104

&#x20;       StartTime = (Get-Date).AddDays(-1)

&#x20;   } |

Where-Object {

&#x20;   $\_.Message -match "EncodedCommand|Invoke-WebRequest|DownloadString|FromBase64String"

}

```



\---



\# Why Script Block Logging Matters



Process telemetry may show:



```text

powershell.exe -File script.ps1

```



while Script Block Logging may provide visibility into commands executed inside the script.



Logging availability depends on configuration.



\---



\# 16. Review Process Creation Events



Windows Event ID:



```text

4688

```



may provide process-creation evidence when the required auditing is enabled.



```powershell

Get-WinEvent `

&#x20;   -FilterHashtable @{

&#x20;       LogName   = "Security"

&#x20;       Id        = 4688

&#x20;       StartTime = (Get-Date).AddDays(-1)

&#x20;   } |

Where-Object {

&#x20;   $\_.Message -match "powershell.exe|pwsh.exe"

}

```



\---



\# 17. Look for Discovery Activity



PowerShell activity followed by reconnaissance may increase suspicion.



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



Hunt:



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



\# 18. Look for Download Activity



PowerShell can legitimately retrieve remote content.



Indicators may include:



```text

Invoke-WebRequest

Invoke-RestMethod

WebClient

DownloadString

DownloadFile

curl

```



If identified, determine:



```text

What URL?

What destination?

What file?

Was it executed?

Was the domain expected?

```



\---



\# 19. Look for Hidden Execution



Indicators such as:



```text

\-WindowStyle Hidden

```



may indicate an attempt to execute without displaying a normal PowerShell window.



However, legitimate background automation can also use hidden execution.



Correlate with:



```text

Parent process

User

Command

Network activity

File activity

Persistence

```



\---



\# 20. Execution Policy Bypass



PowerShell may be launched with:



```text

\-ExecutionPolicy Bypass

```



This is frequently monitored but is not inherently malicious.



Legitimate deployment and management scripts may use it.



The analyst should determine:



```text

Who launched it?

Why?

Which script ran?

Was it expected?

What did the script do?

```



\---



\# 21. Scope the Command



If a distinctive command or script path is identified, search the environment.



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where ProcessCommandLine has "<SEARCH-TERM>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName

| order by Timestamp asc

```



\---



\# Scope by Parent Process



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| where InitiatingProcessFileName =\~ "<PARENT-PROCESS>"

| summarize

&#x20;   Executions = count(),

&#x20;   FirstSeen = min(Timestamp),

&#x20;   LastSeen = max(Timestamp)

&#x20;   by DeviceName

| order by Executions desc

```



This can help determine whether the behaviour is widespread management activity or isolated execution.



\---



\# Scope by Script



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where ProcessCommandLine has "<SCRIPT-NAME>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName

| order by Timestamp asc

```



\---



\# 22. Validate Legitimate Management Activity



One of the most important PowerShell investigation skills is distinguishing legitimate automation from attacker activity.



Possible legitimate sources include:



```text

Azure management agents

Microsoft Intune

MECM / SCCM

Monitoring agents

Configuration-management software

Security software

Backup systems

Approved administrators

```



\---



\# Validation Checklist



Before classifying the parent process as legitimate, validate:



```text

\[ ] Expected filename

\[ ] Expected folder path

\[ ] Valid digital signature where applicable

\[ ] Expected publisher

\[ ] Expected command line

\[ ] Expected device role

\[ ] Expected execution frequency

\[ ] Same behaviour on similar devices

\[ ] No suspicious surrounding activity

```



\---



\# Example Management-Agent Scenario



A detection might show:



```text

management-agent.exe

&#x20;       ↓

powershell.exe

&#x20;       ↓

\-ExecutionPolicy Bypass

```



The command-line indicator correctly triggered the detection.



Further investigation may establish that:



```text

Parent process is legitimate

Executable path is expected

Digital signature is valid

Command performs authorised configuration

Same activity appears on managed systems

No suspicious network activity exists

No persistence was introduced

```



Classification:



```text

Benign Positive

```



\---



\# Important Tuning Principle



Do not exclude an application simply because its filename appears legitimate.



A broad exclusion such as:



```kusto

| where InitiatingProcessFileName !\~ "management-agent.exe"

```



may unnecessarily reduce detection coverage.



Prefer validation using additional context where practical.



\---



\# Stronger Context



Potential characteristics include:



```text

Filename

Folder path

Signer

Command pattern

Expected device

Expected account

```



Detection tuning should remain as narrow as possible.



\---



\# 23. Build the Timeline



Example:



```text

13:42 User logged on

13:45 Parent process started

13:45 PowerShell launched

13:45 Encoded command executed

13:46 External connection created

13:47 File written to disk

13:48 File executed

13:50 Registry Run key modified

13:52 Defender alert generated

```



This is much stronger evidence than:



```text

PowerShell used EncodedCommand

```



\---



\# Example Benign Timeline



```text

09:00 Management agent starts

09:00 PowerShell launched

09:00 Configuration script runs

09:01 Expected registry configuration updated

09:01 PowerShell exits

09:01 No suspicious network activity

```



Context changes the assessment.



\---



\# 24. Determine Scope



Pivot across:



```text

Device

Account

Parent process

Command

Script

Hash

IP

Domain

Registry key

```



Ask:



```text

Was this only one endpoint?

Do all managed endpoints show it?

Was the same command run elsewhere?

Did other devices contact the same destination?

Was the same file created elsewhere?

```



\---



\# 25. Classify the Activity



Possible outcomes:



```text

True Positive – Malicious

Benign Positive

False Positive

Administrative Activity

Inconclusive

```



\---



\# True Positive Example



Evidence:



```text

Unexpected remote login

&#x20;       ↓

PowerShell

&#x20;       ↓

Encoded command

&#x20;       ↓

External download

&#x20;       ↓

Payload execution

&#x20;       ↓

Persistence

```



Possible classification:



```text

Confirmed Malicious Activity

```



\---



\# Benign Positive Example



Evidence:



```text

Known management agent

&#x20;       ↓

Expected path

&#x20;       ↓

PowerShell Bypass

&#x20;       ↓

Approved configuration script

&#x20;       ↓

No suspicious follow-on activity

```



Possible classification:



```text

Benign Positive

```



\---



\# Inconclusive Example



Evidence:



```text

PowerShell alert

&#x20;     ↓

Command unavailable

&#x20;     ↓

Parent unclear

&#x20;     ↓

Historical telemetry expired

```



Classification:



```text

Inconclusive

```



Document the evidence gap.



\---



\# 26. Containment



If malicious PowerShell activity is confirmed or strongly suspected, response actions may include:



```text

Isolate device

Disable compromised account

Terminate malicious process

Block malicious indicators

Remove persistence

Remove malicious files

Reset credentials

Investigate lateral movement

```



Follow organisational incident-response procedures.



\---



\# 27. Preserve Evidence



Before destructive remediation where practical, preserve:



```text

Command line

Decoded command

Process tree

Hashes

Files

Network destinations

Registry changes

Scheduled tasks

Authentication events

Screenshots

KQL results

```



\---



\# 28. Detection Tuning



After confirming legitimate activity, consider whether the rule needs tuning.



Workflow:



```text

Alert Noise

&#x20;   ↓

Investigate

&#x20;   ↓

Confirm Legitimate Activity

&#x20;   ↓

Identify Stable Characteristics

&#x20;   ↓

Create Narrow Exclusion

&#x20;   ↓

Test

&#x20;   ↓

Monitor

```



\---



\# Example Detection Tuning



Original query:



```kusto

DeviceProcessEvents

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



If a \*\*specific, validated management process\*\* repeatedly generates known benign activity, a carefully tested exclusion could be considered.



For example:



```kusto

| where not (

&#x20;   InitiatingProcessFileName =\~ "<VALIDATED-PROCESS>"

&#x20;   and InitiatingProcessFolderPath =\~ "<VALIDATED-PATH>"

)

```



Use only attributes that are actually available and reliable in the environment.



\---



\# Avoid Over-Tuning



Do not progressively exclude every process that generates an alert.



That can turn:



```text

High Noise Detection

```



into:



```text

Low Visibility Detection

```



The goal is:



```text

Useful Signal

\+

Acceptable Noise

\+

Preserved Coverage

```



\---



\# 29. Investigation Summary Template



```text

Incident:

Suspicious PowerShell Execution



Detection Time:

<TIMESTAMP>



Device:

<DEVICE>



Account:

<USER>



PowerShell:

<powershell.exe / pwsh.exe>



Command:

<COMMAND>



Parent Process:

<PARENT>



Parent Path:

<PATH>



Encoded:

<YES / NO>



Decoded Content:

<SUMMARY>



Network Activity:

<DETAILS>



File Activity:

<DETAILS>



Registry Activity:

<DETAILS>



Persistence:

<DETAILS>



Scope:

<DEVICES / USERS>



Classification:

<CLASSIFICATION>



Containment:

<ACTIONS>



Recommendations:

<RECOMMENDATIONS>

```



\---



\# Example Analyst Conclusion



```text

The alert was generated because PowerShell executed with a

command-line characteristic monitored by the custom detection.



The process tree, command line, parent-process path, user context,

network activity, file activity, and registry telemetry were

reviewed.



The parent process was validated against its expected role and

location, and the same execution pattern was compared across

other managed endpoints.



No classification was made solely from the presence of the

PowerShell command-line indicator.



The final verdict was based on the complete execution context and

surrounding endpoint activity.

```



\---



\# Investigation Checklist



```text

\[ ] Alert reviewed

\[ ] Detection logic reviewed

\[ ] Triggering condition identified

\[ ] Device identified

\[ ] User identified

\[ ] PowerShell version identified

\[ ] Executable path reviewed

\[ ] Command line reviewed

\[ ] Parent process identified

\[ ] Parent path reviewed

\[ ] Parent hash reviewed where required

\[ ] Digital signature considered

\[ ] Encoded content decoded safely

\[ ] Child processes reviewed

\[ ] Network activity reviewed

\[ ] Remote IP/domain scoped

\[ ] File activity reviewed

\[ ] File hashes scoped

\[ ] Registry activity reviewed

\[ ] Scheduled tasks reviewed

\[ ] Services reviewed

\[ ] Defender configuration reviewed

\[ ] PowerShell 4104 events reviewed where available

\[ ] Process creation events reviewed

\[ ] Discovery activity checked

\[ ] Environment-wide scope established

\[ ] Legitimate management activity considered

\[ ] Timeline created

\[ ] Activity classified

\[ ] Containment considered

\[ ] Detection tuning considered

\[ ] Investigation documented

```



\---



\# Key Investigation Questions



```text

Why did the detection trigger?

Which PowerShell executable ran?

Who executed it?

What was the full command?

What launched PowerShell?

Is the parent process legitimate?

Where is the parent executable located?

Was the command encoded?

What does the decoded content do?

Did PowerShell create files?

Did it connect externally?

Did it launch child processes?

Did it modify the registry?

Did it create persistence?

Were Defender settings changed?

Did the same behaviour occur elsewhere?

Does the activity match approved administration?

```



\---



\# Security Principles



```text

PowerShell ≠ Malicious



Encoded PowerShell ≠ Malicious



ExecutionPolicy Bypass ≠ Malicious



Hidden PowerShell ≠ Malicious

```



These are \*\*investigation indicators\*\*.



A stronger conclusion comes from correlation:



```text

Suspicious Authentication

&#x20;       +

Suspicious PowerShell

&#x20;       +

External Communication

&#x20;       +

Payload Creation

&#x20;       +

Persistence

&#x20;       =

Much Stronger Evidence

```



\---



\# Lessons Learned



\- PowerShell is a legitimate administrative framework that is also frequently abused by attackers.

\- Command-line indicators should initiate investigation rather than automatically determine the verdict.

\- The parent process is one of the most important pivots in a PowerShell investigation.

\- Process paths and digital signatures can help distinguish legitimate software from lookalike executables.

\- Base64 encoding should be decoded and inspected rather than assumed to be malicious.

\- Unknown decoded commands should be analysed without executing them.

\- Network activity can reveal whether PowerShell communicated with remote infrastructure.

\- File telemetry can identify downloaded or staged payloads.

\- Registry and scheduled-task activity can reveal persistence.

\- Defender configuration changes should be investigated when PowerShell is involved.

\- Script Block Logging can provide valuable visibility into executed PowerShell content.

\- Environment-wide scoping can distinguish isolated suspicious execution from common management activity.

\- Management agents can legitimately trigger suspicious-PowerShell detections.

\- Legitimate parent processes should be validated using more than filename alone.

\- Detection tuning should be narrow, tested, and based on verified behaviour.

\- The strongest PowerShell investigations correlate authentication, process, network, file, registry, and security-control telemetry.

