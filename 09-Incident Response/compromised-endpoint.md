\# Compromised Endpoint Investigation



\## Overview



A suspected endpoint compromise requires a structured investigation to determine what happened, how the attacker gained access, what actions were performed, whether persistence or lateral movement occurred, and what containment and remediation actions are required.



A compromised endpoint investigation should answer:



```text

How did access occur?

Which account was involved?

What executed?

What files were created?

Which systems were contacted?

Was persistence established?

Were credentials targeted?

Was security tooling modified?

Was lateral movement attempted?

Was data accessed or exfiltrated?

Are other devices affected?

```



The investigation workflow is:



```text

Initial Alert

     ↓

Establish Scope

     ↓

Identify Initial Access

     ↓

Authentication Analysis

     ↓

Process Investigation

     ↓

PowerShell / Command Analysis

     ↓

File Investigation

     ↓

Network / C2 Investigation

     ↓

Persistence Investigation

     ↓

Privilege / Credential Activity

     ↓

Lateral Movement

     ↓

Security Control Changes

     ↓

Environment-Wide Scoping

     ↓

Containment

     ↓

Eradication

     ↓

Recovery

     ↓

Lessons Learned

```



\---



\# 1. Start with the Alert



Record the initial evidence.



```text

Incident:

Alert:

Severity:

Detection Source:

Timestamp:

Device:

User:

Process:

File:

Hash:

IP Address:

Domain:

MITRE Technique:

```



Do not immediately begin remediation unless active risk requires urgent containment.



First understand what happened and preserve useful evidence where practical.



\---



\# 2. Establish the Investigation Window



Start with activity surrounding the alert.



Example:



```text

Alert Time: 14:30 UTC



Initial Window:



13:30 ───────── 14:30 ───────── 15:30

                  ↑

                Alert

```



Expand the window when evidence indicates earlier activity.



Possible investigation periods:



```text

1 hour

6 hours

24 hours

7 days

30 days

```



The first alert may occur long after initial compromise.



\---



\# 3. Identify the Endpoint



Determine:



```text

Hostname

Operating system

IP address

Network segment

Device role

Logged-on users

Risk level

Exposure level

Criticality

Defender onboarding status

Recent alerts

```



Device role matters.



A compromise involving:



```text

Domain Controller

Management server

Administrator workstation

Database server

```



may require immediate escalation.



\---



\# 4. Review Defender XDR



For an onboarded endpoint, begin with:



```text

Incident

   ↓

Alert

   ↓

Device

   ↓

Timeline

   ↓

Process Tree

   ↓

Advanced Hunting

```



Review:



```text

Related alerts

Device timeline

Process tree

Logged-on users

File information

Network activity

Automated investigation results

```



\---



\# 5. Identify Initial Access



Attempt to determine how access was obtained.



Possible initial-access methods include:



```text

Compromised credentials

RDP

Phishing

Malicious attachment

Exploited vulnerability

Remote-management software

Exposed service

Downloaded payload

Malicious script

```



Do not assume the first suspicious process represents initial access.



Work backwards from the alert.



\---



\# 6. Authentication Investigation



Review authentication activity before the suspicious execution.



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

    Timestamp,

    DeviceName,

    AccountName,

    ActionType,

    LogonType,

    RemoteIP

| order by Timestamp asc

```



Look for:



```text

Repeated failures

Unexpected successful login

RemoteInteractive logon

New source IP

Privileged account use

Unusual account

```



\---



\# Failed Logons



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where ActionType == "LogonFailed"

| project

    Timestamp,

    AccountName,

    RemoteIP,

    LogonType

| order by Timestamp asc

```



\---



\# Successful Logons



Where the environment records the value as `LogonSuccess`:



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where ActionType == "LogonSuccess"

| project

    Timestamp,

    AccountName,

    RemoteIP,

    LogonType

| order by Timestamp asc

```



If results are unexpected, inspect available values:



```kusto

