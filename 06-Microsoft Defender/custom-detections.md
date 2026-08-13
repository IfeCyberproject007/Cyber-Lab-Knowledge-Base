\# Microsoft Defender XDR Custom Detections



\## Overview



Custom detections in Microsoft Defender XDR allow Advanced Hunting queries to be converted into continuously running detection rules.



This provides a practical detection-engineering workflow:



```text

Security Hypothesis

&#x20;      ↓

Advanced Hunting

&#x20;      ↓

KQL Query

&#x20;      ↓

Validate Results

&#x20;      ↓

Custom Detection

&#x20;      ↓

Alert

&#x20;      ↓

Incident

&#x20;      ↓

Investigation

&#x20;      ↓

Detection Tuning

```



In my lab, I use custom detections to identify suspicious endpoint behaviour and then tune the detection based on observed legitimate activity.



\---



\# Hunting vs Custom Detection



Advanced Hunting and Custom Detections are closely related but serve different purposes.



```text

Advanced Hunting

&#x20;      =

Analyst manually searches telemetry



Custom Detection

&#x20;      =

Defender automatically runs detection logic

```



A useful hunting query is not automatically a good detection rule.



Before converting a query into a detection, consider:



```text

How frequently does it match?

What legitimate activity matches?

What severity should it have?

What entities are affected?

What action should an analyst take?

Will it create excessive noise?

```



\---



\# Detection Engineering Lifecycle



```text

Identify Behaviour

&#x20;      ↓

Find Telemetry

&#x20;      ↓

Develop KQL

&#x20;      ↓

Test

&#x20;      ↓

Generate Controlled Activity

&#x20;      ↓

Analyse Results

&#x20;      ↓

Create Detection

&#x20;      ↓

Validate Alert

&#x20;      ↓

Investigate False Positives

&#x20;      ↓

Tune

&#x20;      ↓

Retest

&#x20;      ↓

Monitor

```



Detection engineering is an iterative process.



\---



\# Lab Detection - Suspicious PowerShell



PowerShell is heavily used for legitimate Windows administration but is also commonly abused by attackers.



Rather than alerting whenever PowerShell executes, the detection looks for command-line indicators associated with potentially suspicious behaviour.



Initial query:



```kusto

DeviceProcessEvents

| where Timestamp > ago(15m)

| where FileName in\~ ("powershell.exe","pwsh.exe")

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

```



\---



\# What the Detection Looks For



The query looks for indicators such as:



```text

\-EncodedCommand

\-ExecutionPolicy Bypass

\-WindowStyle Hidden

DownloadString

Invoke-WebRequest

IEX

FromBase64String

```



These can be associated with:



```text

Command obfuscation

Execution-policy bypass

Hidden execution

Remote content retrieval

In-memory execution

Encoded payloads

```



However:



```text

Indicator

&#x20;   ≠

Proof of malicious activity

```



Legitimate administration tools can use the same techniques.



\---



\# Detection Logic



Conceptually:



```text

PowerShell Started

&#x20;      ↓

Inspect Command Line

&#x20;      ↓

Suspicious Keyword Present?

&#x20;      |

&#x20;   +--+--+

&#x20;   |     |

&#x20;  YES    NO

&#x20;   |     |

&#x20;   v     v

Detection  Ignore

Match

```



\---



\# Testing the Query



Before creating the custom detection, run the query manually in Advanced Hunting.



Check:



```text

Does telemetry exist?

Does the query return expected events?

Are the correct devices present?

Are command lines visible?

Are legitimate processes matching?

```



Do not create the detection until the query itself works.



\---



\# False-Positive Investigation



During testing, PowerShell activity was observed where the initiating process was:



```text

gc\_worker.exe

```



Further investigation showed the process was associated with the Azure Connected Machine Agent Guest Configuration functionality.



The observed path was similar to:



```text

C:\\Program Files\\AzureConnectedMachineAgent\\GCArcService2\\GC\\gc\_worker.exe

```



This demonstrated an important detection-engineering principle:



```text

Suspicious Behaviour

&#x20;       +

Legitimate Context

&#x20;       =

Potential Benign Positive

```



\---



\# Investigating the Initiating Process



Before excluding the process, investigate:



```text

Process name

Process path

Parent process

Publisher

Digital signature

Hash

User/account

Device

Command line

Installed software

Expected administrative function

```



Do not create an exclusion simply because an executable name looks familiar.



\---



\# Investigate gc\_worker.exe



Example hunting:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName =\~ "gc\_worker.exe"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath,

&#x20;   InitiatingProcessSHA1,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



This provides additional context before tuning the rule.



