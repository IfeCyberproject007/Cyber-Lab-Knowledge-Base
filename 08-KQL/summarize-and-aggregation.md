\# KQL Summarize and Aggregation



\## Overview



The `summarize` operator is used to aggregate large volumes of telemetry into useful patterns.



Instead of reviewing thousands of individual events, an analyst can answer questions such as:



```text

How many failed logons occurred?

Which source IP generated the most attempts?

Which process executed most frequently?

How many unique devices were affected?

When was the activity first and last seen?

```



This makes `summarize` one of the most important KQL operators for security analysis.



\---



\# Basic summarize



Count events by a field:



```kusto

SecurityEvent

| summarize Count=count() by EventID

```



This returns the number of events for each Event ID.



\---



\# Failed Logons by Account



```kusto

SecurityEvent

| where EventID == 4625

| summarize FailedAttempts=count() by Account

| order by FailedAttempts desc

```



This identifies accounts with the highest number of failed authentication attempts.



\---



\# Failed Logons by Source IP



```kusto

SecurityEvent

| where EventID == 4625

| summarize FailedAttempts=count() by IpAddress

| order by FailedAttempts desc

```



This helps identify source IP addresses generating repeated failures.



\---



\# Failed Logons by Account and IP



```kusto

SecurityEvent

| where EventID == 4625

| summarize FailedAttempts=count()

&#x20;   by Account, IpAddress

| order by FailedAttempts desc

```



Combining fields provides better investigation context.



\---



\# Failed Logons by Account, IP and Device



```kusto

SecurityEvent

| where EventID == 4625

| summarize FailedAttempts=count()

&#x20;   by Account, IpAddress, Computer

| order by FailedAttempts desc

```



This helps answer:



```text

Which account?

From which IP?

Against which system?

How many times?

```



\---



\# Detection Threshold



Aggregation can be used to create thresholds.



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| where EventID == 4625

| summarize FailedAttempts=count()

&#x20;   by Account, IpAddress, Computer

| where FailedAttempts > 5

| order by FailedAttempts desc

```



This returns only entities exceeding the threshold.



\---



\# count()



`count()` counts matching rows.



Example:



```kusto

DeviceProcessEvents

| summarize ProcessExecutions=count() by FileName

| order by ProcessExecutions desc

```



This identifies frequently executed processes.



\---



\# countif()



Count only rows matching a specific condition:



```kusto

DeviceLogonEvents

| summarize

&#x20;   TotalLogons=count(),

&#x20;   FailedLogons=countif(ActionType == "LogonFailed")

&#x20;   by DeviceName

```



This allows several metrics to be calculated in the same query.



\---



\# dcount()



`dcount()` provides an approximate count of unique values.



Example:



```kusto

DeviceProcessEvents

| summarize UniqueDevices=dcount(DeviceName) by FileName

| order by UniqueDevices desc

```



This identifies how widely a process appears across the environment.



\---



\# Example: Unique Source IPs



```kusto

DeviceLogonEvents

| where ActionType == "LogonFailed"

| summarize UniqueSourceIPs=dcount(RemoteIP) by AccountName

| order by UniqueSourceIPs desc

```



A large number of source IPs targeting one account may require investigation.



\---



\# make\_set()



`make\_set()` creates a list of unique values.



Example:



```kusto

DeviceProcessEvents

| summarize

&#x20;   Devices=make\_set(DeviceName, 20)

&#x20;   by FileName

```



This can show which devices executed a particular process.



\---



\# dcount + make\_set



These are useful together:



```kusto

DeviceProcessEvents

| where FileName =\~ "powershell.exe"

| summarize

&#x20;   DeviceCount=dcount(DeviceName),

&#x20;   Devices=make\_set(DeviceName, 20)

```



This provides both:



```text

How many devices?

Which devices?

```



\---



\# First Seen



Use `min()`:



```kusto

DeviceProcessEvents

| where FileName =\~ "powershell.exe"

| summarize FirstSeen=min(Timestamp)

```



\---



\# Last Seen



Use `max()`:



```kusto

DeviceProcessEvents

| where FileName =\~ "powershell.exe"

| summarize LastSeen=max(Timestamp)

```



\---



\# First and Last Seen



```kusto

DeviceProcessEvents

| where FileName =\~ "powershell.exe"

| summarize

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp)

&#x20;   by DeviceName

| order by LastSeen desc

```



This can help identify when activity began and whether it is ongoing.



\---



\# Process Prevalence



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| summarize

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp),

&#x20;   Executions=count(),

&#x20;   DeviceCount=dcount(DeviceName),

&#x20;   Devices=make\_set(DeviceName, 20)

&#x20;   by FileName, SHA1

| order by DeviceCount asc

```



