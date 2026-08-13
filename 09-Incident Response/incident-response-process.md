\# Incident Response Process



\## Overview



Incident Response is the structured process used to identify, investigate, contain, eradicate, and recover from cybersecurity incidents.



The objective is not simply to remove a threat. A successful response should also determine:



\- What happened?

\- When did it happen?

\- How did it happen?

\- Which users and devices were affected?

\- What actions did the attacker perform?

\- Was persistence established?

\- Was data accessed or exfiltrated?

\- Has the threat been completely removed?

\- What controls can prevent recurrence?



A typical incident-response lifecycle can be represented as:



```text

Preparation

&#x20;   ↓

Detection \& Analysis

&#x20;   ↓

Containment

&#x20;   ↓

Eradication

&#x20;   ↓

Recovery

&#x20;   ↓

Post-Incident Activity

```



\---



\# Incident Response in the Lab



The security lab combines several technologies that can contribute evidence during an investigation.



```text

Endpoints

&#x20;  │

&#x20;  ├── Windows Servers

&#x20;  ├── Windows Clients

&#x20;  └── Microsoft Defender for Endpoint

&#x20;             │

&#x20;             ▼

&#x20;      Microsoft Defender XDR

&#x20;             │

&#x20;             ▼

&#x20;      Microsoft Sentinel

&#x20;             ▲

&#x20;             │

&#x20;       Log Analytics

&#x20;             ▲

&#x20;             │

&#x20;   ┌─────────┴─────────┐

&#x20;   │                   │

Azure / Windows      RHEL Syslog

Telemetry                ▲

&#x20;                        │

&#x20;                     pfSense

```



This allows incidents to be investigated across:



```text

Endpoint telemetry

Authentication activity

Process execution

Network activity

File activity

Registry changes

Firewall logs

Windows events

Security alerts

Cloud telemetry

```



\---



\# 1. Preparation



Preparation occurs \*\*before an incident happens\*\*.



The goal is to ensure that systems, logging, security tools, documentation, and response procedures are ready.



Preparation may include:



```text

Endpoint onboarding

Centralised logging

SIEM configuration

EDR deployment

Detection rules

Network segmentation

Security policies

Asset inventory

Backups

Access control

Incident-response documentation

```



\---



\# Security Monitoring Preparation



Useful controls include:



```text

Microsoft Defender for Endpoint

Microsoft Defender XDR

Microsoft Sentinel

Windows Event Logging

Azure Monitor Agent

Syslog

Firewall logging

Advanced Hunting

Analytics rules

Custom detections

```



Without sufficient telemetry, reconstructing an incident becomes significantly more difficult.



\---



\# Asset Visibility



An incident responder should know:



```text

What devices exist?

What operating systems are running?

Which users own or administer them?

Which devices are critical?

Which security tools protect them?

Which network segment are they on?

```



Asset visibility helps determine the scope and business impact of an incident.



\---



\# Logging Preparation



Important logging sources can include:



```text

Windows Security logs

PowerShell logs

Microsoft Defender telemetry

Microsoft Sentinel

Firewall logs

Authentication logs

Azure activity

Syslog

```



Important Windows events may include:



```text

4624 – Successful logon

4625 – Failed logon

4672 – Special privileges

4688 – Process creation

4720 – User account created

4740 – Account locked out

4104 – PowerShell script block

```



Logging must be configured \*\*before\*\* an incident if the evidence is expected to exist later.



\---



\# Detection Engineering



Preparation also includes creating and tuning detections.



Examples:



```text

Repeated failed logons

Suspicious PowerShell

Unexpected administrator creation

Known malicious IP communication

Suspicious process execution

Defender configuration changes

Persistence mechanisms

```



A detection should provide enough context to begin an investigation.



\---



\# 2. Detection and Analysis



The detection phase begins when suspicious activity is identified.



Possible sources include:



```text

Defender alert

Sentinel incident

Custom detection

Analytics rule

User report

Firewall event

Threat intelligence

Manual threat hunt

Windows event

```



\---



\# Initial Alert Review



When an alert is received, first establish:



```text

Alert title

Severity

Detection source

Timestamp

Affected device

Affected account

Process

Command line

IP address

File

Hash

Related alerts

```



Do not immediately assume that an alert represents a confirmed compromise.



Alerts require investigation.



\---



\# Alert Triage



A useful triage model is:



```text

Alert

&#x20; ↓

True Positive?

&#x20; │

&#x20; ├── No → False Positive / Benign Positive

&#x20; │

&#x20; └── Yes

&#x20;       ↓

&#x20;     Severity?

&#x20;       ↓

&#x20;     Scope?

&#x20;       ↓

&#x20;     Impact?

```



\---



\# True Positive



A true positive means the detection correctly identified the behaviour it was designed to detect.



However, a true detection does not necessarily mean malicious activity.



For example:



```text

PowerShell -ExecutionPolicy Bypass

```



may be correctly detected but could still originate from legitimate administration.



Context is essential.



\---



\# False Positive



A false positive occurs when a detection incorrectly identifies normal activity as suspicious.



Examples can include:



```text

Known management agent

Approved administrative script

Backup software

Security scanner

Monitoring software

Expected scheduled task

```



False positives should be investigated before exclusions are introduced.



\---



\# Benign Positive



A benign positive occurs when the detection correctly identifies the behaviour, but the behaviour is authorised.



Example:



```text

Administrator runs an approved PowerShell script

using a command-line option monitored by a detection.

```



The activity occurred, but it was legitimate.



\---



\# Investigation Questions



During initial analysis, answer:



```text

What happened?

When?

Where?

Who?

How?

Why was it detected?

Is the activity expected?

What happened immediately before?

What happened immediately after?

```



\---



\# Establish the Investigation Window



Determine a time range around the alert.



For example:



```text

Alert Time

&#x20;   ↓

\-30 minutes

&#x20;   ↓

Investigation Window

&#x20;   ↓

+30 minutes

```



For complex incidents, the investigation window may need to expand to:



```text

Hours

Days

Weeks

```



\---



\# Build a Timeline



A timeline helps reconstruct the attack sequence.



Example:



```text

10:02 Failed logon

10:03 Failed logon

10:04 Successful RDP logon

10:06 PowerShell started

10:07 File downloaded

10:09 Scheduled task created

10:11 External connection

10:15 Defender alert

```



Individual events become much more meaningful when placed in sequence.



\---



\# Identify the User



Determine:



```text

Account name

Account type

Privilege level

Expected device

Expected login location

Authentication method

Recent activity

```



Ask:



```text

Should this account be performing this activity?

```



\---



\# Identify the Device



Determine:



```text

Hostname

Operating system

IP address

Device owner

Network segment

Criticality

Defender status

Recent alerts

Exposure level

```



\---



\# Process Investigation



For suspicious process activity, investigate:



```text

Process name

Process ID

Command line

Executable path

Parent process

Parent command line

User account

File hash

Timestamp

```



Example relationship:



```text

winword.exe

&#x20;    ↓

powershell.exe

&#x20;    ↓

external network connection

```



may require deeper investigation.



\---



\# Parent-Child Process Relationships



Parent processes provide valuable context.



Example:



```text

explorer.exe

&#x20;   ↓

powershell.exe

```



may indicate interactive execution.



Whereas:



```text

winword.exe

&#x20;   ↓

powershell.exe

```



could indicate script execution triggered from a document.



Neither relationship alone proves malicious activity.



\---



\# Command-Line Analysis



Review:



```text

Arguments

URLs

IP addresses

Encoded content

File paths

Execution flags

Scripts

Download commands

```



Potential investigation indicators may include:



```text

\-EncodedCommand

\-ExecutionPolicy Bypass

\-WindowStyle Hidden

Invoke-WebRequest

DownloadString

FromBase64String

IEX

```



These have legitimate uses and should be investigated in context.



\---



\# File Investigation



If a file is involved, collect:



```text

File name

File path

SHA256

Creation time

Modification time

Origin

Associated process

Digital signature

```



PowerShell example:



```powershell

Get-FileHash `

&#x20;   "C:\\Path\\File.exe" `

&#x20;   -Algorithm SHA256

```



\---



\# Network Investigation



Investigate:



```text

Source IP

Destination IP

Source port

Destination port

Protocol

Connection result

Initiating process

Frequency

Duration

```



Ask:



```text

Is the destination expected?

Is it internal or external?

Which process created the connection?

Was the connection successful?

Did other devices contact the same destination?

```



\---



\# Authentication Investigation



Review:



```text

Failed logons

Successful logons

Logon type

Source IP

Account

Device

Privilege assignment

```



Useful Windows Event IDs include:



```text

4624

4625

4648

4672

```



\---



\# Persistence Investigation



Attackers may attempt to maintain access after initial compromise.



Potential persistence locations include:



```text

Scheduled tasks

Services

Registry Run keys

Startup folders

New user accounts

Modified scripts

Remote-management tools