DeviceLogonEvents

| where Timestamp > ago(24h)

| summarize Count = count() by ActionType

```



\---



\# Windows Authentication Events



Important Windows Event IDs include:



```text

4624 – Successful logon

4625 – Failed logon

4648 – Explicit credentials

4672 – Special privileges

4740 – Account lockout

```



Local query:



```powershell

Get-WinEvent `

    -FilterHashtable @{

        LogName   = "Security"

        Id        = 4624,4625,4648,4672

        StartTime = (Get-Date).AddDays(-1)

    } |

Select-Object TimeCreated,

              Id,

              Message

```



\---



\# 7. Investigate Process Activity



Process execution is central to endpoint investigations.



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

    Timestamp,

    AccountName,

    FileName,

    FolderPath,

    ProcessCommandLine,

    InitiatingProcessFileName,

    InitiatingProcessCommandLine,

    SHA256

| order by Timestamp asc

```



\---



\# Process Questions



For each suspicious process determine:



```text

What executed?

Who executed it?

Where was it located?

What was its command line?

What launched it?

What did it launch?

Is the file signed?

What is its hash?

```



\---



\# Process Tree



Build relationships such as:



```text

Initial Process

      ↓

PowerShell

      ↓

Downloaded File

      ↓

Payload

      ↓

Persistence

```



or:



```text

Remote Login

      ↓

explorer.exe

      ↓

cmd.exe

      ↓

powershell.exe

```



Process relationships provide more context than individual process names.



\---



\# Suspicious Parent-Child Relationships



Examples requiring investigation may include:



```text

Office Application

      ↓

PowerShell

```



```text

Browser

   ↓

Downloaded Executable

```



```text

PowerShell

    ↓

Scheduled Task Utility

```



```text

Unexpected Process

       ↓

cmd.exe

       ↓

Discovery Commands

```



These are investigation indicators rather than proof of compromise.



\---



\# 8. Command-Line Analysis



Review command lines for:



```text

URLs

IP addresses

File paths

Encoded commands

Hidden execution

Downloads

Credential references

Registry modification

Scheduled task creation

Defender changes

Discovery commands

```



Possible indicators include:



```text

\-EncodedCommand

\-ExecutionPolicy Bypass

\-WindowStyle Hidden

Invoke-WebRequest

DownloadString

FromBase64String

IEX

```



Interpret them in context.



\---



\# 9. Investigate PowerShell



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| project

    Timestamp,

    AccountName,

    FileName,

    ProcessCommandLine,

    InitiatingProcessFileName,

    InitiatingProcessCommandLine

| order by Timestamp asc

```



If encoded content exists, decode and inspect it safely without executing unknown content.



\---



\# PowerShell Script Block Logging



Where enabled:



```powershell

Get-WinEvent `

    -FilterHashtable @{

        LogName   = "Microsoft-Windows-PowerShell/Operational"

        Id        = 4104

        StartTime = (Get-Date).AddDays(-1)

    }

```



Script Block Logging may reveal commands that are not obvious from the initial process command line.



\---



\# 10. Look for Discovery Activity



After gaining access, attackers commonly attempt to understand the system and network.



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

tasklist

```



Hunt:



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where ProcessCommandLine has\_any (

    "whoami",

    "hostname",

    "ipconfig",

    "arp -a",

    "net user",

    "net localgroup",

    "systeminfo",

    "route print",

    "tasklist"

)

| project

    Timestamp,

    AccountName,

    FileName,

    ProcessCommandLine,

    InitiatingProcessFileName

| order by Timestamp asc

```



These commands are also widely used by administrators.



Correlate them with surrounding activity.



\---



\# 11. File Investigation



Review file creation and modification.



```kusto

DeviceFileEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

    Timestamp,

    ActionType,

    FileName,

    FolderPath,

    SHA256,

    InitiatingProcessFileName,

    InitiatingProcessCommandLine