\---



\# Tuned Detection



After validating the expected Azure Arc-related activity, the detection can be tuned narrowly:



```kusto

DeviceProcessEvents

| where Timestamp > ago(15m)

| where FileName in\~ ("powershell.exe","pwsh.exe")

| where InitiatingProcessFileName !\~ "gc\_worker.exe"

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

```



The key tuning line is:



```kusto

| where InitiatingProcessFileName !\~ "gc\_worker.exe"

```



\---



\# Why Narrow Exclusions Matter



A poor exclusion might be:



```text

Exclude PowerShell on the server

```



That could create a major detection blind spot.



A better approach is:



```text

Exclude only the validated initiating process

while retaining detection of other suspicious

PowerShell activity.

```



Conceptually:



```text

PowerShell

&#x20;  |

&#x20;  +--> Known validated management process

&#x20;  |          ↓

&#x20;  |        Exclude

&#x20;  |

&#x20;  +--> Other suspicious initiator

&#x20;             ↓

&#x20;           Detect

```



\---



\# Important Limitation



Even legitimate executables can potentially be abused.



Therefore an exclusion such as:



```kusto

InitiatingProcessFileName !\~ "gc\_worker.exe"

```



should not automatically be considered sufficient for every production environment.



A stronger production detection may also consider:



```text

Expected executable path

Expected signer

Expected device population

Expected account

Command-line characteristics

Process hash

```



The objective is to reduce noise without creating an unnecessary blind spot.



\---



\# Creating the Custom Detection



Once the hunting query is validated:



```text

Microsoft Defender

→ Advanced Hunting

→ Run Query

→ Create Detection Rule

```



Portal wording and navigation may change over time.



Configure the rule according to the detection objective.



\---



\# Detection Name



Use a descriptive name.



Example:



```text

Suspicious PowerShell Execution

```



A useful detection name should quickly tell the analyst what behaviour was identified.



\---



\# Detection Description



The description should explain:



```text

What was detected

Why it may be suspicious

What telemetry is used

What the analyst should investigate

Known legitimate scenarios

```



\---



\# Severity



Choose severity based on potential impact and detection confidence.



Conceptually:



```text

Low

Medium

High

```



A PowerShell keyword match alone may not justify the highest severity because legitimate administrative activity can match the rule.



Severity should reflect:



```text

Behaviour

Confidence

Potential impact

Environmental context

```



\---



\# Detection Frequency



Custom detections can run according to supported schedules.



The appropriate frequency depends on:



```text

Threat scenario

Telemetry delay

Operational requirements

Expected event volume

Detection urgency

```



Avoid assuming that running a rule more frequently automatically makes it better.



\---



\# Lookback Window



The query window must support the rule schedule.



Example:



```kusto

| where Timestamp > ago(15m)

```



Consider:



```text

How frequently does the rule execute?

Could events arrive late?

Could the same event be detected repeatedly?

```



Detection timing should be tested.



\---



\# Required Timestamp



Custom detection queries rely on appropriate event timestamps.



For Defender endpoint tables this is commonly:



```text

Timestamp

```



Avoid removing required fields if the detection configuration depends on them.



\---



\# Device Context



Device-based detections should retain sufficient information to identify the affected endpoint.



Example:



```kusto

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessAccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

```



The analyst needs enough context to investigate the alert.



\---



\# Alert Validation



After creating the detection:



```text

Generate Controlled Test Activity

&#x20;       ↓

Confirm Event in Advanced Hunting

&#x20;       ↓

Wait for Detection Execution

&#x20;       ↓

Check Alert

&#x20;       ↓

Review Evidence

&#x20;       ↓

Confirm Device

&#x20;       ↓

Confirm Command Line

```



Do not assume the detection works simply because it saved successfully.



\---



\# Detection Source



When investigating the resulting alert, check:



```text

Detection source

Service source

Alert title

Affected device

Evidence

```



A Defender alert may show that it originated from a custom detection.



This helps distinguish custom detection logic from built-in Microsoft detections.



\---



\# Alert Investigation



When the PowerShell alert fires, investigate:



```text

Device

User

PowerShell command

Initiating process

Initiating process path

Network connections

Files created

Registry changes

Related alerts

Device timeline

```



\---



\# Process Investigation



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

| where FileName in\~ ("powershell.exe","pwsh.exe")

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



\---



\# Network Pivot



If the PowerShell command appears suspicious:



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

| where InitiatingProcessFileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   RemoteUrl,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



\---



\# File Pivot



```kusto

DeviceFileEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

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

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



\---



\# Registry Pivot



```kusto

DeviceRegistryEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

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

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



\---



\# Investigation Timeline



An alert becomes more meaningful when correlated with surrounding activity.



Example:



```text

20:10 Remote logon

&#x20;     ↓

20:12 PowerShell launched

&#x20;     ↓

20:13 External connection

&#x20;     ↓

20:14 File created

&#x20;     ↓

20:16 Registry modified

```



This is more significant than:



```text

PowerShell executed

```



on its own.



\---



\# Detection Tuning Workflow



```text

Alert Generated

&#x20;      ↓

Investigate Evidence

&#x20;      ↓

Expected Activity?

&#x20;   /             \\

&#x20; YES             NO

&#x20;  |               |

&#x20;  v               v

Validate         Incident

Source           Response

&#x20;  |

&#x20;  v

Determine Safe

Tuning Condition

&#x20;  |

&#x20;  v

Modify Query

&#x20;  |

&#x20;  v

Retest

&#x20;  |

&#x20;  v

Monitor

```



\---



\# What Not to Do



Avoid:



```text

Alert is noisy

&#x20;     ↓

Immediately disable rule

```



Instead:



```text

Alert is noisy

&#x20;     ↓

Analyse results

&#x20;     ↓

Identify recurring benign pattern

&#x20;     ↓

Validate pattern

&#x20;     ↓

Create narrow tuning

```



\---



\# Detection Documentation



Every custom detection should ideally document:



```text

Detection name

Objective

Data source

KQL query

Schedule

Severity

Threat behaviour

Known false positives

Exclusions

Investigation steps

Response guidance

Testing procedure

Change history

```



\---



\# Detection Versioning



Detection logic changes over time.



Example:



```text

Version 1

Initial PowerShell detection



Version 2

Added validated gc\_worker.exe exclusion



Version 3

Future tuning based on additional telemetry

```



Keeping a change history helps explain why exclusions or conditions were introduced.



GitHub provides an additional history of changes when commits are used properly.



\---



\# Detection Quality



A useful detection balances:



```text

Threat Coverage

&#x20;     +

Detection Accuracy

&#x20;     +

Useful Context

&#x20;     +

Manageable Alert Volume

```



Poor detection:



```text

PowerShell executed

&#x20;     ↓

Alert

```



Better detection:



```text

PowerShell executed

&#x20;     ↓

Suspicious behaviour present

&#x20;     ↓

Known legitimate activity removed

&#x20;     ↓

Relevant context retained

&#x20;     ↓

Alert

```



\---



\# False Positive vs Benign Positive



These concepts are worth distinguishing.



```text

False Positive

=

Detection incorrectly identifies activity

as matching the intended threat behaviour.



Benign Positive

=

Detection correctly identifies the behaviour,

but the behaviour is legitimate.

```



For example, a legitimate administrative tool may genuinely use an encoded PowerShell command.



The detection identified the behaviour correctly, but investigation determines the activity was authorised.



\---



\# Security Considerations



\- Never exclude a process without validation.

\- Prefer narrow exclusions.

\- Review detection changes.

\- Protect custom detection permissions.

\- Test rules before relying on them operationally.

\- Monitor detection health.

\- Document known benign activity.

\- Do not expose sensitive command lines or internal identifiers in a public GitHub repository.

\- Never commit credentials, tokens, or secrets.



\---



\# Custom Detection Checklist



```text

\[ ] Threat behaviour identified

\[ ] Correct telemetry table selected

\[ ] Query works in Advanced Hunting

\[ ] Time window tested

\[ ] Required fields retained

\[ ] Legitimate matches investigated

\[ ] Detection name documented

\[ ] Severity justified

\[ ] Rule created

\[ ] Controlled test performed

\[ ] Alert generated

\[ ] Alert evidence reviewed

\[ ] False/benign positives reviewed

\[ ] Tuning implemented if required

\[ ] Detection retested

\[ ] Investigation procedure documented

\[ ] Change history maintained

```



\---



\# Lessons Learned



\- Advanced Hunting should normally come before custom detection creation.

\- A query returning results does not automatically make it a good detection.

\- PowerShell indicators require environmental context.

\- Parent and initiating processes are important for determining why PowerShell executed.

\- Legitimate Azure management components can generate behaviour that resembles attacker activity.

\- Detection tuning should remove known noise without creating large security blind spots.

\- Exclusions should be based on evidence rather than executable names alone.

\- Alerts should be validated end-to-end after a custom detection is created.

\- Hunting, detection, investigation, and tuning form a continuous detection-engineering cycle.

\- A well-tuned detection is more valuable than a noisy rule that analysts eventually ignore.

