\# Microsoft Sentinel KQL Query Library



\## Overview



This page contains reusable KQL queries for Microsoft Sentinel and Log Analytics.



The focus is on common security investigation and validation tasks using tables such as:



```text

SecurityEvent

Syslog

CommonSecurityLog

Heartbeat

AzureActivity

```



These queries should be adapted to the environment, available connectors, and actual table schemas.



\---



\# 1. Check Recent Security Events



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| top 20 by TimeGenerated desc

```



\---



\# 2. Failed Windows Logons



Event ID:



```text

4625

```



Query:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

| project

    TimeGenerated,

    Computer,

    Account,

    IpAddress

| order by TimeGenerated desc

```



\---



\# 3. Successful Windows Logons



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4624

| project

    TimeGenerated,

    Computer,

    Account,

    IpAddress,

    LogonType

| order by TimeGenerated desc

```



\---



\# 4. Failed Logons by Account



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

| summarize FailedAttempts=count() by Account

| order by FailedAttempts desc

```



\---



\# 5. Failed Logons by Source IP



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

| summarize FailedAttempts=count() by IpAddress

| order by FailedAttempts desc

```



\---



\# 6. Failed Logons by Account, IP and Device



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

| summarize

    FailedAttempts=count(),

    FirstSeen=min(TimeGenerated),

    LastSeen=max(TimeGenerated)

    by Account, IpAddress, Computer

| order by FailedAttempts desc

```



\---



\# 7. Threshold-Based Failed Logon Detection



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| where EventID == 4625

| summarize

    FailedAttempts=count(),

    FirstSeen=min(TimeGenerated),

    LastSeen=max(TimeGenerated)

    by Account, IpAddress, Computer

| where FailedAttempts > 5

| order by FailedAttempts desc

```



Thresholds should be tuned to normal environment behaviour.



\---



\# 8. Account Lockouts



Event ID:



```text

4740

```



Query:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4740

| project

    TimeGenerated,

    Computer,

    Account

| order by TimeGenerated desc

```



\---



\# 9. User Account Created



```kusto

SecurityEvent

| where TimeGenerated > ago(7d)

| where EventID == 4720

| project

    TimeGenerated,

    Computer,

    Account,

    SubjectAccount

| order by TimeGenerated desc

```



Field availability may vary, so check the schema if a column is unavailable.



\---



\# 10. User Account Deleted



```kusto

SecurityEvent

| where TimeGenerated > ago(7d)

| where EventID == 4726

| project

    TimeGenerated,

    Computer,

    Account

| order by TimeGenerated desc

```



\---



\# 11. Privileged Logon



Event ID:



```text

4672

```



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4672

| project

    TimeGenerated,

    Computer,

    Account

| order by TimeGenerated desc

```



This event should be investigated in context rather than treated as malicious on its own.



\---



\# 12. Security Log Cleared



Event ID:



```text

1102

```



```kusto

SecurityEvent

| where TimeGenerated > ago(7d)

| where EventID == 1102

| project

    TimeGenerated,

    Computer,

    Account

| order by TimeGenerated desc

```



Unexpected audit-log clearing deserves investigation.



\---



\# 13. Process Creation Events



If process creation auditing is collected:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4688

| top 50 by TimeGenerated desc

```



Inspect available fields before building a production query around them.



\---



\# 14. Check Recent Syslog



```kusto

Syslog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



\---



\# 15. Count Syslog Events



```kusto

Syslog

| where TimeGenerated > ago(1h)

| count

```



\---



\# 16. Syslog by Host



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by HostName

| order by Events desc

```



Useful for identifying which systems are contributing logs.



\---



\# 17. Syslog by Process



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by ProcessName

| order by Events desc

```



This can help identify noisy sources.



\---



\# 18. Syslog by Severity



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by SeverityLevel

| order by Events desc

```



\---



\# 19. Syslog by Facility



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by Facility

| order by Events desc

```



Useful when validating Data Collection Rule facility configuration.



\---



\# 20. Latest Syslog Record



```kusto