```



Persistence mechanisms also have legitimate administrative uses.



\---



\# Defender XDR Investigation



Microsoft Defender XDR can provide:



```text

Alerts

Incidents

Device timeline

Process tree

File information

User information

Advanced Hunting

Automated investigation

Live Response

```



A useful workflow is:



```text

Incident

&#x20;  ↓

Alert

&#x20;  ↓

Device

&#x20;  ↓

Process Tree

&#x20;  ↓

Timeline

&#x20;  ↓

Advanced Hunting

```



\---



\# Microsoft Sentinel Investigation



Microsoft Sentinel can provide broader correlation across multiple data sources.



Useful areas include:



```text

Incidents

Analytics

Logs

Entities

Automation

Workbooks

Threat intelligence

```



Sentinel is particularly useful when the investigation extends beyond one endpoint.



\---



\# Advanced Hunting



Advanced Hunting can help investigate historical endpoint activity.



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



\---



\# Authentication Hunting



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



\# Network Hunting



```kusto

DeviceNetworkEvents

| where Timestamp > ago(24h)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessFileName,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   Protocol,

&#x20;   ActionType

| order by Timestamp desc

```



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



\# Determine Scope



Once suspicious activity is confirmed, determine how far it extends.



Ask:



```text

Is only one device affected?

Are multiple users affected?

Was the same file seen elsewhere?

Was the same hash executed elsewhere?

Did other systems contact the same IP?

Was the same account used on other devices?

Was lateral movement attempted?

```



Scope determines the containment strategy.



\---



\# 3. Containment



Containment attempts to stop the threat from causing additional damage while preserving enough evidence to continue the investigation.



Containment may include:



```text

Isolating a device

Disabling an account

Blocking an IP

Blocking a domain

Blocking a file/hash

Stopping malicious processes

Restricting network access

Revoking sessions

```



Containment actions should be proportional to the threat and authorised.



\---



\# Short-Term Containment



Immediate actions may include:



```text

Isolate endpoint

Disable compromised account

Block malicious destination

Terminate malicious process

Prevent further execution

```



The objective is to stop active harm.



\---



\# Device Isolation



Microsoft Defender for Endpoint can isolate supported devices from the network.



Conceptually:



```text

Compromised Endpoint

&#x20;       X

&#x20;       │

&#x20;       │ Network restricted

&#x20;       ▼

Corporate Network

```



Isolation can significantly disrupt business operations and should be used according to incident-response procedures.



\---



\# Account Containment



If an account is suspected of compromise:



```text

Disable account

Reset credentials

Revoke active sessions

Review MFA

Review recent sign-ins

Review privilege membership

```



Account actions should be coordinated carefully to avoid destroying useful evidence or causing unnecessary disruption.



\---



\# Network Containment



Possible actions include:



```text

Firewall block

Network segmentation

VLAN isolation

IP blocking

Domain blocking

Proxy restriction

```



Network containment should consider whether the indicator is reliable and whether blocking it could affect legitimate services.



\---



\# Preserve Evidence



Before remediation, preserve relevant evidence where possible:



```text

Alerts

Logs

Timeline

Process information

Command lines

Hashes

Files

Network connections

Screenshots

Event logs

KQL results

```



\---



\# 4. Eradication



Eradication removes the threat and its persistence mechanisms.



Possible actions include:



```text

Remove malicious files

Remove persistence

Delete unauthorised accounts

Remove malicious scheduled tasks

Remove malicious services

Remove unauthorised registry entries

Patch vulnerabilities

Correct security configuration

Reimage device if necessary

```



\---



\# Root Cause



Do not stop at:



```text

Malware removed

```



Determine how the compromise happened.



Possible root causes include:



```text

Weak password

Phishing

Unpatched vulnerability

Exposed RDP

Misconfiguration

Stolen credentials

Malicious attachment

Insecure service

Excessive privileges

```



Without addressing the root cause, the incident may recur.



\---



\# Persistence Removal



Verify:



```text

Scheduled tasks

Services

Registry startup entries

Startup folders

New accounts

Remote-access software

Scripts

Defender exclusions

```



\---



\# Security Control Review



Attackers may attempt to weaken security controls.



Check:



```text

Defender exclusions

Real-time protection

Tamper Protection

Firewall rules

Audit policy

Security services

Logging

Scheduled tasks

Local administrators

```



\---



\# Patch Vulnerabilities



If exploitation occurred through a vulnerability:



```text

Identify vulnerable software

Determine affected version

Apply patch

Validate patch

Rescan

