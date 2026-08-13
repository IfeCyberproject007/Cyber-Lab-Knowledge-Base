\# Microsoft Defender for Endpoint (MDE)



\## Overview



Microsoft Defender for Endpoint (MDE) is Microsoft's enterprise endpoint security platform for preventing, detecting, investigating, and responding to threats affecting endpoints and servers.



In my cyber lab, MDE is used to monitor Windows endpoints and servers, provide endpoint telemetry to Defender XDR, support Advanced Hunting, investigate suspicious activity, manage vulnerabilities, and perform endpoint response actions.



\---



\# Endpoint Security Architecture



```text

Windows 11

Windows Servers

Physical Endpoint

&#x20;     |

&#x20;     v

Microsoft Defender for Endpoint

&#x20;     |

&#x20;     +--> Endpoint Telemetry

&#x20;     |

&#x20;     +--> Alerts

&#x20;     |

&#x20;     +--> Device Timeline

&#x20;     |

&#x20;     +--> Vulnerability Data

&#x20;     |

&#x20;     +--> Response Actions

&#x20;     |

&#x20;     v

Microsoft Defender XDR

&#x20;     |

&#x20;     +--> Advanced Hunting

&#x20;     +--> Incidents

&#x20;     +--> Custom Detections

&#x20;     +--> Investigation

```



\---



\# MDE vs Microsoft Defender Antivirus



Microsoft Defender Antivirus and Microsoft Defender for Endpoint are related but are not the same thing.



```text

Microsoft Defender Antivirus

&#x20;       ↓

Antimalware protection

Scanning

Real-time protection



Microsoft Defender for Endpoint

&#x20;       ↓

EDR telemetry

Detection

Investigation

Advanced Hunting

Response

Vulnerability Management

```



Defender Antivirus can therefore operate as one security component within the wider Defender for Endpoint architecture.



\---



\# MDE vs Defender XDR



```text

Microsoft Defender for Endpoint

&#x20;       =

Endpoint security platform



Microsoft Defender XDR

&#x20;       =

Unified detection and response platform

```



MDE supplies endpoint security telemetry that can be correlated with other Microsoft security signals within Defender XDR.



\---



\# Endpoint Onboarding



Before an endpoint can provide MDE telemetry, it must be onboarded.



Conceptually:



```text

Endpoint

&#x20;  ↓

Onboarding Method

&#x20;  ↓

MDE Sensor

&#x20;  ↓

Microsoft Defender Service

&#x20;  ↓

Defender Portal

```



\---



\# Common Onboarding Methods



Depending on the environment and operating system, onboarding methods can include:



```text

Microsoft Intune

Microsoft Configuration Manager

Group Policy

Local Script

VDI onboarding

Server onboarding methods

```



The selected method should match the organisation's endpoint-management architecture.



\---



\# Verify Device Onboarding



After onboarding, verify the device in the Microsoft Defender portal.



Check:



```text

Device name

Operating system

Onboarding status

Last seen

Risk level

Exposure level

```



A device merely existing in inventory does not guarantee that it is currently reporting.



Always review:



```text

Last seen

```



\---



\# Device Inventory



Device Inventory provides a central view of endpoints known to Defender.



Useful fields include:



```text

Device Name

Operating System

Risk Level

Exposure Level

Last Seen

Tags

Onboarding Status

```



\---



\# Device Page



Opening a device provides investigation information such as:



```text

Overview

Alerts

Timeline

Security Recommendations

Software Inventory

Discovered Vulnerabilities

Logged-on Users

```



This provides a starting point for endpoint investigation.



\---



\# Device Timeline



The Device Timeline provides chronological activity from the endpoint.



Potential events include:



```text

Process execution

Network connections

Authentication

File activity

Registry changes

Security alerts

Defender activity

```



Example investigation:



```text

Failed Logon

&#x20;    ↓

Successful Logon

&#x20;    ↓

PowerShell

&#x20;    ↓

File Download

&#x20;    ↓

External Connection

```



The sequence can be more important than any single event.



\---



\# Advanced Hunting Telemetry



MDE telemetry can be queried using Advanced Hunting.



Important endpoint tables include:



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



\# Check Reporting Devices



```kusto

DeviceInfo

| where Timestamp > ago(1d)

| summarize LastSeen=max(Timestamp) by DeviceName

| order by LastSeen desc

```



This is useful when checking whether devices are providing recent telemetry.



\---