Syslog

| summarize LastRecord=max(TimeGenerated)

```



\---



\# 21. Latest Syslog by Host



```kusto

Syslog

| summarize LastRecord=max(TimeGenerated) by HostName

| order by LastRecord desc

```



\---



\# 22. Syslog Volume by Hour



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count()

    by bin(TimeGenerated, 1h)

| order by TimeGenerated asc

```



This is useful for identifying spikes in log volume.



\---



\# 23. pfSense Firewall Logs



pfSense firewall events can commonly be identified by:



```text

filterlog

```



Query:



```kusto

Syslog

| where TimeGenerated > ago(1h)

| where ProcessName == "filterlog"

| project

    TimeGenerated,

    HostName,

    Facility,

    SeverityLevel,

    SyslogMessage

| order by TimeGenerated desc

```



\---



\# 24. pfSense Blocked Connections



```kusto

Syslog

| where TimeGenerated > ago(1h)

| where ProcessName == "filterlog"

| where SyslogMessage contains ",block,"

| project

    TimeGenerated,

    HostName,

    SyslogMessage

| order by TimeGenerated desc

```



Always validate the actual pfSense log format before relying on field positions or string parsing.



\---



\# 25. Excessive Blocked Connections



Example threshold logic:



```kusto

Syslog

| where TimeGenerated > ago(30m)

| where ProcessName == "filterlog"

| where SyslogMessage contains ",block,"

| extend Parts = split(SyslogMessage, ",")

| extend SourceIP = tostring(Parts\[18])

| where isnotempty(SourceIP)

| summarize BlockedConnections=count() by SourceIP

| where BlockedConnections >= 150

| order by BlockedConnections desc

```



Important:



```text

Array positions depend on the actual pfSense filterlog format.

```



Always inspect raw messages before assuming `Parts\[18]` is the correct source-IP field.



\---



\# 26. Exclude Known Benign Sources



Example:



```kusto

Syslog

| where TimeGenerated > ago(30m)

| where ProcessName == "filterlog"

| where SyslogMessage contains ",block,"

| extend Parts = split(SyslogMessage, ",")

| extend SourceIP = tostring(Parts\[18])

| where SourceIP !in (

    "192.0.2.1",

    "198.51.100.10"

)

| summarize BlockedConnections=count() by SourceIP

| where BlockedConnections >= 150

| order by BlockedConnections desc

```



Use placeholder/example IPs in documentation rather than real internal addresses.



\---



\# 27. Search Syslog for an IP



```kusto

Syslog

| where TimeGenerated > ago(24h)

| where SyslogMessage contains "<IP-ADDRESS>"

| order by TimeGenerated desc

```



\---



\# 28. Search Syslog for a Keyword



```kusto

Syslog

| where TimeGenerated > ago(24h)

| where SyslogMessage contains "<KEYWORD>"

| project

    TimeGenerated,

    HostName,

    ProcessName,

    SyslogMessage

| order by TimeGenerated desc

```



\---



\# 29. Check CEF Data



```kusto

CommonSecurityLog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



\---



\# 30. CEF by Vendor/Product



```kusto

CommonSecurityLog

| where TimeGenerated > ago(24h)

| summarize Events=count()

    by DeviceVendor, DeviceProduct

| order by Events desc

```



\---



\# 31. Latest CEF Record



```kusto

CommonSecurityLog

| summarize LastRecord=max(TimeGenerated)

```



\---



\# 32. CEF by Source IP



Depending on the source schema:



```kusto

CommonSecurityLog

| where TimeGenerated > ago(24h)

| summarize Events=count() by SourceIP

| order by Events desc

```



Confirm the field names present in the actual data source.



\---



\# 33. Check Heartbeat



```kusto

Heartbeat

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



\---



\# 34. Latest Heartbeat by Computer



```kusto

Heartbeat

| summarize LastHeartbeat=max(TimeGenerated)

    by Computer

| order by LastHeartbeat desc

```



\---



\# 35. Check a Specific Server