Confirm remediation

```



\---



\# 5. Recovery



Recovery safely returns affected systems to normal operation.



Recovery should not occur until reasonable confidence exists that the threat has been removed.



\---



\# Recovery Activities



Examples:



```text

Reconnect isolated device

Enable user account

Restore services

Restore applications

Apply patches

Restore clean files

Reset credentials

Verify security controls

Monitor endpoint

```



\---



\# Validate Endpoint Health



Check:



```text

Defender running

Security intelligence current

No active malware

No suspicious processes

No unexpected connections

No unauthorised persistence

Windows updates applied

Required services functioning

```



\---



\# Monitor After Recovery



Recovery should include increased monitoring.



Watch for:



```text

Repeated alerts

Same malicious IP

Same hash

Repeated failed logons

Recreated persistence

Unexpected PowerShell

New administrator accounts

```



\---



\# 6. Post-Incident Activity



After the technical incident is resolved, review what happened and identify improvements.



This is sometimes called:



```text

Lessons Learned

```



\---



\# Post-Incident Review



Document:



```text

Incident summary

Initial detection

Timeline

Root cause

Affected systems

Affected users

Indicators of compromise

Containment actions

Eradication actions

Recovery actions

Business impact

Detection gaps

Control gaps

Recommendations

```



\---



\# Detection Improvement



Ask:



```text

Did we detect the attack quickly?

Could it have been detected earlier?

Did the alert contain enough information?

Was there excessive noise?

Should the rule be tuned?

Do we need a new detection?

```



\---



\# Security Control Improvement



Possible improvements may include:



```text

Stronger authentication

MFA

Network segmentation

Patch management

Attack Surface Reduction

Firewall hardening

PowerShell logging

Better auditing

Reduced privileges

Improved monitoring

```



\---



\# Incident Severity



Incidents may be categorised according to impact.



Example model:



```text

Low

Medium

High

Critical

```



Factors can include:



```text

Number of devices

Account privilege

Data sensitivity

Business impact

Persistence

Lateral movement

Data exfiltration

Threat activity

```



Severity definitions should follow the organisation's incident-response policy.



\---



\# Incident Priority



Severity and priority are related but not identical.



For example:



```text

High severity + Active attacker

&#x20;       ↓

Immediate priority

```



Whereas:



```text

High severity historical alert

with no current activity

&#x20;       ↓

Still important,

but containment urgency may differ

```



\---



\# Evidence Sources



Potential evidence can come from:



```text

Microsoft Defender XDR

Microsoft Sentinel

Windows Event Logs

PowerShell

Firewall logs

Syslog

Azure logs

Network telemetry

Endpoint files

Authentication logs

```



No single telemetry source should automatically be considered the entire incident story.



\---



\# Evidence Correlation



Strong investigations correlate multiple sources.



Example:



```text

4625 Failed Logons

&#x20;      ↓

4624 Successful Logon

&#x20;      ↓

Defender Process Event

&#x20;      ↓

PowerShell Execution

&#x20;      ↓

DeviceNetworkEvents

&#x20;      ↓

Firewall Connection

&#x20;      ↓

Scheduled Task

```



This provides much stronger evidence than any single event.



\---



\# Indicators of Compromise



Possible Indicators of Compromise (IOCs) include:



```text

IP address

Domain

URL

File hash

File name

Registry key

Scheduled task

User account

Process command line

```



Indicators require context and may change over time.



\---



\# Indicators of Attack



Behavioural indicators can be more useful than individual IOCs.



Examples:



```text

Repeated failed logons

Encoded PowerShell

Credential dumping

Unexpected scheduled task

Security control modification

Suspicious parent-child process

Unusual remote access

Lateral movement

```



\---



\# MITRE ATT\&CK



Incident activity can be mapped to MITRE ATT\&CK techniques.



Example:



```text

Initial Access

&#x20;    ↓

Execution

&#x20;    ↓

Persistence

&#x20;    ↓

Privilege Escalation

&#x20;    ↓

Credential Access

&#x20;    ↓

Discovery

&#x20;    ↓

Lateral Movement

&#x20;    ↓

Command and Control

&#x20;    ↓

Exfiltration

```



ATT\&CK mapping can help describe attacker behaviour consistently.



\---



\# Investigation Documentation



Maintain clear notes throughout the investigation.



Example:



```text

Timestamp:

Device:

Account:

Alert:

Observation:

Evidence:

Action:

Result:

Next Step:

```



Avoid relying on memory when investigating a complex incident.



\---



\# Example Investigation Notes



```text