\# Process Investigation



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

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



\# Network Investigation



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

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



\# Logon Investigation



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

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



\# File Investigation



```kusto

DeviceFileEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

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



\# Registry Investigation



```kusto

DeviceRegistryEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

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



\# Endpoint Investigation Workflow



```text

Alert

&#x20;  ↓

Identify Device

&#x20;  ↓

Review Device Risk

&#x20;  ↓

Review Timeline

&#x20;  ↓

Identify User

&#x20;  ↓

Review Processes

&#x20;  ↓

Review Network Activity

&#x20;  ↓

Review Files

&#x20;  ↓

Review Registry

&#x20;  ↓

Determine Scope

&#x20;  ↓

Response

```



\---



\# Response Actions



Depending on licensing, permissions, operating system and device state, MDE can provide response capabilities such as:



```text

Run antivirus scan

Collect investigation package

Isolate device

Restrict application execution

Live Response

Containment actions

```



Response actions should be selected according to the investigation and organisational procedures.



\---



\# Antivirus Scan



Remote scanning can help validate an endpoint.



Common scan types include:



```text

Quick Scan

Full Scan

```



A clean antivirus scan does not automatically prove that an endpoint is uncompromised.



Other evidence should still be reviewed.



\---



\# Quick Scan



A Quick Scan focuses on common locations where malware is likely to be present.



Use it when:



```text

Initial malware validation is required

A security alert requires endpoint scanning

A quick health check is appropriate

```



\---



\# Full Scan



A Full Scan examines significantly more of the endpoint.



It can:



```text

Take longer

Use more system resources

Have greater user impact

```



The appropriate scan type depends on the incident.



\---



\# Device Isolation



Device isolation can restrict network communication from a potentially compromised endpoint.



Conceptually:



```text

Suspicious Device

&#x20;      ↓

Isolation

&#x20;      ↓

Network Communication Restricted

&#x20;      ↓

Defender Communication Maintained

&#x20;      ↓

Investigation Continues

```



\---



\# When Isolation May Be Appropriate



Examples include:



```text

Confirmed malware

Active command-and-control

Credential theft

Suspected lateral movement

Confirmed compromise

Ongoing attacker activity

```



Isolation can disrupt legitimate operations, so it should be performed according to approved incident-response procedures.



\---



\# Verify Isolation



After isolation:



```text

Confirm isolation status

Check Defender communication

Continue investigation

Document action

Monitor device

```



Do not forget to remove isolation when the endpoint has been remediated and approved for return to service.



\---



\# Live Response



Live Response provides authorised analysts with remote access to supported onboarded endpoints for investigation and remediation.



Potential uses include:



```text

Inspecting suspicious files

Collecting evidence

Reviewing system artefacts

Running approved commands

Supporting remediation

```



\---



\# Live Response Security



Live Response is highly privileged.



Apply:



```text

Least privilege

Role-based access control

Strong authentication

Audit review

Change documentation

```



Only authorised security personnel should have access.



\---



\# Investigation Package



MDE can collect an investigation package from supported endpoints.



This can provide useful forensic information for deeper investigation.



Potential information can include:



```text

Processes

Network information

System information

Security configuration

Persistence-related artefacts

Event information

```



The exact contents can vary.



\---



\# Automated Investigation and Remediation



MDE can provide Automated Investigation and Remediation capabilities depending on configuration and licensing.



Conceptually:



```text

Alert

&#x20;  ↓

Automated Investigation

&#x20;  ↓

Evidence Analysis

&#x20;  ↓

Remediation Action

&#x20;  ↓

Review

```



Automation should still be monitored and reviewed by security personnel.



\---



\# Device Risk



Device Risk represents Defender's assessment of security risk associated with a device.



Risk may be influenced by factors such as:



```text

Active alerts

Detected threats

Security incidents

Observed malicious behaviour

```



Risk should be used as one investigation signal rather than the sole basis for response.



\---



\# Exposure Level



Exposure relates more closely to weaknesses that could increase the likelihood or impact of compromise.



Examples include:



```text

Known vulnerabilities

Missing updates

Security misconfiguration

Exposed software

```



Therefore:



```text

Risk

&#x20;  ≠

Exposure

```



Both are useful but represent different security concepts.



\---



\# Vulnerability Management



MDE integrates with Defender Vulnerability Management capabilities.



Useful areas include:



```text

Security Recommendations

Software Inventory

Weaknesses

Vulnerable Devices

Exposure

```