```kusto

Heartbeat

| where Computer =\~ "<SERVER-NAME>"

| summarize LastHeartbeat=max(TimeGenerated)

```



\---



\# 36. Stale Heartbeat



```kusto

Heartbeat

| summarize LastHeartbeat=max(TimeGenerated)

    by Computer

| extend TimeSinceLastHeartbeat = now() - LastHeartbeat

| order by TimeSinceLastHeartbeat desc

```



A stale heartbeat is a clue, not automatic proof that an agent or machine is broken.



\---



\# 37. Azure Activity



```kusto

AzureActivity

| where TimeGenerated > ago(24h)

| order by TimeGenerated desc

```



\---



\# 38. Failed Azure Operations



```kusto

AzureActivity

| where TimeGenerated > ago(24h)

| where ActivityStatusValue =\~ "Failure"

| project

    TimeGenerated,

    OperationNameValue,

    ResourceGroup,

    Resource,

    Caller,

    ActivityStatusValue

| order by TimeGenerated desc

```



Confirm field availability in the current schema.



\---



\# 39. Resource Changes



```kusto

AzureActivity

| where TimeGenerated > ago(7d)

| project

    TimeGenerated,

    OperationNameValue,

    ResourceGroup,

    Resource,

    Caller

| order by TimeGenerated desc

```



Useful when investigating configuration changes.



\---



\# 40. Identify Noisy Syslog Hosts



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize

    Events=count(),

    FirstSeen=min(TimeGenerated),

    LastSeen=max(TimeGenerated)

    by HostName

| order by Events desc

```



\---



\# 41. Identify Noisy Syslog Processes



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by ProcessName

| order by Events desc

```



This can help identify high-volume sources affecting alert noise or ingestion.



\---



\# 42. Compare Current Hour to Previous Hours



A simple volume view:



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count()

    by bin(TimeGenerated, 1h)

| order by TimeGenerated asc

```



Review the trend for unusual spikes.



\---



\# 43. Search for Multiple Event IDs



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID in (

    4624,

    4625,

    4672,

    4740

)

| project

    TimeGenerated,

    Computer,

    Account,

    EventID,

    IpAddress

| order by TimeGenerated desc

```



\---



\# 44. Authentication Timeline



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID in (4624, 4625)

| where Account =\~ "<ACCOUNT>"

| project

    TimeGenerated,

    EventID,

    Computer,

    Account,

    IpAddress,

    LogonType

| order by TimeGenerated asc

```



Useful when looking for failed attempts followed by success.



\---



\# 45. Source IP Targeting Multiple Accounts



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| where EventID == 4625

| where isnotempty(IpAddress)

| summarize

    FailedAttempts=count(),

    Accounts=dcount(Account),

    AccountList=make\_set(Account, 20)

    by IpAddress

| order by Accounts desc

```



A source IP targeting many accounts can be consistent with password spraying, but further investigation is required.



\---



\# 46. Account Targeted from Multiple IPs



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

| where isnotempty(IpAddress)

| summarize

    FailedAttempts=count(),

    SourceIPs=dcount(IpAddress),

    IPList=make\_set(IpAddress, 20)

    by Account

| order by SourceIPs desc

```



\---



\# 47. First and Last Failed Logon



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

| summarize

    FirstSeen=min(TimeGenerated),

    LastSeen=max(TimeGenerated),

    Attempts=count()

    by Account, IpAddress, Computer

| order by Attempts desc

```



\---



\# 48. Query a Known Incident Window



```kusto

let StartTime = datetime(2026-08-01 10:00:00);

let EndTime   = datetime(2026-08-01 11:00:00);



SecurityEvent

| where TimeGenerated between (StartTime .. EndTime)

| order by TimeGenerated asc

```



Replace the example values with the actual investigation window.



\---



\# 49. Broad Sentinel Validation



If you are unsure which data is arriving, validate tables individually.



```kusto

SecurityEvent

| take 10

```



```kusto

Syslog

| take 10

```



