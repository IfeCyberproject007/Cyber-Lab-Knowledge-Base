\# 🛡️ Cyber Lab Knowledge Base



A hands-on cybersecurity lab and technical knowledge base focused on security operations, detection engineering, threat hunting, vulnerability management, hybrid cloud monitoring, network security, and incident response.



This repository documents the technologies, configurations, commands, KQL queries, scripts, troubleshooting procedures, and lessons learned while building and operating my personal cyber security lab.



\---



\## 🔐 Security Notice



This repository documents a personal cybersecurity lab environment created for learning, testing, and portfolio purposes.



Sensitive information including credentials, public IP addresses, tenant identifiers, certificates, tokens, and other secrets has been removed or sanitised.



Any IP addresses, hostnames, usernames, and infrastructure details shown in examples are private lab addresses or illustrative values and should not be interpreted as production credentials or systems.



\---



\## 🎯 Lab Objectives



The environment was built to develop and demonstrate practical experience across:



\- Security monitoring and threat detection

\- Microsoft Defender XDR and Defender for Endpoint

\- Microsoft Sentinel SIEM

\- KQL threat hunting and detection engineering

\- Incident investigation and response

\- Vulnerability management

\- Azure Arc and hybrid infrastructure monitoring

\- Azure Monitor Agent and Data Collection Rules

\- Centralised Syslog collection

\- Network segmentation and firewall administration

\- Windows Server and Active Directory

\- Linux administration and security

\- PowerShell and Bash scripting

\- Security automation and troubleshooting



\---



\## 🏗️ Lab Architecture



The lab combines on-premises virtualised infrastructure, network segmentation, endpoint security, centralised logging, and Microsoft cloud security services.



!\[Cyber Lab Architecture](12-Images/architecture/cyber-lab-architecture.png)



\### Core Technologies



| Area | Technologies |

|---|---|

| Firewall | pfSense |

| Networking | Cisco Switching, VLANs, TCP/IP |

| Virtualisation | VMware ESXi / vSphere |

| Windows | Windows Server 2022, Windows 10/11 |

| Linux | Red Hat Enterprise Linux |

| Hybrid Management | Azure Arc |

| Log Collection | rsyslog, Azure Monitor Agent |

| SIEM | Microsoft Sentinel |

| EDR/XDR | Microsoft Defender for Endpoint, Defender XDR |

| Query Language | KQL |

| Automation | Sentinel Automation Rules, Logic Apps |

| Scripting | PowerShell, Bash |



\---



\## 📡 Security Monitoring Pipeline



Network and system telemetry is collected from the lab and forwarded into Microsoft Sentinel for centralised monitoring, detection, hunting, and investigation.



!\[pfSense to Microsoft Sentinel](12-Images/networking/pfsense-rsyslog-sentinel-flow.png)



Example flow:



```text

pfSense Firewall

&#x20;      ↓

RHEL Syslog Collector

&#x20;      ↓

rsyslog

&#x20;      ↓

Azure Monitor Agent

&#x20;      ↓

Data Collection Rule

&#x20;      ↓

Log Analytics Workspace

&#x20;      ↓

Microsoft Sentinel

&#x20;      ↓

Analytics • Hunting • Incidents • Automation

```



\---



\## 🔎 Detection \& Response



The lab includes custom security detections and investigation workflows using Microsoft Sentinel and Microsoft Defender XDR.



!\[Sentinel Detection Workflow](12-Images/sentinel/sentinel-detection-workflow.png)



Examples include:



\- Failed authentication detection

\- Excessive blocked firewall connections

\- Suspicious PowerShell activity

\- Endpoint process investigation

\- KQL threat hunting

\- Alert and incident investigation

\- Detection tuning and false-positive reduction

\- Automated email notification using Logic Apps



\---



\## 📁 Repository Structure



```text

Cyber-Lab-Knowledge-Base

│

├── 01-Linux

├── 02-Networking

├── 03-Windows Server

├── 04-Azure

├── 05-Microsoft Sentinel

├── 06-Microsoft Defender

├── 07-Powershell

├── 08-KQL

├── 09-Incident Response

├── 10-Scripts

├── 11-Troubleshooting

├── 12-Images

├── .gitignore

└── README.md

```



\### 01 — Linux



Linux administration and security reference material including:



\- Navigation and file management

\- Users and permissions

\- System services

\- Package management

\- rsyslog

\- Linux firewall administration



