\# PowerShell Security Investigation



\## Overview



PowerShell is useful for investigating suspicious activity on Windows endpoints and servers.



During an investigation, PowerShell can help examine:



\- Running processes

\- Process command lines

\- Parent-child process relationships

\- Network connections

\- Listening ports

\- Files and hashes

\- Scheduled tasks

\- Registry persistence

\- Services

\- Local accounts

\- Local administrators

\- Windows event logs

\- Microsoft Defender status



A useful investigation model is:



```text

Alert / Suspicious Activity

&#x20;         ↓

Process

&#x20;         ↓

Command Line

&#x20;         ↓

Parent Process

&#x20;         ↓

Network Activity

&#x20;         ↓

Files

&#x20;         ↓

Persistence

&#x20;         ↓

Accounts

&#x20;         ↓

Event Logs

&#x20;         ↓

Defender XDR

&#x20;         ↓

Timeline / Conclusion

```



\---



\# Investigation Principles



Before changing anything on a potentially compromised system:



```text

Observe

&#x20;  ↓

Collect

&#x20;  ↓

Correlate

&#x20;  ↓

Understand

&#x20;  ↓

Contain if required

&#x20;  ↓

Remediate

```



Avoid immediately deleting files, killing processes, or removing persistence unless containment requires it.



Changing the system too early can destroy useful evidence.



\---



\# Record Investigation Time



Start by recording the current time:



```powershell

Get-Date

```



UTC:



```powershell

(Get-Date).ToUniversalTime()

```



Timestamps are important when correlating local activity with:



```text

Microsoft Defender XDR

Microsoft Sentinel

Windows Event Logs

Firewall Logs

Syslog

```



\---



\# Basic Host Information



Identify the system:



```powershell

hostname

```



Current user:



```powershell

whoami

```



System information:



```powershell

Get-ComputerInfo |

Select-Object CsName,

&#x20;             CsDomain,

&#x20;             WindowsProductName,

&#x20;             WindowsVersion,

&#x20;             OsArchitecture

```



\---



\# Running Processes



Start with:



```powershell

Get-Process

```



Useful properties:



```powershell

Get-Process |

Select-Object Name, Id, CPU, Path

```



Look for:



```text

Unexpected processes

Unusual executable paths

Unexpected PowerShell instances

Processes running from temporary directories

Unusual resource consumption

```



A process should not be classified as malicious solely because its name looks unfamiliar.



\---



\# Process Command Lines



Command-line information often provides more context than the process name.



```powershell

Get-CimInstance Win32\_Process |

Select-Object Name,

&#x20;             ProcessId,

&#x20;             ParentProcessId,

&#x20;             ExecutablePath,

&#x20;             CommandLine

```



This can reveal:



```text

Script arguments

Encoded commands

URLs

File paths

Execution switches

Remote destinations

```



\---



\# Investigate PowerShell Processes



```powershell

Get-CimInstance Win32\_Process |

Where-Object {

&#x20;   $\_.Name -in @(

&#x20;       "powershell.exe",

&#x20;       "pwsh.exe"

&#x20;   )

} |

Select-Object ProcessId,

&#x20;             ParentProcessId,

&#x20;             ExecutablePath,

&#x20;             CommandLine

```



\---



\# Suspicious PowerShell Indicators



Potentially interesting command-line indicators include:



```text

\-EncodedCommand

\-ExecutionPolicy Bypass

\-WindowStyle Hidden

Invoke-WebRequest

Invoke-RestMethod

DownloadString

FromBase64String

IEX

```



These commands can have legitimate administrative uses.



They should be treated as \*\*investigation indicators\*\*, not automatic proof of compromise.



\---



\# Search Process Command Lines



Example:



```powershell

Get-CimInstance Win32\_Process |

Where-Object {

&#x20;   $\_.CommandLine -match

&#x20;   "EncodedCommand|ExecutionPolicy Bypass|WindowStyle Hidden|Invoke-WebRequest|DownloadString|FromBase64String"

} |

Select-Object Name,

&#x20;             ProcessId,

&#x20;             ParentProcessId,

&#x20;             CommandLine

```



