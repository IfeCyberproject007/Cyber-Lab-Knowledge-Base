\# Microsoft Sentinel



\## Overview



Microsoft Sentinel is a cloud-native Security Information and Event Management (SIEM) platform used to collect, analyse, detect, investigate, and respond to security threats.



In my cyber lab, Microsoft Sentinel provides centralised security monitoring across Windows servers, endpoints, Linux, firewall, and network telemetry.



\---



\## Lab Architecture



```text

                    CYBER LAB

                        |

        +---------------+---------------+

        |                               |

 Windows / Endpoints              Network Devices

        |                         pfSense / Cisco

        |                               |

        |                          Syslog / CEF

        |                               |

        |                               v

        |                     RHEL Syslog Collector

        |                               |

        |                         Azure Arc

        |                               |

        |                              AMA

        |                               |

        +---------------+---------------+

                        |

                        v

              Data Collection Rules

                        |

                        v

              Log Analytics Workspace

                        |

                        v

                Microsoft Sentinel

                        |

          +-------------+-------------+

          |                           |

     Analytics Rules              Hunting

          |

          v

        Alerts

          |

          v

       Incidents

          |

          v

    Automation Rules

          |

          v

   Logic Apps / Playbooks

          |

          v

 Email / Response Actions

```



\---



\## Main Sentinel Components



The main components used in the lab include:



```text

Log Analytics Workspace

Data Connectors

Analytics Rules

Incidents

Automation Rules

Playbooks

KQL

Workbooks

Hunting

```



\---



\# Log Analytics Workspace



Microsoft Sentinel uses a Log Analytics workspace to store and query security telemetry.



Example tables include:



```text

SecurityEvent

Syslog

CommonSecurityLog

DeviceLogonEvents

DeviceProcessEvents

DeviceNetworkEvents

```



Not every table originates directly from the same ingestion path, and table availability depends on the configured Microsoft services and connectors.



\---



\# Data Connectors



Data connectors integrate security data sources with Microsoft Sentinel.



Examples include:



```text

Windows Security Events

Microsoft Defender XDR

Microsoft Entra ID

Syslog

Common Event Format (CEF)

Azure Activity

Microsoft 365

```



In the lab, Syslog/CEF collection is particularly important for network security monitoring.



\---



\# Syslog Architecture



```text

pfSense / Cisco

      |

      | Syslog

      v

RHEL Collector

      |

      | rsyslog

      v

Azure Monitor Agent

      |

      v

Data Collection Rule

      |

      v

Log Analytics

      |

      v

Microsoft Sentinel

```



\---



\# CEF



Common Event Format (CEF) provides a standardised format for security events.



CEF data collected through the appropriate Sentinel integration commonly appears in:



```text

CommonSecurityLog

```



Standard Linux Syslog commonly appears in:



```text

Syslog

```



Always verify which table actually contains the telemetry.



\---



\# Kusto Query Language



Microsoft Sentinel uses Kusto Query Language (KQL) for querying and analysing telemetry.



Example:



```kusto

SecurityEvent

| where EventID == 4625

| project

    TimeGenerated,

    Computer,

    Account,

    IpAddress

| order by TimeGenerated desc

```



This searches for Windows failed-logon events.



\---



\# Basic Syslog Query



```kusto

Syslog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



\---



\# CEF Query



```kusto

CommonSecurityLog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



\---



\# Analytics Rules



Analytics rules automatically analyse telemetry for suspicious activity.



Basic workflow:



```text

Security Logs

     |

     v

KQL Query

     |

     v

Analytics Rule

     |

     v

Alert

     |

     v

Incident

```



Analytics rules can be:



```text

Scheduled

Near-real-time (NRT)

Microsoft Security

Anomaly-based

```



depending on the available Sentinel functionality and data source.



\---



\# Example Detection



Multiple failed authentication attempts:



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| where EventID == 4625

| summarize FailedAttempts=count()

    by Account, IpAddress, Computer

| where FailedAttempts > 5

```



The threshold should be tuned according to normal environment behaviour.



\---



\# Detection Tuning



A detection that technically works can still be operationally poor if it creates excessive noise.



Tuning can include:



```text

Threshold adjustments

Known benign IP exclusions

Service-account exclusions

Device exclusions

Time-window adjustments

Grouping

Additional contextual conditions

```



The objective is:



```text

Useful Signal

     >

Unnecessary Noise

```



\---



\# Alerts and Incidents



An analytics rule can generate an alert when its conditions are met.



Related alerts can then form a Sentinel incident.



```text

Detection

   ↓

Alert

   ↓

Incident

```



Incidents provide a central location for:



\- Investigation

\- Evidence review

\- Entity analysis

\- Severity assessment

\- Assignment

\- Status tracking

\- Response actions



\---



\# Incident Investigation



A basic investigation should answer:



```text

WHO?

User / Account



WHAT?

