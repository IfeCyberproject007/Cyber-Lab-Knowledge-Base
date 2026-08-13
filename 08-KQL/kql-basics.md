\# Kusto Query Language (KQL) Basics



\## Overview



Kusto Query Language (KQL) is used to search, filter, analyse, and correlate telemetry in Microsoft security and monitoring platforms such as:



\- Microsoft Sentinel

\- Microsoft Defender XDR

\- Log Analytics

\- Azure Monitor



KQL is read-only and is designed for fast analysis of large volumes of structured event data.



\---



\## Basic Query Structure



KQL queries usually start with a table name.



Example:



```kusto

SecurityEvent

```



This returns data from the `SecurityEvent` table.



\---



\## The Pipe Operator



The pipe symbol:



```text

|

```



passes the output of one query step into the next.



Example:



```kusto

SecurityEvent

| where EventID == 4625

| project TimeGenerated, Computer, Account

```



Think of it as:



```text

Table

&#x20; ↓

Filter

&#x20; ↓

Select Columns

```



\---



\## where



`where` filters rows.



Example:



```kusto

SecurityEvent

| where EventID == 4625

```



This returns only failed-logon events.



\---



\## Multiple Conditions



Use `and`:



```kusto

SecurityEvent

| where EventID == 4625

| where Computer contains "dc"

```



Or:



```kusto

SecurityEvent

| where EventID == 4625 and Computer contains "dc"

```



Use `or`:



```kusto

SecurityEvent

| where EventID == 4624 or EventID == 4625

```



\---



\## project



`project` selects the columns you want to display.



Example:



```kusto

SecurityEvent

| project

&#x20;   TimeGenerated,

&#x20;   Computer,

&#x20;   Account,

&#x20;   EventID

```



This makes query results easier to read.



\---



\## order by



Sort results:



```kusto

SecurityEvent

| order by TimeGenerated desc

```



Newest first:



```text

desc

```



Oldest first:



```text

asc

```



\---



\## top



Return the top records.



Example:



```kusto

SecurityEvent

| top 20 by TimeGenerated desc

```



This returns the 20 newest events.



\---



\## take



Return a sample number of rows.



```kusto

SecurityEvent

| take 10

```



Useful when first exploring a table.



\---



\## count



Count the number of matching records.



```kusto

SecurityEvent

| count

```



Example:



```kusto

SecurityEvent

| where EventID == 4625

| count

```



\---



\## distinct



Show unique values.



Example:



```kusto

SecurityEvent

| distinct Computer

```



Or:



```kusto

DeviceProcessEvents

| distinct FileName

```



\---



\## extend



`extend` creates a new calculated column.



Example:



```kusto

SecurityEvent

| extend EventType = "Failed Logon"

| project TimeGenerated, Computer, Account, EventType

```



\---



\## Simple Arithmetic



Example:



```kusto

SecurityEvent

| summarize Attempts=count() by Account

| extend DoubleAttempts = Attempts \* 2

```



\---



\## Column Aliases



You can rename columns using `project`.



Example:



```kusto

SecurityEvent

| project

&#x20;   Timestamp = TimeGenerated,

&#x20;   Device = Computer,

&#x20;   Username = Account

```



This can make output easier to understand.



\---



\## Comments



Single-line comment:



```kusto

// Failed logon events

SecurityEvent

| where EventID == 4625

```



Comments help document why a query exists.



\---



\## String Comparison



Exact comparison:



```kusto

| where FileName == "powershell.exe"

```



Case-insensitive comparison:



```kusto

| where FileName =\~ "powershell.exe"

```



Case-insensitive not equal:



```kusto

| where FileName !\~ "powershell.exe"

```



\---



\## in



Match one of several values:



```kusto

DeviceProcessEvents

| where FileName in (

&#x20;   "powershell.exe",

&#x20;   "cmd.exe"

)

```



\---



\## in\~



Case-insensitive version:



```kusto

DeviceProcessEvents

| where FileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

```



\---



\## contains



Search for text anywhere inside a string.



```kusto

DeviceProcessEvents

| where ProcessCommandLine contains "DownloadString"

```



\---



\## has



Search for a token or term:



```kusto

DeviceProcessEvents

| where ProcessCommandLine has "powershell"

```



`has` and `contains` behave differently.



Test both against the actual data rather than assuming they are interchangeable.



\---



\## has\_any



Match any value from a list.



```kusto

DeviceProcessEvents

| where ProcessCommandLine has\_any (

&#x20;   "-EncodedCommand",

&#x20;   "DownloadString",

&#x20;   "Invoke-WebRequest"

)

```



This is useful for detection queries.



\---



\## startswith



```kusto

SecurityEvent

| where Account startswith "adm"

```



\---



\## endswith



```kusto

DeviceFileEvents

| where FileName endswith ".exe"

```



\---



\## isempty



Check whether a field is empty.



```kusto

DeviceLogonEvents

| where isempty(RemoteIP)

```



\---



\## isnotempty



```kusto

DeviceLogonEvents

| where isnotempty(RemoteIP)

```



\---



\## ago()



Filter by relative time.



Example:



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

```



Other examples:



```text

ago(15m)

ago(1h)

ago(24h)

ago(1d)

ago(7d)

```



\---



\## datetime()



Use a specific timestamp:



```kusto

SecurityEvent

| where TimeGenerated > datetime(2026-08-01 00:00:00)

```



\---



\## between



Filter between two values:



```kusto

