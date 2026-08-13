\# Microsoft Sentinel Analytics Rules



\## Overview



Microsoft Sentinel Analytics Rules analyse security telemetry and generate alerts when specified detection conditions are met.



Analytics rules form the detection layer between collected security telemetry and incident investigation.



```text

Telemetry

&#x20;   ↓

Log Analytics

&#x20;   ↓

KQL Detection

&#x20;   ↓

Analytics Rule

&#x20;   ↓

Alert

&#x20;   ↓

Incident

&#x20;   ↓

Investigation

```



In my lab, analytics rules are used to detect suspicious authentication and security activity across Windows, network, firewall, and endpoint telemetry.



\---



\# Detection Engineering Workflow



Before creating an analytics rule, first verify that the required telemetry exists.



```text

Identify Threat

&#x20;     ↓

Identify Data Source

&#x20;     ↓

Verify Telemetry

&#x20;     ↓

Develop KQL

&#x20;     ↓

Test Query

&#x20;     ↓

Create Analytics Rule

&#x20;     ↓

Generate Test Activity

&#x20;     ↓

Validate Alert

&#x20;     ↓

Validate Incident

&#x20;     ↓

Tune Detection

&#x20;     ↓

Document

```



Never create the analytics rule before confirming that the underlying query returns the expected data.



\---



\# View Analytics Rules



Navigate to:



```text

Microsoft Sentinel

→ Analytics

```



From here you can manage:



```text

Active rules

Rule templates

Scheduled rules

NRT rules

Microsoft security rules

```



Portal navigation may change over time.



\---



\# Scheduled Analytics Rules



Scheduled rules run a KQL query at configured intervals.



Typical configuration includes:



```text

Rule name

Description

Severity

MITRE ATT\&CK techniques

KQL query

Query frequency

Lookup period

Alert threshold

Entity mapping

Custom details

Incident settings

Alert grouping

Automation

```



\---



\# Near-Real-Time Rules



Near-real-time rules are designed to run very frequently for supported scenarios.



They can be useful where rapid detection is required.



Not every query or use case is suitable for NRT.



\---



\# Lab Detection 1 - Windows Failed Logons



One of the authentication detections implemented in the lab monitors Windows failed logons.



Windows Event ID:



```text

4625

```



First verify the data:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

| project

&#x20;   TimeGenerated,

&#x20;   Computer,

&#x20;   Account,

&#x20;   IpAddress

| order by TimeGenerated desc

```



\---



\# Threshold-Based Failed Logon Detection



A single failed authentication is common and does not necessarily represent malicious activity.



A better detection can count failures:



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| where EventID == 4625

| summarize FailedAttempts=count()

&#x20;   by Account, IpAddress, Computer

| where FailedAttempts > 5

| order by FailedAttempts desc

```



This looks for more than five failed authentication attempts within the query period.



\---



\# Why Use a Threshold?



Without a threshold:



```text

One mistyped password

&#x20;      ↓

Alert

```



This creates unnecessary noise.



Instead:



```text

Repeated failures

&#x20;      ↓

Threshold exceeded

&#x20;      ↓

Alert

```



Thresholds help improve detection quality.



\---



\# Important Detection Principle



The threshold:



```text

> 5

```



is not universally correct.



The appropriate threshold depends on:



```text

Normal user behaviour

Service accounts

Applications

Scheduled tasks

Network architecture

Authentication volume

Risk tolerance

```



Always tune thresholds using actual environmental telemetry.



\---



\# Defender XDR Failed Logon Detection



Endpoint authentication telemetry can also be investigated using Microsoft Defender XDR.



Example:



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



This provides another perspective on failed authentication activity.



\---



\# Sentinel vs Defender XDR Detection



These should not automatically be treated as duplicates.



For example:



```text

Microsoft Sentinel

&#x20;     |

&#x20;     +--> SecurityEvent

&#x20;     +--> Syslog

&#x20;     +--> CommonSecurityLog

&#x20;     +--> Identity / Cloud Logs



Microsoft Defender XDR

&#x20;     |

&#x20;     +--> DeviceLogonEvents

&#x20;     +--> DeviceProcessEvents

&#x20;     +--> DeviceNetworkEvents

&#x20;     +--> DeviceRegistryEvents

```



The available data and detection context can differ.



\---



\# Lab Detection 2 - Suspicious PowerShell



PowerShell is widely used for legitimate administration, but attackers also frequently abuse it.



Example detection:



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

&#x20;   InitiatingProcessAccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

```



\---



\# False Positive Discovered



During testing, legitimate Azure Arc activity was observed where PowerShell was initiated by:



```text

gc\_worker.exe

```



The process path was associated with the Azure Connected Machine Agent Guest Configuration component.



This produced detection noise.



\---



\# Detection Tuning



Instead of disabling the detection, the known legitimate initiating process can be excluded when appropriate:



```kusto

DeviceProcessEvents

| where Timestamp > ago(15m)

| where FileName in\~ ("powershell.exe", "pwsh.exe")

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



\---



\# Important Tuning Principle



Do not exclude something simply because it produced a false positive once.



Validate:



```text

Executable

Publisher

Path

Parent process

Command line

Device

User

Expected software

Digital signature

Hash

```



before creating an exclusion.



An attacker could potentially abuse a normally legitimate process.



\---



\# Detection Tuning Workflow



```text

Alert Generated

&#x20;     ↓

Investigate

&#x20;     ↓

Malicious?

&#x20; /          \\

YES          NO

&#x20;|            |

Respond    Determine why

&#x20;             |

&#x20;             v

&#x20;       Expected activity?

&#x20;             |

&#x20;             v

&#x20;      Consider tuning

&#x20;             |

&#x20;             v

&#x20;     Test new detection

&#x20;             |

&#x20;             v

&#x20;     Monitor for impact

```