```kusto

CommonSecurityLog

| take 10

```



```kusto

Heartbeat

| take 10

```



\---



\# 50. No Results Troubleshooting



If:



```text

No results

```



start broad.



Example:



```kusto

Syslog

| where TimeGenerated > ago(1d)

| take 50

```



Then progressively add filters.



```text

Time

 ↓

Host

 ↓

Process

 ↓

Keyword

 ↓

Specific field

```



\---



\# 51. Check Data Recency



```kusto

Syslog

| summarize LastRecord=max(TimeGenerated)

```



```kusto

SecurityEvent

| summarize LastRecord=max(TimeGenerated)

```



```kusto

CommonSecurityLog

| summarize LastRecord=max(TimeGenerated)

```



This helps identify whether ingestion may have stopped.



\---



\# 52. Check Ingestion Delay



Where supported:



```kusto

Syslog

| where TimeGenerated > ago(1h)

| extend IngestedTime = ingestion\_time()

| extend Delay = IngestedTime - TimeGenerated

| project

    TimeGenerated,

    IngestedTime,

    Delay,

    HostName

| order by Delay desc

```



\---



\# 53. Syslog Collector Validation Workflow



Use KQL after validating the source and collector locally.



```text

pfSense / Cisco

      ↓

tcpdump

      ↓

rsyslog

      ↓

Local log

      ↓

Azure Arc

      ↓

AMA

      ↓

DCR

      ↓

Syslog table

```



Then query:



```kusto

Syslog

| where TimeGenerated > ago(30m)

| order by TimeGenerated desc

```



\---



\# 54. Sentinel Detection Development Pattern



```text

Raw Telemetry

     ↓

Broad Query

     ↓

Understand Normal Activity

     ↓

Summarize

     ↓

Add Behaviour Logic

     ↓

Add Threshold

     ↓

Test

     ↓

Analytics Rule

```



Example:



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| where EventID == 4625

| summarize FailedAttempts=count()

    by Account, IpAddress, Computer

| where FailedAttempts > 5

```



\---



\# 55. Investigation Questions



When using Sentinel queries, ask:



```text

WHO?

Account



WHAT?

Event/activity



WHERE?

Computer/resource



WHERE FROM?

Source IP



WHEN?

Timestamp



HOW OFTEN?

Count



FIRST SEEN?

min()



LAST SEEN?

max()

```



\---



\# Important Table Differences



```text

SecurityEvent

    =

Windows Security Event telemetry



Syslog

    =

Linux/network Syslog telemetry



CommonSecurityLog

    =

CEF/security appliance telemetry



Heartbeat

    =

Monitoring/resource reporting context



AzureActivity

    =

Azure control-plane activity

```



Do not assume the same fields exist across every table.



\---



\# Security Considerations



\- Use placeholders instead of real sensitive identifiers in public documentation.

\- Validate raw telemetry before building analytics rules.

\- Do not assume a high event count is malicious.

\- Review known benign activity before creating exclusions.

\- Protect internal security-event data.

\- Never store credentials, tokens or secrets in queries committed to GitHub.



\---



\# Sentinel Query Checklist



```text

\[ ] Correct workspace

\[ ] Correct table

\[ ] Appropriate time range

\[ ] Raw telemetry exists

\[ ] Field names verified

\[ ] Query tested manually

\[ ] Results make operational sense

\[ ] Threshold justified

\[ ] False positives considered

\[ ] Sensitive data removed from documentation

```



\---



\# Lessons Learned



\- Sentinel queries should begin with verified telemetry.

\- Authentication events become more useful when grouped by account, source IP and device.

\- Syslog volume analysis can help identify both security activity and noisy sources.

\- `filterlog` is useful for isolating pfSense firewall events.

\- Raw pfSense field parsing should always be validated against the actual message format.

\- Heartbeat can provide monitoring context but should not be the only health indicator.

\- `CommonSecurityLog` and `Syslog` represent different ingestion formats.

\- Detection queries should be tested manually before being turned into analytics rules.