SecurityEvent

| where TimeGenerated between (

&#x20;   datetime(2026-08-01 00:00:00)

&#x20;   ..

&#x20;   datetime(2026-08-02 00:00:00)

)

```



\---



\## summarize



`summarize` aggregates data.



Example:



```kusto

SecurityEvent

| where EventID == 4625

| summarize FailedAttempts=count() by Account

```



\---



\## summarize by Multiple Fields



```kusto

SecurityEvent

| where EventID == 4625

| summarize FailedAttempts=count()

&#x20;   by Account, IpAddress, Computer

```



\---



\## min and max



Find first and last timestamps:



```kusto

DeviceProcessEvents

| summarize

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp)

&#x20;   by DeviceName

```



\---



\## dcount



Count unique values:



```kusto

DeviceProcessEvents

| summarize Devices=dcount(DeviceName) by FileName

```



\---



\## make\_set



Create a list of unique values.



```kusto

DeviceProcessEvents

| summarize

&#x20;   Devices=make\_set(DeviceName, 20)

&#x20;   by FileName

```



\---



\## bin



Group timestamps into intervals.



Example:



```kusto

Syslog

| summarize Events=count()

&#x20;   by bin(TimeGenerated, 1h)

```



This is useful for trends.



\---



\## let



`let` stores a reusable value or subquery.



Example:



```kusto

let Lookback = 1d;



SecurityEvent

| where TimeGenerated > ago(Lookback)

| where EventID == 4625

```



\---



\## Simple Investigation Pattern



A useful basic workflow is:



```text

Start Broad

&#x20;  ↓

Confirm Table

&#x20;  ↓

Filter Time

&#x20;  ↓

Filter Event

&#x20;  ↓

Project Useful Fields

&#x20;  ↓

Sort

```



Example:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

| project

&#x20;   TimeGenerated,

&#x20;   Computer,

&#x20;   Account,

&#x20;   IpAddress

| order by TimeGenerated desc

```



\---



\## Defender Example



```kusto

DeviceProcessEvents

| where Timestamp > ago(1h)

| where FileName =\~ "powershell.exe"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



\---



\## Syslog Example



```kusto

Syslog

| where TimeGenerated > ago(1h)

| project

&#x20;   TimeGenerated,

&#x20;   HostName,

&#x20;   ProcessName,

&#x20;   SeverityLevel,

&#x20;   SyslogMessage

| order by TimeGenerated desc

```



\---



\## Common Tables Used in the Lab



\### Microsoft Sentinel / Log Analytics



```text

SecurityEvent

Syslog

CommonSecurityLog

Heartbeat

AzureActivity

```



\### Microsoft Defender XDR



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



\## Important Difference: Timestamp



Different tables can use different timestamp columns.



Examples:



```text

Sentinel / Log Analytics

TimeGenerated



Defender XDR

Timestamp

```



Always check the table schema before copying a query from another table.



\---



\## Troubleshooting No Results



If a query returns nothing:



```text

1\. Increase the time range

2\. Remove filters

3\. Confirm the table has data

4\. Check field names

5\. Check spelling

6\. Check case sensitivity

7\. Confirm the event actually happened

```



Start with:



```kusto

SecurityEvent

| take 10

```



or:



```kusto

DeviceProcessEvents

| take 10

```



Then add filters one at a time.



\---



\## Bad Query-Building Habit



Avoid starting with:



```kusto

DeviceProcessEvents

| where Timestamp > ago(5m)

| where DeviceName == "specific-device"

| where FileName == "specific-file.exe"

| where AccountName == "specific-user"

```



If the query returns no result, you do not know which condition caused the issue.



\---



\## Better Query-Building Habit



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

```



Then:



```kusto

| where DeviceName =\~ "<DEVICE>"

```



Then:



```kusto

| where FileName =\~ "<PROCESS>"

```



Add one condition at a time.



\---



\## Useful Query Layout



For readability:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



Good formatting makes troubleshooting and future editing easier.



\---



\## Security Considerations



\- Do not place passwords or secrets in KQL.

\- Avoid publishing sensitive hostnames or usernames in public repositories.

\- Treat query results as investigation evidence, not automatic proof of malicious activity.

\- Validate exclusions before adding them to detection logic.

\- Document why important queries exist.

\- Test queries against actual telemetry.



\---



\## KQL Quick Reference



```text

where       Filter rows

project     Select columns

extend      Create columns

summarize   Aggregate

count       Count rows

distinct    Unique values

top         Top results

take        Sample rows

order by    Sort

ago()       Relative time

datetime()  Specific time

between     Range

in / in\~    Match list

contains    Substring search

has         Token search

has\_any     Match any term

=\~          Case-insensitive equality

!\~          Case-insensitive inequality

let         Reusable variable/query

bin         Time grouping

dcount      Distinct count

make\_set    Create unique-value list

```



\---



\## Lessons Learned



\- KQL queries are easier to troubleshoot when built one filter at a time.

\- The pipe operator makes it possible to build queries in logical stages.

\- `project` improves readability by returning only useful columns.

\- `summarize` is essential for turning raw events into useful patterns.

\- Time filters are one of the most common reasons a valid query returns no results.

\- Sentinel and Defender tables can use different field names, especially for timestamps.

\- Case-insensitive operators such as `=\~` and `in\~` are useful when casing is inconsistent.

\- Hunting queries should be validated against real telemetry before being used for detections.