| order by Timestamp asc

```



\---



\# File Questions



Determine:



```text

Who created the file?

Which process created it?

Where was it written?

Was it executed?

What is the hash?

Was it digitally signed?

Did Defender detect it?

Was it deleted?

Does it exist elsewhere?

```



\---



\# Suspicious Staging Locations



Files created in writable locations may require investigation, including:



```text

C:\\Temp

C:\\ProgramData

User profile directories

Downloads

AppData

Temporary directories

```



Files in these locations are not automatically malicious.



\---



\# Calculate SHA256



```powershell

Get-FileHash `

    "C:\\Path\\File.exe" `

    -Algorithm SHA256

```



\---



\# Scope a Hash



```kusto

DeviceFileEvents

| where Timestamp > ago(30d)

| where SHA256 == "<SHA256>"

| project

    Timestamp,

    DeviceName,

    ActionType,

    FileName,

    FolderPath

| order by Timestamp asc

```



\---



\# 12. Network Investigation



Review endpoint network activity.



```kusto

DeviceNetworkEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| project

    Timestamp,

    InitiatingProcessFileName,

    InitiatingProcessCommandLine,

    LocalIP,

    LocalPort,

    RemoteIP,

    RemotePort,

    RemoteUrl,

    Protocol,

    ActionType

| order by Timestamp asc

```



\---



\# Network Questions



Ask:



```text

Which process made the connection?

Where did it connect?

Was the destination internal or external?

Which port was used?

Was the connection successful?

How frequently did communication occur?

Was the same destination contacted by other devices?

```



\---



\# Command and Control



Potential Command-and-Control behaviour may include:



```text

Repeated connections

Regular beacon intervals

Unusual destinations

Unexpected process making network connections

Rare external IPs

Suspicious domains

```



No single characteristic automatically proves C2.



\---



\# Process-Specific Network Activity



```kusto

DeviceNetworkEvents

| where Timestamp > ago(24h)

| where DeviceName =\~ "<DEVICE>"

| where InitiatingProcessFileName =\~ "<PROCESS>"

| project

    Timestamp,

    InitiatingProcessCommandLine,

    RemoteIP,

    RemotePort,

    RemoteUrl,

    Protocol,

    ActionType

| order by Timestamp asc

```



\---



\# Scope Remote IP



```kusto

DeviceNetworkEvents

| where Timestamp > ago(7d)

| where RemoteIP == "<REMOTE-IP>"

| summarize

    FirstSeen = min(Timestamp),

    LastSeen = max(Timestamp),

    Connections = count()

    by DeviceName,

       InitiatingProcessFileName

| order by Connections desc

```



\---



\# Scope Domain



```kusto

DeviceNetworkEvents

| where Timestamp > ago(7d)

| where RemoteUrl has "<DOMAIN>"

| project

    Timestamp,

    DeviceName,

    InitiatingProcessFileName,

    RemoteIP,

    RemoteUrl,

    ActionType

| order by Timestamp asc

```



\---



\# 13. Correlate Firewall Logs



Where firewall logs are available, compare endpoint telemetry with:



```text

Source IP

Destination IP

Destination port

Protocol

Action

Timestamp

```



Conceptually:



```text

Suspicious Process

       ↓

DeviceNetworkEvents

       ↓

Remote IP

       ↓

Firewall Logs

       ↓

Independent Network Evidence

```



\---



\# 14. Persistence Investigation



Attackers may attempt to maintain access after reboot or logout.



Review:



```text

Scheduled tasks

Services

Registry Run keys

Startup folders

New accounts

Remote-access software

Modified scripts

```



\---



\# Registry Persistence



```kusto

DeviceRegistryEvents

| where Timestamp > ago(7d)

| where DeviceName =\~ "<DEVICE>"

| where RegistryKey has\_any (

    @"\\CurrentVersion\\Run",

    @"\\CurrentVersion\\RunOnce"

)

