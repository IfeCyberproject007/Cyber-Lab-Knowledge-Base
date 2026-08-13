\# Azure Data Collection Rules (DCR)



\## Overview



Azure Data Collection Rules (DCRs) define what monitoring data Azure Monitor Agent collects, which resources the rule applies to, and where the collected data is sent.



In my lab, a DCR is used with Azure Monitor Agent on the RHEL Syslog collector to send Syslog events from network devices to a Log Analytics workspace for analysis in Microsoft Sentinel.



\---



\## Lab Architecture



```text

pfSense Firewall ───────┐

&#x20;                       │

Cisco Switch ───────────┼──> RHEL 9 Syslog Collector

&#x20;                       │          |

Network Devices ────────┘          | rsyslog

&#x20;                                  | Azure Arc

&#x20;                                  | AMA

&#x20;                                  |

&#x20;                                  v

&#x20;                        Data Collection Rule

&#x20;                                  |

&#x20;                      +-----------+-----------+

&#x20;                      |                       |

&#x20;                 Data Source             Destination

&#x20;                   Syslog              Log Analytics

&#x20;                      |                       |

&#x20;                      +-----------+-----------+

&#x20;                                  |

&#x20;                                  v

&#x20;                         Microsoft Sentinel

```



\---



\## Purpose



A Data Collection Rule determines:



```text

WHAT data is collected

&#x20;       +

WHERE it is collected from

&#x20;       +

WHERE the data is sent

```



For Syslog collection this includes:



\- Syslog facilities

\- Severity levels

\- Target machines

\- Log Analytics workspace

\- Azure Monitor Agent association



\---



\## Key Components



A DCR normally contains:



```text

Data Sources

Resources

Destinations

Data Flows

```



\### Data Sources



Defines the telemetry to collect.



Examples:



```text

Syslog

Windows Event Logs

Performance Counters

```



\### Resources



Defines the machines associated with the rule.



For a hybrid environment these can include:



```text

Azure Arc-enabled Windows Servers

Azure Arc-enabled Linux Servers

```



\### Destination



Defines where the collected telemetry is sent.



Example:



```text

Log Analytics Workspace

```



\---



\# Creating a DCR



In Azure:



```text

Azure Portal

→ Monitor

→ Data Collection Rules

→ Create

```



Provide:



```text

Rule Name

Subscription

Resource Group

Region

Platform Type

```



Use a descriptive name.



Example:



```text

DCR-RHEL-Syslog-Sentinel

```



\---



\# Add Resources



Under:



```text

Resources

```



select:



```text

Add resources

```



Choose the Azure Arc-enabled machine running the Azure Monitor Agent.



Example architecture:



```text

DCR

&#x20;|

&#x20;+--> RHEL Syslog Collector

```



\---



\## Important



Creating the DCR alone is not enough.



The required server must be associated with the rule.



Without the correct resource association:



```text

AMA Installed

&#x20;    +

DCR Exists

&#x20;    +

No Resource Association

&#x20;    =

No Expected Collection

```



\---



\# Configure Syslog Data Source



Add:



```text

Data source type: Linux Syslog

```



Configure the required facilities and severity levels.



\---



\# Syslog Facilities



Common facilities include:



| Facility | Typical Use |

|---|---|

| auth | Authentication |

| authpriv | Security/authentication |

| cron | Scheduled jobs |

| daemon | System daemons |

| kern | Kernel |

| mail | Mail services |

| syslog | Syslog service |

| user | User processes |

| local0-local7 | Custom/application/network devices |



The actual facility depends on the source configuration.



\---



\# Syslog Severity Levels



Syslog severity levels include:



| Severity | Meaning |

|---|---|

| Emergency | System unusable |

| Alert | Immediate action required |

| Critical | Critical condition |

| Error | Error condition |

| Warning | Warning condition |

| Notice | Significant normal condition |

| Informational | Informational message |

| Debug | Debug information |



Collecting every severity from every facility can create unnecessary ingestion volume.



\---



\# Selecting Facilities



The DCR should collect only the facilities required for the monitoring objective.



For example:



```text

local0

local1

local2

...

```



may be used by network devices depending on their Syslog configuration.



Always verify the actual facility being generated rather than assuming it.



\---



\# Destination



Configure:



```text

Destination Type:

Azure Monitor Logs

```



Select the appropriate:



```text

Log Analytics Workspace

```



The telemetry path then becomes:



```text

AMA

&#x20;↓

DCR

&#x20;↓

Log Analytics Workspace

```



\---



\# Resource Association



A DCR association links the rule to the monitored resource.



Check in Azure:



```text

Azure Monitor

→ Data Collection Rules

→ <DCR>

→ Resources

```



Confirm that the required Azure Arc-enabled machine appears.



\---



\# Check from the Arc Machine



You can also review:



```text

Azure Arc

→ Machines

→ <Server>

```



and confirm the relevant monitoring configuration and extensions.



\---



\# Verify AMA



Before troubleshooting the DCR, confirm that the Azure Monitor Agent extension is healthy.



Navigate to:



```text

Azure Arc

→ Machines

→ <Server>

→ Extensions

```



Look for:



```text

AzureMonitorLinuxAgent

```



and verify:



```text

Provisioning State: Succeeded

```



\---



\# Validate Local Syslog First