Activity / Detection



WHERE?

Device / Resource



WHERE FROM?

Source IP / Network



WHEN?

Timestamp



HOW?

Process / Authentication / Protocol



WHY?

Expected or suspicious?

```



\---



\# Automation Rules



Automation rules can perform actions when Sentinel incidents or alerts meet configured conditions.



Example:



```text

Incident Created

      |

      v

Automation Rule

      |

      +--> Change Severity

      |

      +--> Assign Owner

      |

      +--> Add Tag

      |

      +--> Run Playbook

```



\---



\# Logic Apps / Playbooks



Sentinel playbooks are built using Azure Logic Apps.



Example workflow:



```text

Sentinel Incident

       |

       v

Automation Rule

       |

       v

Playbook

       |

       v

Logic App

       |

       v

Email Notification

```



This can automate parts of the incident-response workflow.



\---



\# Hunting



Hunting queries allow analysts to proactively search telemetry without waiting for an alert.



Examples include hunting for:



```text

Suspicious PowerShell

Encoded commands

Remote logons

Unusual processes

Network connections

Persistence

Account manipulation

Defender exclusions

```



\---



\# Example PowerShell Hunt



Where Microsoft Defender XDR telemetry is available:



```kusto

DeviceProcessEvents

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| where ProcessCommandLine has\_any (

    "-EncodedCommand",

    "-ExecutionPolicy Bypass",

    "-WindowStyle Hidden",

    "DownloadString",

    "Invoke-WebRequest",

    "IEX",

    "FromBase64String"

)

| project

    Timestamp,

    DeviceName,

    InitiatingProcessAccountName,

    InitiatingProcessFileName,

    ProcessCommandLine

```



Queries should be tuned to the environment because legitimate administrative tools can generate similar activity.



\---



\# Incident Response Workflow



```text

Alert

  ↓

Validate

  ↓

Investigate

  ↓

Determine Scope

  ↓

Contain

  ↓

Remediate

  ↓

Recover

  ↓

Document

  ↓

Tune Detection

```



\---



\# Troubleshooting Sentinel



If a detection produces no results, troubleshoot from the data backwards.



```text

Is the source generating events?

            ↓

Are logs reaching the collector?

            ↓

Is AMA healthy?

            ↓

Is the DCR correct?

            ↓

Is data reaching Log Analytics?

            ↓

Is the correct table being queried?

            ↓

Is the query time range correct?

            ↓

Does the KQL return results?

            ↓

Is the Analytics Rule configured correctly?

```



\---



\# Useful Validation Queries



\## Syslog



```kusto

Syslog

| where TimeGenerated > ago(1h)

| count

```



\## CEF



```kusto

CommonSecurityLog

| where TimeGenerated > ago(1h)

| count

```



\## Windows Security Events



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| count

```



\## Failed Logons



```kusto

SecurityEvent

| where EventID == 4625

| top 20 by TimeGenerated desc

```



\---



\# Cost Considerations



Microsoft Sentinel cost is influenced significantly by the volume and type of data being ingested and analysed.



High-volume sources such as firewall logs can create substantial telemetry.



Consider:



```text

What logs are required?

Which facilities are required?

Which severity levels are useful?

Is the source excessively noisy?

Is the same data being collected twice?

```



Logic App/playbook executions can also have associated Azure consumption costs depending on the configuration and plan.



\---



\# Security Considerations



\- Apply least privilege through Azure RBAC.

\- Restrict modification of analytics rules.

\- Protect the Log Analytics workspace.

\- Review automation permissions.

\- Secure Logic App connections.

\- Use managed identities where appropriate.

\- Protect credentials and secrets.

\- Never commit secrets or tokens to GitHub.

\- Review detection exclusions regularly.

\- Document rule changes.



\---



\# Operational Checklist



```text

\[ ] Data connectors healthy

\[ ] Log sources reporting

\[ ] AMA healthy

\[ ] DCR associations correct

\[ ] Log Analytics receiving data

\[ ] Analytics rules enabled

\[ ] Detection queries tested

\[ ] Incident creation validated

\[ ] Automation rules enabled

\[ ] Playbooks operational

\[ ] Notification actions tested

\[ ] No excessive alert noise

\[ ] Costs reviewed

```



\---



\# Lessons Learned



\- A Sentinel analytics rule cannot detect telemetry that is not being ingested.

\- Log Analytics should be checked before troubleshooting the analytics rule itself.

\- A query returning no results does not automatically mean the detection is broken.

\- Query time range is important during testing.

\- Detection tuning is essential for reducing false positives and alert fatigue.

\- Syslog and CEF data may appear in different tables.

\- Analytics rules, automation rules, and playbooks perform different functions.

\- Incidents themselves should not be confused with the underlying ingestion and automation costs.

\- Testing the complete workflow from telemetry generation to notification provides better assurance than validating each component in isolation.