\### 02 — Networking



Networking concepts and practical configuration notes including:



\- TCP/IP and subnetting

\- Cisco switching

\- VLANs

\- pfSense

\- DNS and DHCP

\- tcpdump

\- Wireshark

\- Network troubleshooting



\### 03 — Windows Server



Windows Server administration including:



\- Active Directory

\- Users and groups

\- Group Policy

\- Event logs

\- Windows Firewall

\- Server troubleshooting



\### 04 — Azure



Hybrid cloud and monitoring technologies including:



\- Azure Arc

\- Azure Monitor Agent

\- Data Collection Rules

\- Log Analytics

\- Managed identities



\### 05 — Microsoft Sentinel



SIEM implementation and security operations including:



\- Data connectors

\- Syslog/CEF ingestion

\- Analytics rules

\- Incident management

\- Automation rules

\- Logic Apps

\- KQL investigations



\### 06 — Microsoft Defender



Endpoint and XDR security including:



\- Microsoft Defender for Endpoint

\- Defender XDR

\- Advanced Hunting

\- Custom detections

\- Vulnerability management

\- Investigation and remediation



\### 07 — PowerShell



PowerShell administration and security commands including:



\- Windows administration

\- Defender administration

\- Event log investigation

\- Network troubleshooting

\- Security investigation



\### 08 — KQL



Kusto Query Language reference and detection content including:



\- KQL fundamentals

\- Filtering and searching

\- Time-based queries

\- Defender Advanced Hunting

\- Microsoft Sentinel queries



\### 09 — Incident Response



Investigation and response documentation including:



\- Incident response process

\- Brute-force investigation

\- Compromised endpoint investigation

\- Evidence collection

\- Containment and remediation



\### 10 — Scripts



Reusable security and administration scripts organised into:



\- PowerShell

\- Linux / Bash

\- KQL



\### 11 — Troubleshooting



Practical troubleshooting procedures developed while operating the lab, including:



\- Azure Arc connectivity

\- DNS resolution

\- Security monitoring

\- Network and service troubleshooting



\### 12 — Images



Architecture and workflow diagrams supporting the documentation.



\---



\## 🧪 Example Defender Investigation



A custom Microsoft Defender detection was used to identify potentially suspicious PowerShell execution.



Investigation of the process tree showed legitimate PowerShell activity initiated by the Azure Connected Machine Agent.



This provided an opportunity to distinguish legitimate management activity from suspicious behaviour and tune the detection to reduce unnecessary alert noise.



!\[Defender PowerShell Investigation](12-Images/defender/defender-powershell-investigation.png)



\---



\## ☁️ Azure Arc \& Monitoring



On-premises systems are integrated with Azure services for hybrid management and security monitoring.



!\[Azure Arc Monitoring Architecture](12-Images/azure/azure-arc-monitoring-architecture.png)



The architecture demonstrates the relationship between:



\- On-premises infrastructure

\- Azure Arc

\- Azure Monitor Agent

\- Data Collection Rules

\- Log Analytics

\- Microsoft Sentinel

\- Microsoft Defender for Endpoint



\---



\## 🧠 Skills Demonstrated



This repository demonstrates hands-on experience with:



\*\*Security Operations\*\*

\- Alert triage

\- Threat detection

\- Incident investigation

\- Detection tuning

\- Security monitoring



\*\*Detection Engineering\*\*

\- KQL query development

\- Analytics rules

\- Custom detections

\- Threshold-based detection

\- False-positive reduction



\*\*Microsoft Security\*\*

\- Microsoft Defender XDR

\- Microsoft Defender for Endpoint

\- Microsoft Sentinel

\- Azure Monitor

\- Azure Arc

\- Log Analytics



\*\*Infrastructure \& Networking\*\*

\- pfSense

\- Cisco switching

\- VLAN segmentation

\- VMware ESXi

\- Windows Server

\- RHEL Linux

\- Syslog



\*\*Automation \& Scripting\*\*

\- PowerShell

\- Bash

\- KQL

\- Logic Apps



\---



\## 📚 Purpose



This repository serves as both a technical reference and a portfolio of practical cybersecurity work.



It is continuously developed as I build new lab scenarios, investigate security events, improve detections, troubleshoot infrastructure, and expand my knowledge of security operations and Microsoft security technologies.



\---



> \*\*Note:\*\* All examples are intended for authorised lab, defensive security, administration, and educational use.