Before investigating the DCR, confirm the RHEL server is actually receiving logs.



Check rsyslog:



```bash

systemctl status rsyslog

```



Check port 514:



```bash

sudo ss -lunp | grep 514

```



TCP:



```bash

sudo ss -ltnp | grep 514

```



Capture traffic:



```bash

sudo tcpdump -i any port 514

```



\---



\# Check Local Log Files



Examples:



```bash

sudo tail -f /var/log/network/remote.log

```



or:



```bash

sudo tail -f /var/log/pfsense.log

```



If events are not present locally, troubleshooting Azure will not resolve the source problem.



\---



\# Validate rsyslog



```bash

sudo rsyslogd -N1

```



Then:



```bash

sudo systemctl status rsyslog

```



\---



\# Validate Log Analytics Ingestion



Query:



```kusto

Syslog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



\---



\# Check Hosts



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize Events=count() by HostName

| order by Events desc

```



\---



\# Check Facilities



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize Events=count() by Facility

| order by Events desc

```



This is useful when determining whether the expected Syslog facility is being collected.



\---



\# Check Severity



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize Events=count() by SeverityLevel

| order by Events desc

```



\---



\# Check Process Names



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize Events=count() by ProcessName

| order by Events desc

```



\---



\# pfSense Example



Firewall events can commonly be identified using:



```kusto

Syslog

| where TimeGenerated > ago(30m)

| where ProcessName == "filterlog"

| project

&#x20;   TimeGenerated,

&#x20;   HostName,

&#x20;   Facility,

&#x20;   SeverityLevel,

&#x20;   SyslogMessage

| order by TimeGenerated desc

```



\---



\# Troubleshooting No Data



Use this order:



```text

1\. Is the source device sending logs?

&#x20;            ↓

2\. Is RHEL receiving packets?

&#x20;            ↓

3\. Is rsyslog processing them?

&#x20;            ↓

4\. Are logs appearing locally?

&#x20;            ↓

5\. Is Azure Arc connected?

&#x20;            ↓

6\. Is AMA healthy?

&#x20;            ↓

7\. Is the DCR associated?

&#x20;            ↓

8\. Are correct facilities/severities selected?

&#x20;            ↓

9\. Is the correct workspace configured?

&#x20;            ↓

10\. Is data appearing in Log Analytics?

```



\---



\# Common Issue: Wrong Resource Association



Symptoms:



```text

Arc Connected

AMA Healthy

Local Logs Present

No Logs in Log Analytics

```



Check:



```text

DCR

→ Resources

```



Verify that the correct Arc-enabled server is associated.



\---



\# Common Issue: Wrong Facility



The network device may be generating:



```text

local4

```



while the DCR is configured to collect:



```text

local0

```



The result can be missing telemetry.



Check the incoming Syslog data and confirm the correct facility.



\---



\# Common Issue: Severity Filtering



If the DCR collects only:



```text

Error

Critical

Alert

Emergency

```



then informational firewall events will not be collected.



Verify that the configured severity matches the events you actually need.



\---



\# Common Issue: Wrong Workspace



A DCR can be functioning correctly while sending data to a different Log Analytics workspace.



Always verify:



```text

DCR

→ Destination

→ Log Analytics Workspace

```



\---



\# Cost Considerations



DCR configuration can affect ingestion volume.



For example:



```text

All Facilities

&#x20;      +

All Severity Levels

&#x20;      +

High-Volume Firewall

&#x20;      =

Potentially Large Ingestion Volume

```



Good practice includes:



\- Collect required telemetry only.

\- Avoid unnecessary debug logs.

\- Monitor ingestion volume.

\- Tune noisy sources.

\- Review Log Analytics usage.

\- Review Azure Cost Management.



\---



\# Security Considerations



\- Apply Azure RBAC to DCR management.

\- Restrict who can modify collection rules.

\- Monitor DCR configuration changes.

\- Protect the Log Analytics workspace.

\- Avoid unnecessary collection of sensitive information.

\- Review resource associations.

\- Remove obsolete DCRs.

\- Document production changes.



\---



\# Validation Checklist



```text

\[ ] Source device sending Syslog

\[ ] RHEL receiving port 514 traffic

\[ ] rsyslog running

\[ ] Local logs present

\[ ] Azure Arc connected

\[ ] AMA installed

\[ ] AMA extension healthy

\[ ] DCR exists

\[ ] Correct server associated

\[ ] Correct facilities selected

\[ ] Correct severity levels selected

\[ ] Correct Log Analytics workspace configured

\[ ] Syslog table receiving data

\[ ] Sentinel can query the telemetry

```



\---



\## Lessons Learned



\- A DCR can exist without actually collecting from the intended machine if the resource association is missing or incorrect.

\- Azure Arc connectivity and AMA health do not prove that the DCR is correctly configured.

\- Syslog facilities and severity levels should be verified against the actual source data.

\- `tcpdump` and local log files should be checked before troubleshooting Azure.

\- The destination workspace should always be verified when telemetry appears to be missing.

\- Collecting unnecessary facilities and severity levels can increase ingestion volume and noise.

\- DCR troubleshooting is easier when the telemetry pipeline is validated one stage at a time.

\- Successful data arrival in the `Syslog` table confirms that the collection pipeline has reached Log Analytics.

