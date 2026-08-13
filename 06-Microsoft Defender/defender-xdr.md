\# Microsoft Defender XDR



\## Overview



Microsoft Defender XDR is Microsoft's extended detection and response platform that provides unified visibility, detection, investigation, and response across identities, endpoints, email, applications, and cloud-connected security telemetry.



In my cyber lab, Defender XDR is used alongside Microsoft Sentinel to provide endpoint detection, Advanced Hunting, incident investigation, custom detections, vulnerability management, and response capabilities.



\---



\# Lab Security Architecture



```text

&#x20;                   CYBER LAB

&#x20;                       |

&#x20;         +-------------+-------------+

&#x20;         |                           |

&#x20;    Windows Servers             Windows 11

&#x20;         |                           |

&#x20;         +-------------+-------------+

&#x20;                       |

&#x20;                       v

&#x20;             Microsoft Defender

&#x20;                for Endpoint

&#x20;                       |

&#x20;                       v

&#x20;             Microsoft Defender XDR

&#x20;                       |

&#x20;       +---------------+---------------+

&#x20;       |               |               |

&#x20;       v               v               v

&#x20;Advanced Hunting   Vulnerability    Incidents \&

&#x20;                      Management       Alerts

&#x20;       |

&#x20;       v

&#x20;     KQL

&#x20;       |

&#x20;       v

&#x20;Custom Detections

&#x20;       |

&#x20;       v

&#x20;Alerts / Incidents

&#x20;       |

&#x20;       v

&#x20;Investigation

&#x20;       |

&#x20;       v

&#x20;Response Actions

```



Microsoft Sentinel provides an additional SIEM/SOAR layer for broader security monitoring and automation.



\---



\# Main Defender XDR Capabilities



The lab uses or explores capabilities including:



```text

Endpoint Detection and Response

Advanced Hunting

Custom Detections

Alert Investigation

Incident Investigation

Device Timeline

Vulnerability Management

Device Isolation

Antivirus Scanning

Automated Investigation and Remediation

Live Response

Threat Analytics

Security Recommendations

```



Availability of individual features depends on licensing and configuration.



\---



\# Microsoft Defender for Endpoint



Microsoft Defender for Endpoint (MDE) provides endpoint security telemetry and response capabilities.



Endpoints onboarded to MDE can provide telemetry such as:



```text

Process execution

Network connections

Authentication activity

File activity

Registry activity

Security events

Device information

```



This telemetry can then be queried using Advanced Hunting.



\---



\# Defender XDR Portal



Defender XDR is accessed through the Microsoft Defender portal.



Common operational areas include:



```text

Incidents \& alerts

Hunting

Assets / Devices

Endpoints

Vulnerability Management

Threat Analytics

Reports

Settings

```



Portal navigation can change as Microsoft updates the platform.



\---



\# Defender XDR and Microsoft Sentinel



Defender XDR and Microsoft Sentinel provide complementary capabilities.



```text

Microsoft Defender XDR

&#x20;       |

&#x20;       +--> Endpoint Detection

&#x20;       +--> Identity / Security Signals

&#x20;       +--> Advanced Hunting

&#x20;       +--> Incidents

&#x20;       +--> Response Actions

&#x20;       |

&#x20;       v

Microsoft Sentinel

&#x20;       |

&#x20;       +--> SIEM

&#x20;       +--> Broader Log Collection

&#x20;       +--> Analytics Rules

&#x20;       +--> Cross-platform Correlation

&#x20;       +--> Automation Rules

&#x20;       +--> Logic App Playbooks

```



Defender XDR is particularly strong for Microsoft security telemetry, while Sentinel can correlate telemetry from Microsoft and non-Microsoft sources.



\---



\# Endpoint Onboarding



Devices must be onboarded before Defender for Endpoint can provide full endpoint telemetry.



Conceptually:



```text

Windows Device

&#x20;     ↓

MDE Onboarding

&#x20;     ↓

Defender Sensor

&#x20;     ↓

Microsoft Defender for Endpoint

&#x20;     ↓

Defender XDR

```



After onboarding, verify the device appears in the Defender portal.



\---



\# Device Inventory



The device inventory provides information about onboarded endpoints.



Useful information includes:



```text

Device name

Operating system

Onboarding status

Risk level

Exposure level

Last seen

Logged-on users

Security recommendations

Alerts

```



\---



\# Device Investigation



When investigating a device, useful areas include:



```text

Device Overview

Timeline

Alerts

Security Recommendations

Software Inventory

Discovered Vulnerabilities

Logged-on Users

```



\---



\# Device Timeline



The Device Timeline provides chronological security activity associated with an endpoint.



Examples include:



```text

Process execution

Network activity

Authentication

File creation

Registry modification

Security alerts

```



Timelines can help reconstruct attacker activity.



\---



\# Advanced Hunting



Advanced Hunting provides KQL-based access to Defender telemetry.



Common tables include:



```text

DeviceProcessEvents

DeviceNetworkEvents

DeviceLogonEvents

DeviceFileEvents

DeviceRegistryEvents

DeviceEvents

DeviceInfo

```



\---



\# Process Hunting



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1h)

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



\# Network Hunting



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1h)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   RemoteUrl,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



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



This can help identify authentication failures and potential password attacks.



\---



\# Suspicious PowerShell Hunting



PowerShell is a legitimate administrative tool but can also be abused by attackers.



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

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessAccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

```



\---



\# Investigation Context



A suspicious command should not be investigated in isolation.



Review:



```text

Device

User

Parent process

Command line

File path

Hash

Network connections

Related files

Registry activity

Authentication

Timeline

```



\---



\# Custom Detections



Advanced Hunting queries can be used as the basis for custom detection rules where supported.



```text

Defender Telemetry

&#x20;      ↓

Advanced Hunting

&#x20;      ↓

KQL Query

&#x20;      ↓

Custom Detection

&#x20;      ↓

Alert

&#x20;      ↓

Incident

```



This allows threat-hunting logic to become continuously monitored detection logic.



\---



\# Detection Engineering Workflow



```text

Threat Hypothesis

&#x20;      ↓

Identify Telemetry

&#x20;      ↓

Write KQL

&#x20;      ↓

Test Query

&#x20;      ↓

Validate Results

&#x20;      ↓

Create Detection

&#x20;      ↓

Generate Test Activity

&#x20;      ↓

Investigate Alert

&#x20;      ↓

Tune

```



\---



\# Detection Tuning



Legitimate software can sometimes generate activity that resembles attacker behaviour.



For example, PowerShell may be launched by:



```text

Management agents

Azure services

Software deployment systems

Administrative scripts

Security products

```



Before creating an exclusion, investigate:



```text

Initiating process

Process path

Publisher

Command line

Account

Device

Digital signature

Hash

Expected behaviour

```



\---



\# Example Process Exclusion



After validating a legitimate initiating process, a narrow exclusion can be introduced.



Example:



```kusto

| where InitiatingProcessFileName !\~ "gc\_worker.exe"

```



This is preferable to broadly excluding PowerShell activity.



\---



\# Alerts



Defender alerts provide information about suspicious or malicious activity.



Review:



```text

Alert title

Severity

Detection source

Affected device

User

Evidence

Processes

Files

Network connections

Timeline

MITRE ATT\&CK mapping

```



\---



\# Incidents



Related Defender alerts can be grouped into incidents.



```text

Alert 1 ─┐

Alert 2 ─┼──> Incident

Alert 3 ─┘

```



The incident provides a central investigation view.



\---



\# Incident Investigation Workflow



```text

Incident

&#x20;  ↓

Review Alerts

&#x20;  ↓

Review Entities

&#x20;  ↓

Investigate Device

&#x20;  ↓

Review Timeline

&#x20;  ↓

Run Advanced Hunting

&#x20;  ↓

Determine Scope

&#x20;  ↓

Contain

&#x20;  ↓

Remediate

&#x20;  ↓

Document

```



\---



\# Response Actions



Depending on permissions, licensing, device state, and platform support, Defender for Endpoint can provide response actions such as:



```text

Run antivirus scan

Collect investigation package

Isolate device

Restrict app execution

Initiate Live Response

Contain device

```



Response actions should be selected according to the incident and organisational procedures.



\---



\# Device Isolation



Device isolation can restrict network communication from a compromised endpoint while maintaining required communication with Defender services.



Conceptually:



```text

Compromised Endpoint

&#x20;      ↓

Device Isolation

&#x20;      ↓

Network Access Restricted

&#x20;      ↓

Security Investigation Continues

```



Isolation can have significant operational impact and should be used appropriately.



\---



\# Antivirus Scan



A Defender antivirus scan can be initiated remotely where supported.



Examples:



```text

Quick Scan

Full Scan