\---



\# Parent-Child Process Investigation



Parent processes can provide important context.



Display relationships:



```powershell

Get-CimInstance Win32\_Process |

Select-Object Name,

&#x20;             ProcessId,

&#x20;             ParentProcessId,

&#x20;             CommandLine

```



Example investigation:



```text

winword.exe

&#x20;   ↓

powershell.exe

&#x20;   ↓

Network Connection

```



may deserve more investigation than:



```text

explorer.exe

&#x20;   ↓

powershell.exe

```



Context is always required.



\---



\# Find the Parent of a Process



Suppose the suspicious PID is:



```text

4321

```



Retrieve the process:



```powershell

$Process = Get-CimInstance Win32\_Process |

Where-Object ProcessId -eq 4321

```



Display:



```powershell

$Process

```



Then find its parent:



```powershell

Get-CimInstance Win32\_Process |

Where-Object ProcessId -eq $Process.ParentProcessId |

Select-Object Name,

&#x20;             ProcessId,

&#x20;             ParentProcessId,

&#x20;             CommandLine

```



\---



\# Process Executable Path



Check executable locations:



```powershell

Get-CimInstance Win32\_Process |

Select-Object Name,

&#x20;             ProcessId,

&#x20;             ExecutablePath

```



Interesting locations may include:



```text

C:\\Users\\<USER>\\AppData\\

C:\\Users\\<USER>\\Downloads\\

C:\\Windows\\Temp\\

C:\\Temp\\

C:\\ProgramData\\

```



Files in these locations are not automatically malicious, but execution from unusual paths may warrant investigation.



\---



\# Network Connections



Display established TCP connections:



```powershell

Get-NetTCPConnection |

Where-Object State -eq "Established"

```



Useful properties:



```powershell

Get-NetTCPConnection |

Where-Object State -eq "Established" |

Select-Object LocalAddress,

&#x20;             LocalPort,

&#x20;             RemoteAddress,

&#x20;             RemotePort,

&#x20;             OwningProcess

```



\---



\# Correlate Connection with Process



```powershell

Get-NetTCPConnection |

Where-Object State -eq "Established" |

ForEach-Object {



&#x20;   $Process = Get-Process `

&#x20;       -Id $\_.OwningProcess `

&#x20;       -ErrorAction SilentlyContinue



&#x20;   \[PSCustomObject]@{

&#x20;       LocalAddress  = $\_.LocalAddress

&#x20;       LocalPort     = $\_.LocalPort

&#x20;       RemoteAddress = $\_.RemoteAddress

&#x20;       RemotePort    = $\_.RemotePort

&#x20;       PID           = $\_.OwningProcess

&#x20;       Process       = $Process.ProcessName

&#x20;   }

}

```



This can help answer:



```text

Which process owns this connection?

```



\---



\# Investigate a Specific Remote IP



```powershell

Get-NetTCPConnection |

Where-Object RemoteAddress -eq "<REMOTE-IP>"

```



Then identify the process:



```powershell

Get-Process -Id <PID>

```



\---



\# Listening Ports



```powershell

Get-NetTCPConnection -State Listen |

Select-Object LocalAddress,

&#x20;             LocalPort,

&#x20;             OwningProcess

```



Unexpected listening services may warrant investigation.



\---



\# UDP Endpoints



```powershell

Get-NetUDPEndpoint |

Select-Object LocalAddress,

&#x20;             LocalPort,

&#x20;             OwningProcess

```



\---



\# File Investigation



Once a suspicious process or command identifies a file, inspect it.



Example:



```powershell

Get-Item "C:\\Path\\SuspiciousFile.exe"

```



Detailed properties:



```powershell

Get-Item "C:\\Path\\SuspiciousFile.exe" |

Select-Object Name,

&#x20;             FullName,

&#x20;             Length,

&#x20;             CreationTime,

