\# Security \& Administration Scripts



\## Overview



This folder contains reusable scripts and security queries developed and used throughout the Cyber Lab environment.



The scripts support common Security Operations, system administration, troubleshooting, monitoring, and threat investigation tasks across Windows, Linux, Microsoft Defender XDR, and Microsoft Sentinel.



The collection includes:



\- PowerShell scripts for Windows and Microsoft Defender administration

\- Bash scripts for Linux system and network troubleshooting

\- KQL queries for security monitoring, threat hunting, and detection



\---



\# Folder Structure



```text

10-Scripts/

│

├── README.md

│

├── Powershell/

│   ├── defender-health-check.ps1

│   ├── network-diagnostics.ps1

│   ├── windows-security-check.ps1

│   └── collect-security-events.ps1

│

├── Linux/

│   ├── syslog-health-check.sh

│   ├── network-diagnostics.sh

│   └── service-health-check.sh

│

└── KQL/

&#x20;   ├── failed-logons.kql

&#x20;   ├── suspicious-powershell.kql

&#x20;   └── blocked-connections.kql

```



\---



\# PowerShell Scripts



The `Powershell` folder contains Windows administration and security scripts.



These scripts are designed to assist with:



```text

Microsoft Defender health checks

Windows security validation

Network troubleshooting

Security event collection

Incident investigation

Endpoint troubleshooting

```



\---



\## defender-health-check.ps1



Checks important Microsoft Defender Antivirus configuration and health information.



Examples include:



```text

Antivirus status

Real-time protection

Behaviour monitoring

Tamper Protection

Security intelligence version

Security intelligence update time

```



This can be useful during endpoint investigation and post-remediation validation.



\---



\## network-diagnostics.ps1



Collects common Windows networking information.



Examples include:



```text

IP configuration

DNS configuration

Default gateway

Network adapters

Routing information

Active connections

Listening ports

Connectivity tests

```



This can assist with troubleshooting endpoint connectivity and investigating unusual network behaviour.



\---



\## windows-security-check.ps1



Performs a basic Windows security configuration review.



Examples include:



```text

Microsoft Defender status

Windows Firewall status

Local administrators

Defender exclusions

Recent security events

System information

```



The script is intended as a quick investigation and security-validation aid rather than a complete security audit.



\---



\## collect-security-events.ps1



Collects selected Windows security events that may be useful during incident investigation.



Examples include:



```text

Successful logons

Failed logons

Privileged logons

Account creation

Group membership changes

Process creation

```



Event availability depends on the auditing configuration of the Windows system.



\---



\# Linux Scripts



The `Linux` folder contains Bash scripts used for Linux administration, monitoring, and troubleshooting.



They were designed around tasks performed on the RHEL Syslog server used within the lab.



\---



\## syslog-health-check.sh



Checks the health of the Syslog infrastructure.



Examples include:



```text

rsyslog service status

Syslog listening ports

Recent Syslog messages

Firewall configuration

Network connectivity

```



This is useful when troubleshooting log ingestion into Microsoft Sentinel.



\---



\## network-diagnostics.sh



Collects common Linux networking information.



Examples include:



```text

Network interfaces

IP addresses

Routing table

DNS configuration

Listening ports

NetworkManager status

Connectivity

```



\---



\## service-health-check.sh



Checks important Linux services and system health information.



Examples include:



```text

Failed services

Running services

System uptime

Disk utilisation

Memory utilisation

Recent system errors

```



\---



\# KQL Queries



The `KQL` folder contains reusable Kusto Query Language queries for Microsoft Defender XDR and Microsoft Sentinel.



These queries support:



```text

Threat hunting

Security monitoring

Incident investigation

Detection engineering

Environment scoping

Detection tuning

```



\---



\## failed-logons.kql



Identifies failed authentication activity.



Potential uses include:



```text

Brute-force investigation

Account investigation

Remote-access monitoring

Authentication baselining

```



\---



\## suspicious-powershell.kql



Identifies PowerShell executions containing command-line characteristics that may require investigation.



Examples include:



```text

Encoded commands

ExecutionPolicy Bypass

Hidden execution

Invoke-WebRequest

DownloadString

IEX

FromBase64String

```



These indicators are not automatically malicious and should be investigated in context.



\---



\## blocked-connections.kql



Analyses blocked firewall connections collected through Syslog.



The query can help identify:



```text

Repeated blocked connections

High-volume source IP addresses

Potential scanning

Misconfigured devices

Unusual network activity

```



\---



\# Script Usage



Scripts should be reviewed before execution.



PowerShell example:



```powershell

.\\defender-health-check.ps1

```



Linux example:



```bash

chmod +x syslog-health-check.sh

./syslog-health-check.sh

```



KQL queries can be used within supported environments such as:



```text

Microsoft Defender XDR Advanced Hunting

Microsoft Sentinel Logs

Azure Log Analytics

```



The exact tables and fields available depend on the data source and environment.



\---



\# Administrative Privileges



Some commands may require elevated privileges.



PowerShell scripts may require:



```text

Run as Administrator

```



Linux scripts may require:



```bash

sudo

```



Only use elevated privileges where required.



\---



\# Security Considerations



Before using any script:



1\. Review and understand the code.

2\. Confirm that the script is appropriate for the target environment.

3\. Test changes in a lab or controlled environment where possible.

4\. Avoid hard-coding passwords, API keys, tokens, or other secrets.

5\. Use least privilege.

6\. Preserve evidence before making destructive changes during an incident.

7\. Validate results before taking remediation action.



\---



\# Environment-Specific Values



Some scripts and queries may contain placeholders such as:



```text

<DEVICE>

<USER>

<REMOTE-IP>

<SOURCE-IP>

<DOMAIN>

<SHA256>

```



Replace these values with the appropriate investigation data before use.



\---



\# Detection Philosophy



Security queries within this repository are designed to identify activity that requires investigation.



For example:



```text

PowerShell

&#x20;       ≠

Automatically Malicious

```



Instead:



```text

Detection

&#x20;   ↓

Investigation

&#x20;   ↓

Context

&#x20;   ↓

Correlation

&#x20;   ↓

Classification

```



Detection results should be correlated with additional evidence such as:



```text

Authentication

Process activity

Network activity

File activity

Registry activity

Firewall logs

User context

Device role

```



\---



\# Lab Environment



These scripts support a cybersecurity lab incorporating technologies such as:



```text

Microsoft Defender XDR

Microsoft Defender for Endpoint

Microsoft Sentinel

Azure Arc

Azure Monitor Agent

Log Analytics

Windows Server

Windows 11

RHEL Linux

pfSense

Cisco networking

Syslog

CEF

VMware ESXi

```



The scripts provide reusable operational references for security monitoring, troubleshooting, threat hunting, and incident response.



\---



\# Disclaimer



These scripts are provided for:



```text

Educational use

Cybersecurity lab environments

Security administration

Defensive security testing

Authorised troubleshooting

```



Always review and test scripts before using them in production environments.