```



Scan results should be reviewed alongside other endpoint evidence rather than treated as the only indication of compromise.



\---



\# Live Response



Live Response provides authorised security analysts with remote investigation capabilities on supported onboarded devices.



Potential uses include:



```text

Investigating files

Collecting evidence

Running approved commands

Examining suspicious artefacts

Supporting remediation

```



Live Response is a privileged security capability and access should be tightly controlled.



\---



\# Vulnerability Management



Defender Vulnerability Management can provide information about:



```text

Software vulnerabilities

Security recommendations

Exposed devices

Missing updates

Configuration weaknesses

Software inventory

```



This supports proactive risk reduction before vulnerabilities are exploited.



\---



\# Vulnerability Workflow



```text

Asset

&#x20;  ↓

Software Inventory

&#x20;  ↓

Vulnerability Identified

&#x20;  ↓

Risk Prioritisation

&#x20;  ↓

Security Recommendation

&#x20;  ↓

Remediation

&#x20;  ↓

Validation

```



\---



\# Investigation vs Vulnerability Management



These address different parts of security operations.



```text

Defender XDR / EDR

&#x20;      ↓

What is happening now?



Vulnerability Management

&#x20;      ↓

What weaknesses could be exploited?

```



Both contribute to reducing organisational cyber risk.



\---



\# Defender and Azure Arc



Azure Arc and Microsoft Defender for Endpoint serve different purposes.



```text

Azure Arc

&#x20;  =

Hybrid resource management



Microsoft Defender for Endpoint

&#x20;  =

Endpoint security monitoring and response

```



A server can therefore be connected to Azure Arc and separately onboarded to Defender for Endpoint.



\---



\# Defender and Intune



Microsoft Intune provides endpoint management capabilities.



Defender for Endpoint provides endpoint detection and response.



Conceptually:



```text

Intune

&#x20; ↓

Configuration

Compliance

Endpoint Management



Defender for Endpoint

&#x20; ↓

Detection

Investigation

Response

```



The platforms can integrate to provide stronger endpoint security management.



\---



\# Troubleshooting Missing Device Telemetry



If a device appears in Defender but hunting queries return no recent activity, check:



```text

Device onboarding status

Last seen

Network connectivity

Defender services

Sensor health

Query time range

Correct device name

Whether the activity actually occurred

```



Start broad:



```kusto

DeviceInfo

| where Timestamp > ago(1d)

| summarize LastSeen=max(Timestamp) by DeviceName

| order by LastSeen desc

```



\---



\# No Results in Advanced Hunting



A query returning:



```text

No results

```



does not automatically mean Defender is broken.



Check:



```text

Time range

Table

Device

Field names

Activity type

Onboarding status

Last seen

```



Temporarily increase the time window during troubleshooting.



\---



\# Security Considerations



\- Apply least privilege.

\- Restrict Live Response access.

\- Protect device-isolation permissions.

\- Review custom detection modifications.

\- Validate exclusions before implementing them.

\- Avoid broad allowlists.

\- Monitor device health.

\- Document response actions.

\- Never commit credentials or secrets to GitHub.

\- Review privileged Defender roles regularly.



\---



\# Operational Checklist



```text

\[ ] Devices onboarded

\[ ] Devices reporting

\[ ] Defender sensor healthy

\[ ] Alerts reviewed

\[ ] Incidents triaged

\[ ] Advanced Hunting tested

\[ ] Custom detections enabled

\[ ] Detection exclusions reviewed

\[ ] Vulnerabilities reviewed

\[ ] Security recommendations reviewed

\[ ] Response permissions reviewed

\[ ] Device isolation tested appropriately

\[ ] Live Response permissions controlled

```



\---



\# Lessons Learned



\- Defender XDR provides detection, investigation, hunting, and response capabilities across Microsoft security telemetry.

\- Defender for Endpoint provides detailed endpoint telemetry used by Advanced Hunting.

\- Advanced Hunting can transform endpoint telemetry into actionable investigation evidence.

\- Hunting queries can become custom detections after they have been tested and tuned.

\- Legitimate administrative tools can produce behaviour that resembles attacker activity.

\- Detection exclusions should be narrow and evidence-based.

\- Device isolation and Live Response are powerful response capabilities and require appropriate access control.

\- Vulnerability management complements EDR by reducing weaknesses before exploitation.

\- Defender XDR and Microsoft Sentinel are complementary rather than interchangeable.

\- Endpoint investigations are stronger when process, network, authentication, file, registry, and timeline evidence are correlated.