&#x20;             LastWriteTime

```



\---



\# Calculate File Hash



SHA256:



```powershell

Get-FileHash `

&#x20;   "C:\\Path\\SuspiciousFile.exe" `

&#x20;   -Algorithm SHA256

```



The hash can then be correlated with:



```text

Defender XDR

SIEM telemetry

Threat intelligence

Known-good software inventory

```



Do not upload sensitive internal files to public analysis services without authorisation.



\---



\# Search for Recently Modified Files



Example:



```powershell

Get-ChildItem C:\\Temp -File -Recurse `

&#x20;   -ErrorAction SilentlyContinue |

Where-Object {

&#x20;   $\_.LastWriteTime -gt (Get-Date).AddDays(-1)

} |

Sort-Object LastWriteTime -Descending |

Select-Object FullName,

&#x20;             Length,

&#x20;             CreationTime,

&#x20;             LastWriteTime

```



Narrow searches to relevant directories whenever possible.



\---



\# Search for Scripts



PowerShell scripts:



```powershell

Get-ChildItem C:\\Users -Filter "\*.ps1" -Recurse `

&#x20;   -ErrorAction SilentlyContinue

```



Other potentially relevant script types include:



```text

.ps1

.bat

.cmd

.vbs

.js

```



The presence of a script is not itself evidence of malicious activity.



\---



\# Authenticode Signature



For a PowerShell script or signed executable:



```powershell

Get-AuthenticodeSignature "C:\\Path\\File.ps1"

```



Useful properties include:



```text

Status

SignerCertificate

Path

```



An unsigned file is not automatically malicious, and a signed file is not automatically safe.



\---



\# Scheduled Tasks



Scheduled tasks are a common legitimate administration mechanism and can also provide persistence.



List:



```powershell

Get-ScheduledTask

```



Useful view:



```powershell

Get-ScheduledTask |

Select-Object TaskName,

&#x20;             TaskPath,

&#x20;             State

```



\---



\# Inspect Scheduled Task Actions



```powershell

Get-ScheduledTask |

ForEach-Object {



&#x20;   \[PSCustomObject]@{

&#x20;       TaskName = $\_.TaskName

&#x20;       TaskPath = $\_.TaskPath

&#x20;       State    = $\_.State

&#x20;       Actions  = ($\_.Actions.Execute -join ", ")

&#x20;       Arguments = ($\_.Actions.Arguments -join ", ")

&#x20;   }

}

```



Look for unexpected execution of:



```text

PowerShell

cmd.exe

Scripts

Temporary files

Unknown executables

```



\---



\# Inspect a Specific Task



```powershell

$Task = Get-ScheduledTask -TaskName "<TASK-NAME>"



$Task.Actions

$Task.Triggers

$Task.Principal

```



Questions to ask:



```text

What does it execute?

When does it run?

Which account runs it?

When was it created?

Is it expected?

```



\---



\# Registry Persistence



Common startup locations include:



```text

HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Run



HKLM:\\Software\\Microsoft\\Windows\\CurrentVersion\\Run

```



Check:



```powershell

Get-ItemProperty `

"HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"

```



and:



```powershell

Get-ItemProperty `

"HKLM:\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"

```



\---



\# RunOnce



Also inspect:



```powershell

Get-ItemProperty `

"HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\RunOnce" `

\-ErrorAction SilentlyContinue

```



and:



```powershell

Get-ItemProperty `

"HKLM:\\Software\\Microsoft\\Windows\\CurrentVersion\\RunOnce" `

\-ErrorAction SilentlyContinue

```



\---



\# Services



Services can provide persistence and privileged execution.



Display:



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



\# Investigate Service Paths



Look for services executing from unexpected locations.



```powershell

Get-CimInstance Win32\_Service |

Where-Object {

&#x20;   $\_.PathName -match "AppData|Temp|Users"

} |

Select-Object Name,

&#x20;             State,

&#x20;             StartMode,

&#x20;             StartName,

&#x20;             PathName