| project

    Timestamp,

    ActionType,

    RegistryKey,

    RegistryValueName,

    RegistryValueData,

    InitiatingProcessFileName,

    InitiatingProcessCommandLine

| order by Timestamp asc

```



\---



\# Scheduled Tasks



```powershell

Get-ScheduledTask |

ForEach-Object {



    \[PSCustomObject]@{

        TaskName   = $\_.TaskName

        TaskPath   = $\_.TaskPath

        State      = $\_.State

        Executable = ($\_.Actions.Execute -join ", ")

        Arguments  = ($\_.Actions.Arguments -join ", ")

    }

}

```



Look for unexpected:



```text

Task names

Executables

Scripts

Arguments

User accounts

Triggers

```



\---



\# Services



```powershell

Get-CimInstance Win32\_Service |

Select-Object Name,

              DisplayName,

              State,

              StartMode,

              StartName,

              PathName

```



Investigate services running unexpected executables or operating from unusual paths.



\---



\# Startup Locations



Example:



```powershell

Get-ItemProperty `

"HKLM:\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"

```



and:



```powershell

Get-ItemProperty `

"HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"

```



\---



\# 15. Account Persistence



Attackers may create new accounts or modify group membership.



Useful Event IDs:



```text

4720 – User created

4722 – User enabled

4725 – User disabled

4726 – User deleted

4732 – Member added to local group

4733 – Member removed from local group

```



\---



\# Local Users



```powershell

Get-LocalUser

```



\---



\# Local Administrators



```powershell

Get-LocalGroupMember `

    -Group "Administrators"

```



Investigate unexpected accounts or group membership.



\---



\# 16. Privilege Escalation



Determine whether the attacker obtained elevated privileges.



Review:



```text

Administrator membership

Privileged logons

Service creation

Scheduled tasks running as SYSTEM

UAC-related activity

Unexpected privileged processes

```



Windows Event ID:



```text

4672

```



indicates special privileges assigned to a new logon.



This event is common for legitimate privileged accounts and requires context.



\---



\# 17. Credential Access



If compromise is confirmed, determine whether credentials may have been targeted.



Potential indicators can include:



```text

Access to LSASS

Credential-dumping alerts

Suspicious access to credential stores

Unexpected privileged processes

Defender credential-theft alerts

```



Credential-access activity should generally increase incident severity.



Do not attempt to reproduce credential-dumping activity on production systems.



\---



\# Credential Response



If credential theft is confirmed or strongly suspected, consider:



```text

Password resets

Session revocation

Privileged-account review

MFA review

Service-account credential rotation

Additional account monitoring

```



Follow organisational procedures for credential rotation.



\---



\# 18. Lateral Movement



Determine whether the compromised endpoint was used to access other systems.



Potential evidence includes:



```text

RemoteInteractive logons

Network logons

RDP

SMB

Remote services

PowerShell remoting

New authentication from the compromised endpoint

```



\---



\# Scope Account Across Devices



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where AccountName =\~ "<USER>"

| summarize

    FirstSeen = min(Timestamp),

    LastSeen = max(Timestamp),

    Events = count()

    by DeviceName,

       RemoteIP,

       LogonType

| order by FirstSeen asc

```



\---



\# Scope Source IP Across Devices



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where RemoteIP == "<SOURCE-IP>"

| summarize

    Attempts = count(),

    Accounts = dcount(AccountName)

    by DeviceName

| order by Attempts desc

```



\---



\# Remote Desktop



Logon Type:



```text

10

```



commonly corresponds to RemoteInteractive authentication.



If unexpected RemoteInteractive logons appear after compromise, investigate potential lateral movement.



\---



\# 19. Security-Control Modification



Attackers may attempt to reduce visibility or protection.



Review:



```text

Defender exclusions

Real-time protection

Tamper Protection

Firewall rules

Audit policy

Security services

Event logs

```