This supports proactive remediation.



\---



\# MDE and Intune



MDE and Microsoft Intune can work together.



```text

Microsoft Intune

&#x20;      ↓

Configuration

Compliance

Security Policies

Device Management



Microsoft Defender for Endpoint

&#x20;      ↓

Threat Detection

EDR

Investigation

Response

```



Integration provides stronger endpoint-management and security visibility.



\---



\# MDE and Azure Arc



Azure Arc and MDE should not be confused.



```text

Azure Arc

&#x20;     ↓

Hybrid server management



MDE

&#x20;     ↓

Endpoint detection and response

```



A server may use both because they solve different problems.



\---



\# Troubleshooting Device Not Reporting



If an endpoint stops reporting:



```text

1\. Check Last Seen

2\. Confirm device is powered on

3\. Check network connectivity

4\. Check onboarding status

5\. Check Defender services

6\. Check sensor health

7\. Review endpoint security configuration

8\. Run Advanced Hunting validation

```



\---



\# Check Defender Services Locally



On Windows:



```powershell

Get-Service WinDefend

```



Check Microsoft Defender Antivirus status:



```powershell

Get-MpComputerStatus

```



Useful fields can include:



```text

AntivirusEnabled

RealTimeProtectionEnabled

AntivirusSignatureVersion

QuickScanAge

FullScanAge

```



\---



\# Update Security Intelligence



Where appropriate:



```powershell

Update-MpSignature

```



\---



\# Start Quick Scan



```powershell

Start-MpScan -ScanType QuickScan

```



\---



\# Start Full Scan



```powershell

Start-MpScan -ScanType FullScan

```



\---



\# Check Defender Preferences



```powershell

Get-MpPreference

```



This can help investigate configuration such as:



```text

Exclusions

Scan settings

Protection settings

```



\---



\# Review Exclusions



```powershell

Get-MpPreference |

Select-Object ExclusionPath,

&#x20;             ExclusionProcess,

&#x20;             ExclusionExtension

```



Unexpected exclusions should be investigated.



Attackers may attempt to create Defender exclusions to avoid detection.



\---



\# Hunting for Defender Exclusion Changes



Where the required telemetry is available:



```kusto

DeviceRegistryEvents

| where Timestamp > ago(1d)

| where RegistryKey contains "Windows Defender"

| where RegistryKey contains "Exclusions"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



\---



\# Troubleshooting No Hunting Results



If an endpoint exists but queries return nothing:



```text

Increase time range

Check DeviceName

Check correct table

Check Last Seen

Generate controlled test activity

Confirm device onboarding

```



Start with:



```kusto

DeviceInfo

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

```



Then move into the event tables.



\---



\# Endpoint Response Checklist



```text

\[ ] Alert reviewed

\[ ] Device identified

\[ ] User identified

\[ ] Device timeline reviewed

\[ ] Processes investigated

\[ ] Network activity investigated

\[ ] File activity investigated

\[ ] Registry activity investigated

\[ ] Scope determined

\[ ] Scan initiated if required

\[ ] Device isolated if required

\[ ] Investigation package collected if required

\[ ] Live Response used if authorised

\[ ] Remediation completed

\[ ] Device health validated

\[ ] Isolation removed when appropriate

\[ ] Incident documented

```



\---



\# Security Considerations



\- Restrict endpoint response permissions.

\- Apply least privilege.

\- Protect Live Response access.

\- Document device isolation.

\- Review Defender exclusions.

\- Monitor endpoints that stop reporting.

\- Keep security intelligence current.

\- Investigate unexpected security configuration changes.

\- Review privileged Defender roles.

\- Never store credentials or secrets in GitHub.



\---



\# Lessons Learned



\- Onboarding is only the beginning; endpoint health and Last Seen should also be monitored.

\- MDE provides much more than antivirus protection.

\- Device Timeline is valuable for reconstructing security activity.

\- Advanced Hunting allows process, network, logon, file, and registry activity to be correlated.

\- Device isolation can contain active threats but may significantly affect users and services.

\- Live Response is a powerful privileged investigation capability and should be tightly controlled.

\- A clean antivirus scan does not automatically prove that an endpoint is safe.

\- Defender exclusions should be reviewed because they can create security blind spots.

\- Azure Arc and MDE provide different capabilities and can coexist on the same server.

\- Endpoint response should follow investigation, containment, remediation, validation, and documentation.