\---



\# Common Tuning Techniques



Detection tuning can include:



```text

Threshold adjustment

Known benign IP exclusion

Known service-account exclusion

Expected process exclusion

Device exclusion

Additional command-line conditions

Time-window adjustment

Entity correlation

Alert grouping

```



Avoid overly broad exclusions.



\---



\# Testing a Query



Before saving an analytics rule, run the KQL manually.



Example:



```kusto

SecurityEvent

| where EventID == 4625

| take 10

```



If this returns nothing, investigate the telemetry before creating the rule.



\---



\# Query Time Range



During troubleshooting, increase the query range temporarily.



For example:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

```



This can help determine whether:



```text

Data is absent

```



or simply:



```text

No event occurred during the smaller time window

```



\---



\# Entity Mapping



Entity mapping helps Sentinel identify important objects associated with an alert.



Examples:



```text

Account

Host

IP Address

URL

File

Process

Cloud Resource

```



For a failed-logon rule, useful entities can include:



```text

Account

Computer

Source IP

```



Entity mapping improves investigation context.



\---



\# MITRE ATT\&CK Mapping



Where appropriate, analytics rules can be mapped to MITRE ATT\&CK tactics and techniques.



Authentication attacks may relate to techniques under:



```text

Credential Access

Initial Access

Persistence

Lateral Movement

```



Mapping should reflect what the detection actually identifies rather than selecting techniques merely to populate the field.



\---



\# Incident Creation



Analytics rules can be configured to create incidents from generated alerts.



```text

Analytics Rule

&#x20;     ↓

Alert

&#x20;     ↓

Incident

```



This allows analysts to investigate activity from the Sentinel incident queue.



\---



\# Alert Grouping



Multiple alerts can sometimes represent the same attack or activity.



Instead of:



```text

Alert 1 → Incident 1

Alert 2 → Incident 2

Alert 3 → Incident 3

```



grouping can allow:



```text

Alert 1 ─┐

Alert 2 ─┼──> Incident

Alert 3 ─┘

```



Grouping should be configured carefully so unrelated security activity is not combined into the same incident.



\---



\# Testing a Detection



A detection should be tested end-to-end.



```text

Generate Test Activity

&#x20;       ↓

Confirm Event Generated

&#x20;       ↓

Confirm Log Analytics Data

&#x20;       ↓

Run KQL

&#x20;       ↓

Confirm Query Match

&#x20;       ↓

Wait for Analytics Rule

&#x20;       ↓

Confirm Alert

&#x20;       ↓

Confirm Incident

&#x20;       ↓

Validate Entities

```



\---



\# Troubleshooting No Alert



If the KQL works but no alert appears, check:



```text

Analytics rule enabled?

Correct workspace?

Correct query?

Query frequency?

Lookup period?

Alert threshold?

Suppression configured?

Incident creation enabled?

Rule execution errors?

```



\---



\# Troubleshooting No Query Results



If the KQL itself returns no results:



```text

Check source telemetry

&#x20;     ↓

Check connector

&#x20;     ↓

Check Log Analytics table

&#x20;     ↓

Increase time range

&#x20;     ↓

Check field names

&#x20;     ↓

Confirm test activity occurred

```



Do not troubleshoot the analytics rule until the underlying KQL works.



\---



\# Detection Documentation



Each production-quality detection should document:



```text

Detection name

Objective

Data source

KQL

Threshold

Query frequency

Lookup period

Severity

MITRE mapping

Entity mapping

Known false positives

Exclusions

Testing procedure

Response guidance

Owner

Change history

```



\---



\# Security Considerations



\- Use least privilege for analytics-rule administration.

\- Review rule modifications.

\- Document exclusions.

\- Avoid broad allowlists.

\- Validate false positives before tuning.

\- Regularly review disabled rules.

\- Test rules after major data-source changes.

\- Protect KQL and detection logic from unauthorised modification.

\- Never include secrets or credentials in detection queries.



\---



\# Detection Quality



A useful detection balances:



```text

Coverage

&#x20;  +

Accuracy

&#x20;  +

Context

&#x20;  +

Operational Value

```



Poor detection:



```text

Everything suspicious

&#x20;      ↓

Hundreds of alerts

&#x20;      ↓

Alert fatigue

```



Better detection:



```text

Relevant telemetry

&#x20;      ↓

Context

&#x20;      ↓

Threshold / behaviour

&#x20;      ↓

High-value alert

```



\---



\# Validation Checklist



```text

\[ ] Required telemetry exists

\[ ] Correct table identified

\[ ] KQL tested manually

\[ ] Appropriate time window selected

\[ ] Threshold justified

\[ ] Severity selected

\[ ] Entity mapping configured

\[ ] MITRE mapping reviewed

\[ ] Incident creation configured

\[ ] Alert grouping reviewed

\[ ] Test activity generated

\[ ] Alert received

\[ ] Incident received

\[ ] False positives investigated

\[ ] Exclusions documented

\[ ] Detection retested after tuning

```



\---



\# Lessons Learned



\- Build detections from verified telemetry rather than assumptions.

\- A working KQL query should be established before creating the analytics rule.

\- One failed logon does not necessarily indicate an attack.

\- Threshold-based detection can reduce authentication noise.

\- Legitimate management agents can trigger suspicious PowerShell detections.

\- False positives should be investigated rather than immediately excluded.

\- Narrow exclusions are safer than broad exclusions.

\- Detection tuning is an ongoing process rather than a one-time configuration.

\- Alert grouping can reduce incident volume but must be configured carefully.

\- Sentinel and Defender XDR can provide complementary detection perspectives.