\---



\# Defender Status



```powershell

Get-MpComputerStatus

```



\---



\# Defender Exclusions



```powershell

Get-MpPreference |

Select-Object ExclusionPath,

              ExclusionProcess,

              ExclusionExtension

```



\---



\# Hunt Defender Registry Changes



```kusto

DeviceRegistryEvents

| where Timestamp > ago(7d)

| where DeviceName =\~ "<DEVICE>"

| where RegistryKey has "Windows Defender"

| project

    Timestamp,

    ActionType,

    RegistryKey,

    RegistryValueName,

    RegistryValueData,

    InitiatingProcessFileName,

    InitiatingProcessCommandLine

| order by Timestamp asc

```



\---



\# Firewall Review



```powershell

Get-NetFirewallProfile

```



Review enabled firewall rules where required:



```powershell

Get-NetFirewallRule |

Where-Object Enabled -eq "True"

```



Unexpected changes should be correlated with process and account activity.



\---



\# 20. Evidence Destruction



Attackers may attempt to remove evidence.



Potential indicators include:



```text

Event log clearing

File deletion

History deletion

Temporary-file cleanup

Security logging changes

```



If evidence destruction is suspected, check centralised telemetry because local logs may no longer contain the original activity.



\---



\# Centralised Logging Advantage



Even when local evidence has been altered:



```text

Endpoint

   X

Local Log Deleted

   │

   ▼

Centralised Telemetry

   │

   ├── Defender XDR

   └── Microsoft Sentinel

```



may retain useful historical evidence depending on collection and retention.



\---



\# 21. Investigate Possible Data Staging



Before exfiltration, attackers may collect data into a staging location.



Look for:



```text

Unexpected archives

Large ZIP files

Temporary staging directories

Bulk file access

Copy operations

Compression utilities

```



Examples of legitimate tools that may also be involved include:



```text

tar

Compress-Archive

7-Zip

Other archiving software

```



Do not classify compression alone as malicious.



\---



\# 22. Investigate Possible Exfiltration



Potential evidence may include:



```text

Large outbound transfers

Unexpected cloud destinations

Unknown external IPs

Archive creation followed by network activity

Unusual browser uploads

Command-line transfer tools

```



Confirming exfiltration often requires correlation across multiple telemetry sources.



\---



\# 23. Build the Incident Timeline



Combine all evidence chronologically.



Example:



```text

09:12 Failed remote login

09:13 Failed remote login

09:15 Successful RemoteInteractive login

09:17 whoami executed

09:18 ipconfig executed

09:20 PowerShell launched

09:21 External connection established

09:23 Payload written to disk

09:24 Payload executed

09:26 Scheduled task created

09:31 Credential-access alert

09:35 Remote login to second device

09:42 Archive created

09:45 Outbound connection

09:48 Defender alert

```



This reveals the incident much more clearly than reviewing each telemetry source independently.



\---



\# 24. Map Activity to Attack Stages



Example:



```text

Initial Access

    ↓

Successful Remote Login



Execution

    ↓

PowerShell



Discovery

    ↓

whoami / ipconfig



Command and Control

    ↓

External Connection



Persistence

    ↓

Scheduled Task



Credential Access

    ↓

Credential Theft Activity



Lateral Movement

    ↓

Remote Login to Another Device



Collection

    ↓

Archive Creation



Exfiltration

    ↓

Outbound Transfer

```



\---



\# 25. MITRE ATT\&CK Mapping



Where useful, findings can be mapped to ATT\&CK tactics such as:



```text

Initial Access

Execution

Persistence

Privilege Escalation

Defense Evasion

Credential Access

Discovery

Lateral Movement

Collection

Command and Control

Exfiltration

```



ATT\&CK mapping should describe observed behaviour rather than be added simply for decoration.



\---



\# 26. Determine Scope



Before closing the investigation, determine:



```text

How many devices?

How many accounts?

How many malicious files?

How many destinations?

How many persistence mechanisms?

Was lateral movement successful?

Were privileged accounts involved?

Was sensitive data affected?

```



\---



\# Scope by Process



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where ProcessCommandLine has "<SEARCH-TERM>"

| project

    Timestamp,

    DeviceName,

    AccountName,

    FileName,

    ProcessCommandLine

| order by Timestamp asc

```



\---



\# Scope by File Hash



```kusto

DeviceFileEvents

| where Timestamp > ago(30d)

| where SHA256 == "<SHA256>"

| summarize

    FirstSeen = min(Timestamp),

    LastSeen = max(Timestamp)

    by DeviceName,

       FileName

```



\---



\# Scope by IP



```kusto

DeviceNetworkEvents

| where Timestamp > ago(7d)

| where RemoteIP == "<REMOTE-IP>"

| summarize

    Connections = count(),

    FirstSeen = min(Timestamp),

    LastSeen = max(Timestamp)

    by DeviceName

```



\---



\# Scope by Account



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where AccountName =\~ "<USER>"

| summarize

    Events = count(),

    FirstSeen = min(Timestamp),

    LastSeen = max(Timestamp)

    by DeviceName,

       RemoteIP,

       ActionType

```



\---



\# 27. Decide Whether Immediate Containment Is Required



Containment urgency increases when there is evidence of:



```text

Active attacker

Command and control

Credential theft

Lateral movement

Persistence

Security-control tampering

Privileged-account compromise

Data exfiltration

Multiple affected systems

```



\---



\# 28. Device Containment



Microsoft Defender for Endpoint can isolate supported endpoints.



Conceptually:



```text

Compromised Device

       X

       │

       ▼

Corporate Network

```



Isolation can reduce:



```text

Command and control

Lateral movement

Remote access

Data transfer

```



Consider business impact, especially for servers and critical infrastructure.



\---



\# 29. Account Containment



Potential actions include:



```text

Disable compromised account

Reset password

Revoke sessions

Review MFA methods

Remove unauthorised privileges

Rotate exposed credentials

```



If credential theft is suspected, resetting only the initially compromised account may be insufficient.



\---



\# 30. Indicator Blocking



Depending on confidence and organisational policy, consider blocking:



```text

Malicious hashes

Domains

URLs

IP addresses

Certificates

```



Indicators can change, so blocking should not replace behavioural detection and remediation.



\---



\# 31. Preserve Evidence



Before removing artefacts where practical, preserve:



```text

Process tree

Command lines

Files

Hashes

Network destinations

Registry changes

Scheduled tasks

Services

Authentication records

Event logs

Screenshots

KQL results

Alert IDs

Incident IDs

```



\---



\# 32. Eradication



After containment, remove the threat.



Possible actions include:



```text

Remove malicious files

Remove scheduled tasks

Remove malicious services

Remove registry persistence

Delete unauthorised accounts

Remove unauthorised software

Restore Defender configuration

Patch vulnerabilities

Rotate compromised credentials

```



\---



\# Reimage Decision



In some cases, complete confidence in system integrity may not be possible.



Reimaging may be appropriate when:



```text

Deep persistence is suspected

System files were modified

Multiple unknown payloads executed

Privileged compromise occurred

Root cause cannot be fully determined

System integrity cannot be trusted

```



The decision should follow organisational procedures and business requirements.



\---



\# 33. Root Cause Analysis



Determine how the incident began.



Possible root causes include:



```text

Weak password

Exposed RDP

Phishing

Unpatched vulnerability

Stolen credentials

Misconfiguration

Excessive privileges

Malicious download

Compromised third-party software

```



Remediation without root-cause correction may allow recurrence.



\---



\# 34. Recovery



Before returning the endpoint to normal operation, verify:



```text

Threat removed

Persistence removed

Credentials rotated

Security controls restored

Patches applied

Defender healthy

Firewall enabled

No suspicious processes

No suspicious network activity

No additional alerts

```