Processes appearing on very few devices may deserve attention, depending on context.



Rare does not automatically mean malicious.



\---



\# summarize by Time



Use `bin()` to group timestamps.



Example:



```kusto

SecurityEvent

| where EventID == 4625

| summarize FailedLogons=count()

&#x20;   by bin(TimeGenerated, 1h)

| order by TimeGenerated asc

```



This creates hourly failed-logon counts.



\---



\# 5-Minute Bins



```kusto

DeviceLogonEvents

| where ActionType == "LogonFailed"

| summarize Attempts=count()

&#x20;   by bin(Timestamp, 5m)

| order by Timestamp asc

```



Useful for identifying bursts of authentication failures.



\---



\# Failed Logons by IP Over Time



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonFailed"

| summarize FailedAttempts=count()

&#x20;   by RemoteIP, bin(Timestamp, 1h)

| order by Timestamp asc

```



\---



\# Firewall Events by Hour



```kusto

Syslog

| where TimeGenerated > ago(24h)

| where ProcessName == "filterlog"

| summarize Events=count()

&#x20;   by bin(TimeGenerated, 1h)

| order by TimeGenerated asc

```



This can help identify unusually high firewall activity.



\---



\# Firewall Events by Host



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by HostName

| order by Events desc

```



\---



\# Firewall Events by Severity



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by SeverityLevel

| order by Events desc

```



\---



\# Process Frequency by Device



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| summarize Executions=count()

&#x20;   by DeviceName, FileName

| order by Executions desc

```



This can help establish normal process behaviour.



\---



\# Most Active Accounts



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| summarize LogonEvents=count() by AccountName

| order by LogonEvents desc

```



\---



\# Most Active Remote IPs



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1d)

| where isnotempty(RemoteIP)

| summarize Connections=count() by RemoteIP

| order by Connections desc

```



High connection volume alone is not proof of malicious activity.



\---



\# Unique Remote IPs per Device



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1d)

| summarize

&#x20;   UniqueRemoteIPs=dcount(RemoteIP)

&#x20;   by DeviceName

| order by UniqueRemoteIPs desc

```



\---



\# Unique Processes per Device



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| summarize

&#x20;   UniqueProcesses=dcount(FileName)

&#x20;   by DeviceName

| order by UniqueProcesses desc

```



This can help identify unusual behavioural differences between devices.



\---



\# arg\_max()



`arg\_max()` returns the row associated with the maximum value.



Example:



```kusto

DeviceInfo

| summarize arg\_max(Timestamp, \*) by DeviceName

```



This returns the latest record for each device.



Very useful for current device-state queries.



\---



\# Latest Device Information



```kusto

DeviceInfo

| summarize arg\_max(Timestamp, \*) by DeviceName

| project

&#x20;   DeviceName,

&#x20;   OSPlatform,

&#x20;   OSVersion,

&#x20;   ExposureLevel,

&#x20;   RiskScore,

&#x20;   Timestamp

```



Field availability can vary, so confirm the schema before relying on every column.



\---



\# arg\_min()



`arg\_min()` returns the row associated with the minimum value.



Example:



```kusto

DeviceProcessEvents

| where FileName =\~ "suspicious.exe"

| summarize arg\_min(Timestamp, \*) by DeviceName

```



This can help identify the earliest observed execution.



\---



\# First Process Execution per Device



```kusto

DeviceProcessEvents

| where FileName =\~ "<PROCESS-NAME>"

| summarize arg\_min(Timestamp, \*) by DeviceName

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   ProcessCommandLine

```



\---



\# make\_list()



`make\_list()` creates a list of values and can retain duplicates.



Example:



```kusto

DeviceLogonEvents

| where ActionType == "LogonFailed"

| summarize IPs=make\_list(RemoteIP, 20)

&#x20;   by AccountName

```



Use `make\_set()` when unique values are more useful.



\---



\# count vs dcount



```text

count()

=

Total number of events



dcount()

=

Approximate number of unique values

```



Example:



```kusto

DeviceLogonEvents

| summarize

&#x20;   TotalEvents=count(),

&#x20;   UniqueAccounts=dcount(AccountName)

```



\---



\# make\_list vs make\_set



```text

make\_list()

=

Keeps values, including duplicates



make\_set()

=

Returns unique values

```



Choose based on the investigation question.



\---



\# summarize Without `by`



This aggregates the entire result set.



Example:



```kusto

SecurityEvent

| where EventID == 4625

| summarize TotalFailures=count()

```



\---



\# summarize With `by`



This creates one result per grouping.



```kusto

SecurityEvent

| where EventID == 4625

| summarize TotalFailures=count() by Account

```