10:02 UTC

Device: WS01

Account: user01



Five failed remote logons observed.



10:04 UTC

Successful RemoteInteractive logon from same source IP.



10:06 UTC

powershell.exe launched.



10:07 UTC

PowerShell contacted external IP.



10:09 UTC

Scheduled task created.



Assessment:

Activity requires containment and further investigation.

```



\---



\# Incident Response Checklist



\## Preparation



```text

\[ ] Devices onboarded

\[ ] Logging configured

\[ ] Defender operational

\[ ] Sentinel ingesting data

\[ ] Detection rules enabled

\[ ] Security contacts documented

\[ ] Asset inventory available

```



\## Detection and Analysis



```text

\[ ] Alert reviewed

\[ ] Timestamp recorded

\[ ] Device identified

\[ ] User identified

\[ ] Process reviewed

\[ ] Parent process reviewed

\[ ] Command line reviewed

\[ ] Files reviewed

\[ ] Hashes collected

\[ ] Network activity reviewed

\[ ] Authentication reviewed

\[ ] Persistence reviewed

\[ ] Timeline created

\[ ] Scope determined

```



\## Containment



```text

\[ ] Device isolation considered

\[ ] Account containment considered

\[ ] Network blocking considered

\[ ] Evidence preserved

\[ ] Containment documented

```



\## Eradication



```text

\[ ] Malicious files removed

\[ ] Persistence removed

\[ ] Unauthorised accounts removed

\[ ] Security configuration restored

\[ ] Vulnerabilities patched

\[ ] Root cause addressed

```



\## Recovery



```text

\[ ] Endpoint validated

\[ ] Security controls verified

\[ ] Connectivity restored

\[ ] Accounts restored where appropriate

\[ ] Increased monitoring enabled

```



\## Post-Incident



```text

\[ ] Incident documented

\[ ] Timeline finalised

\[ ] Root cause documented

\[ ] Lessons learned recorded

\[ ] Detection gaps identified

\[ ] Security improvements recommended

```



\---



\# Incident Response Flow



```text

&#x20;            ┌─────────────┐

&#x20;            │ Preparation │

&#x20;            └──────┬──────┘

&#x20;                   │

&#x20;                   ▼

&#x20;         ┌──────────────────┐

&#x20;         │ Detection        │

&#x20;         │ \& Analysis       │

&#x20;         └────────┬─────────┘

&#x20;                  │

&#x20;                  ▼

&#x20;            ┌───────────┐

&#x20;            │Containment│

&#x20;            └─────┬─────┘

&#x20;                  │

&#x20;                  ▼

&#x20;            ┌───────────┐

&#x20;            │Eradication│

&#x20;            └─────┬─────┘

&#x20;                  │

&#x20;                  ▼

&#x20;             ┌────────┐

&#x20;             │Recovery│

&#x20;             └────┬───┘

&#x20;                  │

&#x20;                  ▼

&#x20;       ┌─────────────────────┐

&#x20;       │ Post-Incident       │

&#x20;       │ Review              │

&#x20;       └──────────┬──────────┘

&#x20;                  │

&#x20;                  ▼

&#x20;         Improve Preparation

```



Incident response is therefore a \*\*continuous improvement cycle\*\*, not simply a one-time sequence.



\---



\# GitHub Security



Public incident-response documentation should not expose:



```text

Passwords

Access tokens

Private keys

Live credentials

Sensitive user information

Production IP addresses

Internal security weaknesses

Unredacted forensic evidence

```



Use:



```text

Lab-generated evidence

Sanitised screenshots

Redacted usernames

Placeholder IP addresses

Synthetic examples

```



where appropriate.



\---



\# Lessons Learned



\- Incident response begins with preparation rather than with the first alert.

\- Alerts must be investigated before determining whether activity is malicious.

\- A true detection can still represent legitimate administrative activity.

\- Timelines are essential for understanding the relationship between individual security events.

\- Process command lines and parent-child relationships provide important context during endpoint investigations.

\- Scope should be established before deciding on the full containment strategy.

\- Containment stops further damage, while eradication removes the underlying threat.

\- Root cause must be addressed or the incident may recur.

\- Evidence should be preserved before destructive remediation where practical.

\- Recovery should include validation and increased monitoring.

\- Defender XDR provides detailed endpoint visibility while Sentinel provides broader cross-source correlation.

\- Windows, network, firewall, endpoint, and SIEM evidence become significantly stronger when correlated.

\- Every incident should improve future detection, prevention, and response capability.