```



Such locations warrant investigation but do not automatically prove malicious activity.



\---



\# Local Accounts



```powershell

Get-LocalUser |

Select-Object Name,

&#x20;             Enabled,

&#x20;             LastLogon

```



Look for:



```text

Unexpected accounts

Recently created accounts

Unexpected enabled accounts

Unusual names

```



\---



\# Local Administrators



```powershell

Get-LocalGroupMember -Group "Administrators"

```



Unexpected membership is an important finding.



\---



\# Recently Created Local Accounts



`Get-LocalUser` does not expose every account-creation detail required for forensic analysis.



Windows Security events should also be reviewed.



For example, account creation may generate:



```text

Event ID 4720

```



when appropriate auditing is enabled.



\---



\# Event Logs



PowerShell can query Windows Event Logs using:



```powershell

Get-WinEvent

```



Recent System events:



```powershell

Get-WinEvent -LogName System -MaxEvents 50

```



Recent Security events:



```powershell

Get-WinEvent -LogName Security -MaxEvents 50

```



Administrative privileges may be required.



\---



\# Failed Logons



Windows Security Event ID:



```text

4625

```



Query:



```powershell

Get-WinEvent `

&#x20;   -FilterHashtable @{

&#x20;       LogName = "Security"

&#x20;       Id      = 4625

&#x20;   } `

&#x20;   -MaxEvents 50

```



\---



\# Successful Logons



Event ID:



```text

4624

```



Query:



```powershell

Get-WinEvent `

&#x20;   -FilterHashtable @{

&#x20;       LogName = "Security"

&#x20;       Id      = 4624

&#x20;   } `

&#x20;   -MaxEvents 50

```



\---



\# Process Creation



Windows Security Event ID:



```text

4688

```



may record process creation when the appropriate audit policy is enabled.



```powershell

Get-WinEvent `

&#x20;   -FilterHashtable @{

&#x20;       LogName = "Security"

&#x20;       Id      = 4688

&#x20;   } `

&#x20;   -MaxEvents 50

```



\---



\# PowerShell Operational Log



PowerShell activity may be recorded under:



```text

Microsoft-Windows-PowerShell/Operational

```



Query:



```powershell

Get-WinEvent `

&#x20;   -LogName "Microsoft-Windows-PowerShell/Operational" `

&#x20;   -MaxEvents 50

```



\---



\# Script Block Logging



When PowerShell Script Block Logging is enabled, Event ID:



```text

4104

```



can provide valuable visibility into executed PowerShell code.



Query:



```powershell

Get-WinEvent `

&#x20;   -FilterHashtable @{

&#x20;       LogName = "Microsoft-Windows-PowerShell/Operational"

&#x20;       Id      = 4104

&#x20;   } `

&#x20;   -MaxEvents 50

```



Logging availability depends on the system's auditing and PowerShell configuration.



\---



\# Search Event Messages



Example:



```powershell

Get-WinEvent `

&#x20;   -LogName "Microsoft-Windows-PowerShell/Operational" `

&#x20;   -MaxEvents 500 |

Where-Object {

&#x20;   $\_.Message -match "EncodedCommand|DownloadString|Invoke-WebRequest"

}

```



This is useful for initial triage but should not replace centralised telemetry.



\---



\# Microsoft Defender Status



Check Defender:



```powershell

Get-MpComputerStatus

```



Useful properties:



```powershell

Get-MpComputerStatus |

Select-Object AntivirusEnabled,

&#x20;             RealTimeProtectionEnabled,

&#x20;             BehaviorMonitorEnabled,

&#x20;             AntivirusSignatureVersion,

&#x20;             AntivirusSignatureLastUpdated

```



\---



\# Defender Detections



```powershell

Get-MpThreatDetection

```



This can provide information about locally recorded Microsoft Defender Antivirus detections.



\---



\# Defender Preferences



```powershell

Get-MpPreference

```



Security-relevant settings may include:



```text

Exclusions

Real-time monitoring

