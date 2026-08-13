\# Azure Log Analytics Workspace



\## Overview



Azure Log Analytics is used to collect, store, and query telemetry from Azure and hybrid resources.



Microsoft Sentinel uses a Log Analytics workspace as the underlying data platform for security monitoring and investigation.



In my lab, the workspace receives telemetry from Azure Arc-enabled systems and network-device Syslog collected through the RHEL Syslog server and Azure Monitor Agent.



\---



\## Lab Architecture



```text

pfSense / Cisco

&#x20;     |

&#x20;     | Syslog

&#x20;     v

RHEL Syslog Collector

&#x20;     |

&#x20;     | Azure Arc

&#x20;     | Azure Monitor Agent

&#x20;     v

Data Collection Rule

&#x20;     |

&#x20;     v

Log Analytics Workspace

&#x20;     |

&#x20;     v

Microsoft Sentinel

&#x20;     |

&#x20;     +--> Analytics Rules

&#x20;     +--> Alerts

&#x20;     +--> Incidents

&#x20;     +--> Automation

```



\---



\# Open Log Analytics



Azure Portal:



```text

Log Analytics workspaces

→ <Workspace>

→ Logs

```



Alternatively:



```text

Microsoft Sentinel

→ <Workspace>

→ Logs

```



\---



\# Basic KQL



Return a sample of records:



```kusto

Syslog

| take 10

```



\---



\# Check Recent Syslog



```kusto

Syslog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



\---



\# Count Syslog Events



```kusto

Syslog

| where TimeGenerated > ago(1h)

| count

```



\---



\# Check Source Hosts



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize Events=count() by HostName

| order by Events desc

```



This is useful for confirming which systems are contributing logs.



\---



\# Check Syslog Facilities



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize Events=count() by Facility

| order by Events desc

```



\---



\# Check Severity Levels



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



For pfSense firewall events, a common process is:



```text

filterlog

```



\---



\# pfSense Firewall Logs



```kusto

Syslog

| where TimeGenerated > ago(1h)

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



\# Search for an IP Address



```kusto

Syslog

| where TimeGenerated > ago(24h)

| where SyslogMessage contains "192.0.2.10"

| order by TimeGenerated desc

```



Replace the example IP with the address being investigated.



\---



\# Search Syslog Messages



```kusto

Syslog

| where TimeGenerated > ago(24h)

| where SyslogMessage contains "block"

| project TimeGenerated, HostName, ProcessName, SyslogMessage

```



\---



\# Ingestion Volume by Hour



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by bin(TimeGenerated, 1h)

| order by TimeGenerated asc

```



This helps identify spikes in log volume.



\---



\# Ingestion by Host



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by HostName

| order by Events desc

```



\---



\# Ingestion by Process



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by ProcessName

| order by Events desc

```



This can help identify noisy sources.



\---



\# Heartbeat



Where applicable, the `Heartbeat` table can provide information about monitored resources reporting to the workspace.



```kusto

Heartbeat

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



\---



\# Latest Heartbeat by Computer



```kusto

Heartbeat

| summarize LastHeartbeat=max(TimeGenerated) by Computer

| order by LastHeartbeat desc

```



\---



\# Check a Specific Server



```kusto

Heartbeat

| where Computer =\~ "server01"

| summarize LastHeartbeat=max(TimeGenerated)

```



Replace:



```text

server01

```



with the required server.



\---



\# Security Events



If Windows Security Events are being collected into the `SecurityEvent` table:



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| take 20

```



\---



\# Failed Windows Logons



```kusto

SecurityEvent

| where EventID == 4625

| project

&#x20;   TimeGenerated,

&#x20;   Computer,

&#x20;   Account,

&#x20;   IpAddress

| order by TimeGenerated desc

```



\---



\# Multiple Failed Logons



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| where EventID == 4625

| summarize FailedAttempts=count()

&#x20;   by Account, IpAddress, Computer

| where FailedAttempts > 5

| order by FailedAttempts desc

```



Thresholds should be tuned according to normal environment behaviour.



\---



\# Check Available Tables



From the Logs interface, review the schema pane to see which tables currently contain data.



Common security/monitoring tables can include:



```text

Syslog

SecurityEvent

Heartbeat

AzureActivity

CommonSecurityLog

```



Availability depends on the configured connectors and collection methods.



\---



\# Syslog vs CommonSecurityLog



It is important to know which table is receiving the data.



Standard Linux Syslog commonly appears in:



```text

Syslog

```



CEF-formatted security events collected through the appropriate Sentinel integration commonly appear in:



```text

CommonSecurityLog

```



Do not assume that all network-device logs will appear in the same table.



\---