\---



\# Defender Health



```powershell

Get-MpComputerStatus |

Select-Object AntivirusEnabled,

              RealTimeProtectionEnabled,

              BehaviorMonitorEnabled,

              IsTamperProtected,

              AntivirusSignatureVersion,

              AntivirusSignatureLastUpdated

```



\---



\# Update Security Intelligence



Where appropriate:



```powershell

Update-MpSignature

```



\---



\# Scan



Quick scan:



```powershell

Start-MpScan -ScanType QuickScan

```



A full scan may be appropriate depending on the incident and organisational procedure:



```powershell

Start-MpScan -ScanType FullScan

```



\---



\# 35. Increased Monitoring



After recovery, monitor for recurrence.



Watch for:



```text

Same IP

Same domain

Same hash

Same process command

Same account behaviour

Recreated persistence

Repeated authentication failures

Unexpected PowerShell

Security-control modification

```



\---



\# 36. Incident Classification



Possible classifications include:



```text

Confirmed Compromise

Attempted Compromise

Benign Positive

False Positive

Misconfiguration

Inconclusive

```



For confirmed compromise, document the attack chain and scope.



\---



\# Example Confirmed Compromise



```text

External IP

    ↓

Repeated Authentication Failures

    ↓

Successful Remote Login

    ↓

PowerShell Execution

    ↓

Payload Download

    ↓

External C2 Connection

    ↓

Scheduled Task Persistence

    ↓

Credential Access

    ↓

Lateral Movement

```



This combination provides much stronger evidence than any individual alert.



\---



\# 37. Incident Summary Template



```text

Incident:

<INCIDENT NAME>



Severity:

<SEVERITY>



Affected Device:

<DEVICE>



Affected Account:

<USER>



Detection Time:

<TIMESTAMP>



Investigation Window:

<START> – <END>



Initial Access:

<DETAILS>



Execution:

<DETAILS>



Persistence:

<DETAILS>



Privilege Escalation:

<DETAILS>



Credential Access:

<DETAILS>



Discovery:

<DETAILS>



Lateral Movement:

<DETAILS>



Command and Control:

<DETAILS>



Collection:

<DETAILS>



Exfiltration:

<DETAILS>



Affected Systems:

<SCOPE>



Indicators:

<IPS / DOMAINS / HASHES>



Containment:

<ACTIONS>



Eradication:

<ACTIONS>



Recovery:

<ACTIONS>



Root Cause:

<ROOT CAUSE>



Classification:

<CLASSIFICATION>



Recommendations:

<RECOMMENDATIONS>

```



\---



\# Example Analyst Conclusion



```text

The endpoint investigation identified suspicious authentication

activity followed by process execution inconsistent with normal

device behaviour.



Authentication, process, file, network, registry, and persistence

telemetry were correlated to reconstruct the sequence of events.



The investigation was expanded beyond the original alert to

determine whether the affected account, file hashes, network

destinations, and execution patterns appeared on additional

devices.



Containment decisions were based on the observed attack activity,

device criticality, account privilege, and environment-wide scope.



Remediation included removal of identified persistence,

restoration of security controls, credential remediation where

required, and validation of endpoint health before recovery.

```



\---



\# Compromised Endpoint Checklist



\## Initial Triage



```text

\[ ] Alert reviewed

\[ ] Device identified

\[ ] User identified

\[ ] Severity assessed

\[ ] Investigation window established

\[ ] Device criticality established

```



\## Initial Access



```text

\[ ] Authentication reviewed

\[ ] Failed logons reviewed

\[ ] Successful logons reviewed

\[ ] Source IP identified

\[ ] Remote access investigated

\[ ] Possible vulnerability considered

\[ ] Possible phishing/download vector considered

```



\## Execution