Cloud protection

Controlled folder access

Attack Surface Reduction

```



\---



\# Check Defender Exclusions



```powershell

Get-MpPreference |

Select-Object ExclusionPath,

&#x20;             ExclusionProcess,

&#x20;             ExclusionExtension

```



Unexpected exclusions should be investigated.



\---



\# Why Exclusions Matter



An exclusion can reduce security visibility for a location or process.



Conceptually:



```text

Security Exclusion

&#x20;     ↓

Reduced Inspection

&#x20;     ↓

Potential Blind Spot

```



Legitimate exclusions should be documented and justified.



\---



\# Export Investigation Results



Create a directory:



```powershell

New-Item `

&#x20;   -ItemType Directory `

&#x20;   -Path C:\\Temp\\Investigation `

&#x20;   -Force

```



Export processes:



```powershell

Get-CimInstance Win32\_Process |

Select-Object Name,

&#x20;             ProcessId,

&#x20;             ParentProcessId,

&#x20;             ExecutablePath,

&#x20;             CommandLine |

Export-Csv `

&#x20;   C:\\Temp\\Investigation\\processes.csv `

&#x20;   -NoTypeInformation

```



Export connections:



```powershell

Get-NetTCPConnection |

Export-Csv `

&#x20;   C:\\Temp\\Investigation\\network-connections.csv `

&#x20;   -NoTypeInformation

```



Export services:



```powershell

Get-CimInstance Win32\_Service |

Export-Csv `

&#x20;   C:\\Temp\\Investigation\\services.csv `

&#x20;   -NoTypeInformation

```



Handle investigation output securely because it may contain sensitive system information.



\---



\# Build a Basic Timeline



Useful timestamps may come from:



```text

File creation

File modification

Process execution

Logon

Network connection

Scheduled task

Registry modification

Defender alert

```



Conceptually:



```text

10:31 Logon

10:33 PowerShell

10:34 File Created

10:35 Scheduled Task

10:36 External Connection

10:38 Defender Alert

```



A timeline makes relationships between events easier to understand.



\---



\# Local PowerShell vs Defender XDR



Local PowerShell shows primarily the system's \*\*current state\*\* and locally retained logs.



Defender XDR provides historical endpoint telemetry.



For example:



```text

Local PowerShell

&#x20;     ↓

What is happening now?



Defender XDR

&#x20;     ↓

What happened earlier?

```



Both are useful.



\---



\# Defender XDR – PowerShell Hunting



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine,

&#x20;   FileName,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



\---



\# Hunting for Interesting PowerShell Commands



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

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

| order by Timestamp desc

```



These indicators should be investigated in context to avoid unnecessary false positives.



\---



\# Known Legitimate Activity



Security detections often require tuning.



For example, a legitimate management agent may launch PowerShell.



Before excluding activity, validate:



```text

Executable path

Digital signature

Parent process

Command line

Frequency

Affected systems

Expected management function

```



Avoid exclusions based only on a process name.



\---



\# Network Hunting in Defender XDR



```kusto

DeviceNetworkEvents

| where Timestamp > ago(24h)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine,

&#x20;   LocalIP,

&#x20;   LocalPort,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   Protocol,

&#x20;   ActionType

| order by Timestamp desc

```



This can reveal network activity that is no longer visible through `Get-NetTCPConnection`.



\---



\# File Hunting



```kusto

DeviceFileEvents

| where Timestamp > ago(24h)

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



\# Registry Hunting



```kusto

DeviceRegistryEvents

| where Timestamp > ago(24h)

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



\---



\# Logon Hunting



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   ActionType,

&#x20;   LogonType,

&#x20;   RemoteIP

| order by Timestamp desc

```



\---



\# Correlation Workflow



A useful workflow is:



```text

Defender Alert

&#x20;     ↓

Identify Device

&#x20;     ↓

Identify User

&#x20;     ↓

Identify Process

&#x20;     ↓

Check Parent Process

&#x20;     ↓

Review Command Line