\---



\# Multiple Aggregations



You can calculate several values at once.



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| summarize

&#x20;   Executions=count(),

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp),

&#x20;   Devices=dcount(DeviceName)

&#x20;   by FileName

| order by Executions desc

```



\---



\# Suspicious Process Review



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where FileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe",

&#x20;   "cmd.exe"

)

| summarize

&#x20;   Executions=count(),

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp),

&#x20;   DeviceCount=dcount(DeviceName),

&#x20;   Devices=make\_set(DeviceName, 20)

&#x20;   by FileName

| order by Executions desc

```



\---



\# Account Lockout Analysis



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4740

| summarize

&#x20;   Lockouts=count(),

&#x20;   FirstSeen=min(TimeGenerated),

&#x20;   LastSeen=max(TimeGenerated)

&#x20;   by Account, Computer

| order by Lockouts desc

```



\---



\# Detect Repeated Activity



A common pattern:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1h)

| where ActionType == "LogonFailed"

| summarize Attempts=count()

&#x20;   by AccountName, RemoteIP, DeviceName

| where Attempts >= 5

| order by Attempts desc

```



This turns raw authentication events into a behavioural detection.



\---



\# Top-N Results



After aggregation:



```kusto

DeviceProcessEvents

| summarize Executions=count() by FileName

| top 10 by Executions desc

```



This shows the ten most frequently executed process names.



\---



\# Baseline Thinking



Aggregation is useful for understanding normal behaviour.



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| summarize DailyExecutions=count()

&#x20;   by DeviceName, bin(Timestamp, 1d)

```



This can help identify major deviations.



A baseline should generally be built over sufficient time to represent normal behaviour.



\---



\# Security Investigation Pattern



Aggregation often follows this pattern:



```text

Raw Events

&#x20;   ↓

Group

&#x20;   ↓

Count

&#x20;   ↓

Rank

&#x20;   ↓

Identify Outlier

&#x20;   ↓

Pivot Back to Raw Events

```



For example:



```kusto

DeviceLogonEvents

| where ActionType == "LogonFailed"

| summarize Attempts=count()

&#x20;   by RemoteIP

| order by Attempts desc

```



After identifying an interesting IP, pivot back:



```kusto

DeviceLogonEvents

| where RemoteIP == "<IP-ADDRESS>"

| order by Timestamp desc

```



\---



\# Aggregate First, Investigate Second



Aggregation helps identify where to focus.



Example:



```text

10,000 events

&#x20;    ↓

summarize

&#x20;    ↓

5 interesting source IPs

&#x20;    ↓

Detailed investigation

```



This is more efficient than manually reviewing every raw event.



\---



\# Common Mistakes



```text

Aggregating before applying a useful time filter

Grouping by too many fields

Using event count as proof of malicious activity

Forgetting that dcount() is approximate

Using make\_set() with extremely large result sets

Ignoring normal baselines

Failing to pivot back to raw telemetry

```



\---



\# Good Query Structure



Example:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonFailed"

| where isnotempty(RemoteIP)

| summarize

&#x20;   Attempts=count(),

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp)

&#x20;   by RemoteIP, AccountName, DeviceName

| where Attempts >= 5

| order by Attempts desc

```



This is easier to interpret than simply listing thousands of failed-logon events.



\---



\# Security Considerations



\- Aggregated counts still require investigation context.

\- High frequency does not automatically mean malicious.

\- Rare events do not automatically mean malicious.

\- Use meaningful time ranges.

\- Protect sensitive usernames, device names, and IP information when publishing examples.

\- Avoid storing real incident data in public repositories.

\- Revisit thresholds as normal environment behaviour changes.



\---



\# Quick Reference



```text

count()       Total rows

countif()     Count rows matching condition

dcount()      Approximate unique count

min()         Minimum value / earliest timestamp

max()         Maximum value / latest timestamp

arg\_min()     Row associated with minimum value

arg\_max()     Row associated with maximum value

make\_set()    Unique-value list

make\_list()   Value list

bin()         Group into intervals

summarize     Aggregate records

```



\---



\# Lessons Learned



\- `summarize` turns large amounts of telemetry into patterns that are easier to investigate.

\- Event counts should be combined with context rather than treated as proof of an attack.

\- `min()` and `max()` are useful for establishing first-seen and last-seen activity.

\- `dcount()` helps determine how widespread an event or artefact is.

\- `make\_set()` provides useful context by showing which devices or values are involved.

\- `bin()` is especially useful for identifying spikes and trends over time.

\- `arg\_max()` is useful for retrieving the latest record for an entity.

\- After identifying an anomaly through aggregation, pivot back to the original raw events for deeper investigation.