```text

\[ ] Process tree reviewed

\[ ] Parent processes reviewed

\[ ] Command lines reviewed

\[ ] PowerShell reviewed

\[ ] Script Block Logging reviewed where available

\[ ] Discovery commands reviewed

```



\## Files



```text

\[ ] File creation reviewed

\[ ] Suspicious files identified

\[ ] Hashes collected

\[ ] Hashes scoped across environment

\[ ] File execution confirmed where possible

```



\## Network



```text

\[ ] Network activity reviewed

\[ ] External destinations identified

\[ ] IPs scoped across environment

\[ ] Domains scoped

\[ ] Firewall logs correlated

\[ ] Possible C2 assessed

```



\## Persistence



```text

\[ ] Scheduled tasks reviewed

\[ ] Services reviewed

\[ ] Registry Run keys reviewed

\[ ] Startup locations reviewed

\[ ] New accounts reviewed

\[ ] Administrator membership reviewed

```



\## Security Controls



```text

\[ ] Defender status reviewed

\[ ] Defender exclusions reviewed

\[ ] Firewall configuration reviewed

\[ ] Tamper Protection reviewed

\[ ] Logging changes investigated

```



\## Impact



```text

\[ ] Credential access assessed

\[ ] Privilege escalation assessed

\[ ] Lateral movement assessed

\[ ] Data staging assessed

\[ ] Exfiltration assessed

```



\## Scope



```text

\[ ] Account scoped

\[ ] Hash scoped

\[ ] IP scoped

\[ ] Domain scoped

\[ ] Command scoped

\[ ] Other devices investigated

```



\## Response



```text

\[ ] Evidence preserved

\[ ] Device containment considered

\[ ] Account containment considered

\[ ] Indicators blocked where appropriate

\[ ] Persistence removed

\[ ] Malicious files removed

\[ ] Credentials rotated where required

\[ ] Root cause addressed

\[ ] Endpoint validated

\[ ] Increased monitoring applied

```



\---



\# Key Investigation Questions



```text

What was the first suspicious event?

How did the attacker gain access?

Which account was compromised?

Was the account privileged?

What executed first?

What was the parent process?

What command lines were used?

Were files downloaded?

Were payloads executed?

Was external communication established?

Was persistence created?

Were security controls modified?

Were credentials accessed?

Was another device accessed?

Was data staged?

Was data exfiltrated?

How many devices are affected?

What was the root cause?

Can the endpoint still be trusted?

```



\---



\# Investigation Principle



Do not investigate only the alert.



Investigate the \*\*attack story\*\*:



```text

Before

  ↓

Initial Access

  ↓

Execution

  ↓

Persistence

  ↓

Privilege

  ↓

Discovery

  ↓

Credential Access

  ↓

Lateral Movement

  ↓

Command \& Control

  ↓

Collection

  ↓

Exfiltration

  ↓

After

```



\---



\# Lessons Learned



\- A Defender alert may represent only one stage of a much larger compromise.

\- Work backwards from the alert to identify potential initial access.

\- Authentication telemetry can reveal whether suspicious execution followed remote access or credential compromise.

\- Process trees and command lines are critical for understanding execution.

\- File, registry, and scheduled-task activity can reveal payload staging and persistence.

\- Network telemetry can connect endpoint activity to external infrastructure.

\- Credential-access activity should increase the urgency and scope of an investigation.

\- Lateral movement must be investigated whenever a compromised account or endpoint could access additional systems.

\- Security-control modifications can indicate defence evasion.

\- Centralised telemetry can preserve evidence even when local artefacts have been removed.

\- Environment-wide scoping should use accounts, hashes, IPs, domains, files, and command patterns.

\- Containment should consider both security urgency and operational impact.

\- Eradication should remove the threat and address the original root cause.

\- Recovery requires validation rather than simply reconnecting the endpoint.

\- A strong endpoint investigation reconstructs the complete attack sequence instead of treating alerts as isolated events.