&#x20;     ↓

Check Network Activity

&#x20;     ↓

Check File Activity

&#x20;     ↓

Check Registry

&#x20;     ↓

Check Logons

&#x20;     ↓

Build Timeline

&#x20;     ↓

Determine Scope

```



\---



\# Example Investigation Scenario



Suppose Defender reports suspicious PowerShell activity.



Start locally:



```powershell

Get-CimInstance Win32\_Process |

Where-Object {

&#x20;   $\_.Name -in @("powershell.exe","pwsh.exe")

} |

Select-Object ProcessId,

&#x20;             ParentProcessId,

&#x20;             ExecutablePath,

&#x20;             CommandLine

```



Then inspect connections:



```powershell

Get-NetTCPConnection |

Where-Object State -eq "Established"

```



Check persistence:



```powershell

Get-ScheduledTask

```



Check Defender:



```powershell

Get-MpComputerStatus

```



Then use Defender XDR to reconstruct historical activity.



\---



\# Questions to Answer



A good investigation should attempt to answer:



```text

What happened?

When did it happen?

Which device was affected?

Which account was involved?

Which process started the activity?

What was the parent process?

What command was executed?

Were files created?

Was persistence established?

Was there external communication?

Did the activity spread?

Was security protection modified?

Is the activity legitimate?

```



\---



\# Evidence Handling



Investigation data may contain:



```text

Usernames

Internal hostnames

IP addresses

File paths

Command lines

Security events

Hashes

Potential credentials

```



Store investigation evidence securely.



Do not upload unredacted evidence to a public GitHub repository.



\---



\# GitHub Documentation



For public portfolio documentation, use:



```text

Sanitised screenshots

Redacted usernames

Placeholder IP addresses where appropriate

Synthetic examples

Hashes from safe test files

Lab-only data

```



Never publish:



```text

Passwords

Tokens

Private keys

Sensitive credentials

Live secrets

```



\---



\# Investigation Checklist



```text

\[ ] Investigation time recorded

\[ ] Device identified

\[ ] User identified

\[ ] Processes reviewed

\[ ] Command lines reviewed

\[ ] Parent processes identified

\[ ] Network connections reviewed

\[ ] Listening ports reviewed

\[ ] Relevant files identified

\[ ] File hashes calculated

\[ ] Scheduled tasks reviewed

\[ ] Registry persistence reviewed

\[ ] Services reviewed

\[ ] Local accounts reviewed

\[ ] Administrators reviewed

\[ ] Event logs reviewed

\[ ] Defender status checked

\[ ] Defender exclusions reviewed

\[ ] Defender XDR telemetry reviewed

\[ ] Timeline created

\[ ] Scope determined

\[ ] Findings documented

```



\---



\# Useful PowerShell Commands



```powershell

Get-Process

Get-CimInstance Win32\_Process

Get-NetTCPConnection

Get-NetUDPEndpoint

Get-FileHash

Get-AuthenticodeSignature

Get-ScheduledTask

Get-CimInstance Win32\_Service

Get-LocalUser

Get-LocalGroupMember

Get-WinEvent

Get-MpComputerStatus

Get-MpThreatDetection

Get-MpPreference

```



\---



\# Lessons Learned



\- Process names alone rarely provide enough context for an investigation.

\- Command lines and parent-child process relationships can significantly improve process analysis.

\- Active network connections should be correlated with their owning processes.

\- Scheduled tasks, services, and registry startup locations are important persistence locations.

\- File hashes provide a useful identifier for correlating suspicious files across security tools.

\- PowerShell activity containing encoded or hidden execution options deserves investigation but is not automatically malicious.

\- Defender exclusions should be reviewed because they can create security blind spots.

\- Local PowerShell provides current-state visibility while Defender XDR provides historical endpoint telemetry.

\- Security findings become stronger when process, network, file, registry, authentication, and SIEM evidence are correlated.

\- Investigation should normally precede remediation so that useful evidence is not unnecessarily destroyed.

