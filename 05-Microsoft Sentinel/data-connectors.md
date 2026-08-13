\# Microsoft Sentinel Data Connectors



\## Overview



Data connectors allow Microsoft Sentinel to receive security telemetry from Microsoft services, Windows/Linux systems, network devices, cloud platforms, and third-party security products.



A data connector is therefore an important part of the telemetry pipeline:



```text

Log Source

&#x20;   ↓

Data Connector / Collection Method

&#x20;   ↓

Log Analytics Workspace

&#x20;   ↓

Microsoft Sentinel

```



\---



\# Purpose



Data connectors allow Sentinel to ingest telemetry from sources such as:



\- Microsoft Defender XDR

\- Microsoft Entra ID

\- Windows Security Events

\- Linux Syslog

\- Common Event Format (CEF)

\- Azure Activity

\- Microsoft 365

\- Firewalls

\- Network appliances

\- Third-party security products



\---



\# View Data Connectors



Navigate to:



```text

Microsoft Sentinel

→ Configuration

→ Data connectors

```



Depending on the current Sentinel portal experience, navigation names may vary slightly.



\---



\# Connector Health



When reviewing a connector, check:



```text

Connection status

Last data received

Configuration

Prerequisites

Associated workspace

Data types / tables

```



A connector appearing configured does not necessarily prove that current telemetry is being received.



Always validate the actual data.



\---



\# Microsoft Defender XDR



Microsoft Defender XDR can provide security telemetry and incidents from Microsoft security products.



Relevant endpoint Advanced Hunting tables include:



```text

DeviceProcessEvents

DeviceNetworkEvents

DeviceLogonEvents

DeviceFileEvents

DeviceRegistryEvents

DeviceEvents

```



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1h)

| take 20

```



\---



\# Windows Security Events



Windows Security Events can provide authentication and security auditing information.



Common events include:



```text

4624 - Successful logon

4625 - Failed logon

4672 - Special privileges assigned

4688 - Process created

4720 - User created

4740 - Account locked out

```



Example:



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| where EventID == 4625

| project

&#x20;   TimeGenerated,

&#x20;   Computer,

&#x20;   Account,

&#x20;   IpAddress

| order by TimeGenerated desc

```



\---



\# Syslog Connector



Linux systems and network devices can generate Syslog telemetry.



Lab architecture:



```text

pfSense / Cisco

&#x20;     |

&#x20;     | Syslog

&#x20;     v

RHEL Syslog Collector

&#x20;     |

&#x20;     | rsyslog

&#x20;     v

Azure Monitor Agent

&#x20;     |

&#x20;     v

Data Collection Rule

&#x20;     |

&#x20;     v

Log Analytics

&#x20;     |

&#x20;     v

Microsoft Sentinel

```



Standard Syslog events commonly appear in:



```text

Syslog

```



\---



\# Validate Syslog



```kusto

Syslog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



Count events:



```kusto

Syslog

| where TimeGenerated > ago(1h)

| count

```



\---



\# Common Event Format (CEF)



CEF provides a standard format for security products and network appliances.



Architecture:



```text

Security / Network Device

&#x20;       |

&#x20;       | CEF over Syslog

&#x20;       v

Linux Collector

&#x20;       |

&#x20;       v

Azure Monitor Agent

&#x20;       |

&#x20;       v

Log Analytics

&#x20;       |

&#x20;       v

Microsoft Sentinel

```



CEF data commonly appears in:



```text

CommonSecurityLog

```



\---



\# Validate CEF



```kusto

CommonSecurityLog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



Check vendors/products:



```kusto

CommonSecurityLog

| where TimeGenerated > ago(24h)

| summarize Events=count()

&#x20;   by DeviceVendor, DeviceProduct

| order by Events desc

```



\---



\# Syslog vs CEF



Do not treat Syslog and CEF as exactly the same thing.



```text

Syslog

&#x20;  =

Transport / logging protocol and message format family



CEF

&#x20;  =

Standardised security event format often transported using Syslog

```



Depending on configuration:



```text

Standard Syslog

&#x20;     ↓

Syslog table



CEF

&#x20;     ↓

CommonSecurityLog table

```



\---



\# Azure Activity



Azure Activity logs provide information about operations performed against Azure resources.



Example:



```kusto

AzureActivity

| where TimeGenerated > ago(24h)

| order by TimeGenerated desc

```



These logs can help investigate:



\- Resource creation

\- Resource deletion

\- Configuration changes

\- Administrative operations

\- Failed Azure operations



\---



\# Microsoft Entra ID