\# Check CEF Data



If CEF ingestion is configured:



```kusto

CommonSecurityLog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



\---



\# CEF Sources



```kusto

CommonSecurityLog

| where TimeGenerated > ago(24h)

| summarize Events=count() by DeviceVendor, DeviceProduct

| order by Events desc

```



\---



\# Check Data Recency



A useful test:



```kusto

Syslog

| summarize LastRecord=max(TimeGenerated)

```



If the last record is significantly older than expected, investigate the ingestion pipeline.



\---



\# Check Last Record by Host



```kusto

Syslog

| summarize LastRecord=max(TimeGenerated) by HostName

| order by LastRecord desc

```



\---



\# Troubleshooting Missing Logs



Follow the telemetry path:



```text

Source Device

&#x20;    ↓

Network

&#x20;    ↓

RHEL

&#x20;    ↓

rsyslog

&#x20;    ↓

Azure Arc

&#x20;    ↓

AMA

&#x20;    ↓

DCR

&#x20;    ↓

Log Analytics

&#x20;    ↓

Sentinel

```



\---



\## Step 1 - Verify Source



Confirm that the network device is configured to send logs to the correct:



```text

Destination IP

Port

Protocol

```



\---



\## Step 2 - Verify RHEL Receives Traffic



```bash

sudo tcpdump -i any port 514

```



\---



\## Step 3 - Verify Local Logs



```bash

sudo tail -f /var/log/network/remote.log

```



or:



```bash

sudo tail -f /var/log/pfsense.log

```



\---



\## Step 4 - Verify Azure Arc



```bash

azcmagent show

```



\---



\## Step 5 - Verify AMA



Check:



```text

Azure Arc

→ Machine

→ Extensions

```



Confirm the Azure Monitor Agent is healthy.



\---



\## Step 6 - Verify DCR



Check:



```text

Correct Resource Association

Correct Syslog Facility

Correct Severity

Correct Workspace

```



\---



\## Step 7 - Query Log Analytics



```kusto

Syslog

| where TimeGenerated > ago(30m)

| order by TimeGenerated desc

```



\---



\# No Results Does Not Always Mean Failure



If a query returns:



```text

No results

```



check:



\- Time range

\- Table name

\- Hostname

\- Field names

\- Data source

\- DCR

\- Agent health

\- Whether events were actually generated



For troubleshooting, temporarily increasing the query window can help.



Example:



```kusto

Syslog

| where TimeGenerated > ago(1d)

| order by TimeGenerated desc

```



Once data is confirmed, reduce the time range again.



\---



\# Cost and Ingestion



Log Analytics and Sentinel costs can be affected by data ingestion volume.



High-volume sources can include:



```text

Firewalls

Network devices

Verbose Syslog

Debug logs

Windows Security Events

```



Useful checks include:



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by HostName

| order by Events desc

```



and:



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by ProcessName

| order by Events desc

```



These queries identify event volume, although event count is not the same as billable data size.



\---



\# Security Considerations



\- Apply RBAC to the workspace.

\- Limit unnecessary administrative access.

\- Protect sensitive log data.

\- Configure appropriate retention.

\- Monitor workspace configuration changes.

\- Avoid ingesting unnecessary high-volume telemetry.

\- Regularly review DCRs and data connectors.

\- Never store workspace secrets or credentials in GitHub.

\- Document major configuration changes.



\---



\# Quick Validation Queries



\## Syslog



```kusto

Syslog

| where TimeGenerated > ago(1h)

| count

```



\## Latest Syslog



```kusto

Syslog

| top 10 by TimeGenerated desc

```



\## Hosts



```kusto

Syslog

| summarize Events=count() by HostName

```



\## Heartbeat



```kusto

Heartbeat

| summarize LastHeartbeat=max(TimeGenerated) by Computer

```



\## Windows Failed Logons



```kusto

SecurityEvent

| where EventID == 4625

| top 20 by TimeGenerated desc

```



\## CEF



```kusto

CommonSecurityLog

| top 20 by TimeGenerated desc

```



\---



\# Lessons Learned



\- Log Analytics should be checked before assuming a Sentinel analytics rule is faulty.

\- A `No results` response may simply mean the query time range is too narrow.

\- `Syslog`, `SecurityEvent`, and `CommonSecurityLog` contain different types of telemetry.

\- Checking the latest record timestamp is a quick way to identify stalled ingestion.

\- Event count helps identify noisy sources, but it should not be treated as the exact billable data volume.

\- Troubleshooting should start at the original log source and follow the telemetry pipeline toward Azure.

\- Successful ingestion into Log Analytics provides the foundation for Microsoft Sentinel detections, investigations, and automation.