Microsoft Entra telemetry can provide information such as:



```text

Sign-in activity

Audit activity

Identity changes

Authentication events

```



Common tables can include:



```text

SigninLogs

AuditLogs

```



depending on licensing and connector configuration.



Example:



```kusto

SigninLogs

| where TimeGenerated > ago(24h)

| order by TimeGenerated desc

```



\---



\# Verify Data Before Building Detection Rules



Before creating an analytics rule:



```text

Connector

&#x20;  ↓

Table

&#x20;  ↓

Data

&#x20;  ↓

KQL

&#x20;  ↓

Analytics Rule

```



Always test the query manually first.



For example:



```kusto

SecurityEvent

| where EventID == 4625

| take 10

```



If this returns no data, creating an analytics rule based on it will not solve the ingestion problem.



\---



\# Check Latest Record



Syslog:



```kusto

Syslog

| summarize LastRecord=max(TimeGenerated)

```



Windows:



```kusto

SecurityEvent

| summarize LastRecord=max(TimeGenerated)

```



CEF:



```kusto

CommonSecurityLog

| summarize LastRecord=max(TimeGenerated)

```



This provides a quick indication of data recency.



\---



\# Check Data by Host



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by HostName

| order by Events desc

```



\---



\# Troubleshooting Connector Problems



Use:



```text

Is the source generating logs?

&#x20;          ↓

Is the source sending them?

&#x20;          ↓

Is the collector receiving them?

&#x20;          ↓

Is the agent healthy?

&#x20;          ↓

Is the DCR correct?

&#x20;          ↓

Is the workspace correct?

&#x20;          ↓

Is the expected table receiving data?

&#x20;          ↓

Is Sentinel querying that workspace?

```



\---



\# Troubleshooting Syslog



Check RHEL:



```bash

sudo tcpdump -i any port 514

```



Check rsyslog:



```bash

systemctl status rsyslog

```



Check local logs:



```bash

sudo tail -f /var/log/network/remote.log

```



Check Azure Arc:



```bash

azcmagent show

```



Then validate:



```kusto

Syslog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



\---



\# No Results



If the query returns:



```text

No results

```



do not immediately assume the connector is broken.



Check:



```text

Time range

Correct table

Correct workspace

Source actually generated events

DCR configuration

Agent health

Resource association

Field names

```



Temporarily increase the query range:



```kusto

Syslog

| where TimeGenerated > ago(1d)

| order by TimeGenerated desc

```



\---



\# Connector Security



Data connectors can provide highly sensitive security telemetry.



Apply:



\- Least privilege

\- Azure RBAC

\- Appropriate workspace permissions

\- Secure credential management

\- Managed identities where supported

\- Monitoring of connector changes

\- Appropriate log retention

\- Change documentation



Never store connector secrets, tokens, keys, or passwords in GitHub.



\---



\# Cost Considerations



Data connectors can affect Sentinel costs because they determine what telemetry enters the workspace.



High-volume sources can include:



```text

Firewall logs

Verbose Syslog

Windows Security Events

Network appliances

Cloud audit logs

```



Consider:



```text

Do we need this data?

Is the source excessively noisy?

Are we collecting unnecessary severity levels?

Is duplicate telemetry being ingested?

```



\---



\# Validation Checklist



```text

\[ ] Connector configured

\[ ] Correct workspace selected

\[ ] Source generating telemetry

\[ ] Collector receiving telemetry

\[ ] AMA healthy where required

\[ ] DCR correctly configured

\[ ] Correct resource associated

\[ ] Correct table receiving data

\[ ] Recent records visible

\[ ] KQL query tested

\[ ] No unnecessary duplicate ingestion

```



\---



\# Useful Queries



\## Syslog



```kusto

Syslog

| top 20 by TimeGenerated desc

```



\## CEF



```kusto

CommonSecurityLog

| top 20 by TimeGenerated desc

```



\## Windows



```kusto

SecurityEvent

| top 20 by TimeGenerated desc

```



\## Azure Activity



```kusto

AzureActivity

| top 20 by TimeGenerated desc

```



\---



\# Lessons Learned



\- A configured connector does not automatically prove that data is currently being ingested.

\- The actual destination table should always be checked.

\- Syslog and CEF may use the same transport path but produce different Sentinel tables.

\- KQL should be tested against real data before creating an analytics rule.

\- A wider time range can help determine whether ingestion has stopped or the original query window was simply too narrow.

\- Data connector troubleshooting should follow the telemetry from its original source to Log Analytics.

\- High-volume connectors should be reviewed for both security value and ingestion cost.

