\# KQL Time and Date Filters



\## Overview



Time filtering is essential in KQL because security tables can contain large amounts of historical telemetry.



A good time filter helps:



\- Improve query performance

\- Reduce irrelevant results

\- Focus investigations on a specific period

\- Build detection windows

\- Identify first-seen and last-seen activity

\- Troubleshoot missing results



Common timestamp fields include:



```text

TimeGenerated

Timestamp

```



Different tables may use different time columns.



\---



\# Common Timestamp Fields



Microsoft Sentinel / Log Analytics tables commonly use:



```text

TimeGenerated

```



Example:



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

```



Microsoft Defender XDR tables commonly use:



```text

Timestamp

```



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1h)

```



Always confirm the table schema.



\---



\# ago()



`ago()` creates a relative time value.



Examples:



```kusto

ago(5m)

ago(15m)

ago(1h)

ago(6h)

ago(1d)

ago(7d)

ago(30d)

```



\---



\# Last 15 Minutes



```kusto

DeviceProcessEvents

| where Timestamp > ago(15m)

```



\---



\# Last Hour



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

```



\---



\# Last Day



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

```



\---



\# Last Seven Days



```kusto

DeviceFileEvents

| where Timestamp > ago(7d)

```



\---



\# Detection Time Windows



A custom detection may use:



```kusto

DeviceProcessEvents

| where Timestamp > ago(15m)

```



This means the query looks at the previous 15 minutes of telemetry.



The time window should align with:



```text

Detection frequency

Data ingestion delay

Expected threat behaviour

Duplicate alert risk

```



\---



\# Why a Small Time Window Can Be a Problem



Suppose:



```kusto

DeviceLogonEvents

| where Timestamp > ago(15m)

| where ActionType == "LogonFailed"

```



returns no results.



That does not necessarily mean:



```text

There were no failed logons.

```



It may simply mean none occurred in the last 15 minutes.



Try:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonFailed"

```



\---



\# Troubleshooting No Results



A useful workflow:



```text

15 minutes

&#x20;   ↓

No results

&#x20;   ↓

1 hour

&#x20;   ↓

No results

&#x20;   ↓

1 day

&#x20;   ↓

Results

```



This can confirm that the table and query logic are working.



\---



\# datetime()



Use `datetime()` when you know the exact time range.



Example:



```kusto

SecurityEvent

| where TimeGenerated >

&#x20;   datetime(2026-08-01 10:00:00)

```



\---



\# Exact Time Range



```kusto

SecurityEvent

| where TimeGenerated between (

&#x20;   datetime(2026-08-01 10:00:00)

&#x20;   ..

&#x20;   datetime(2026-08-01 11:00:00)

)

```



This is useful for incident investigations.



\---



\# between



`between` checks whether a value falls inside a range.



Example:



```kusto

DeviceProcessEvents

| where Timestamp between (

&#x20;   datetime(2026-08-01 14:00:00)

&#x20;   ..

&#x20;   datetime(2026-08-01 14:30:00)

)

```



\---



\# Investigation Around an Alert



If an alert occurs at:



```text

14:15

```



you may investigate activity before and after it.



Example:



```kusto

let AlertTime = datetime(2026-08-01 14:15:00);



DeviceProcessEvents

| where Timestamp between (

&#x20;   AlertTime - 15m

&#x20;   ..

&#x20;   AlertTime + 15m

)

| order by Timestamp asc

```



This creates a 30-minute investigation window.



\---



\# Using let for Time Variables



```kusto

let StartTime = datetime(2026-08-01 14:00:00);

let EndTime   = datetime(2026-08-01 15:00:00);



DeviceProcessEvents

| where Timestamp between (StartTime .. EndTime)

```



This makes longer queries easier to maintain.



\---



\# Relative Lookback Variable



```kusto

let Lookback = 1d;



DeviceLogonEvents

| where Timestamp > ago(Lookback)

```



\---



\# now()



`now()` returns the current query time.



Example:



```kusto

print CurrentTime = now()

```



You can also calculate time differences.



\---



\# Calculate Event Age



```kusto

DeviceInfo

| summarize LastSeen=max(Timestamp) by DeviceName

| extend Age = now() - LastSeen

| order by Age desc

```



This can help identify devices that have not reported recently.



\---



\# Latest Event



```kusto

Syslog

| summarize LastRecord=max(TimeGenerated)

```



\---



\# Latest Event by Host



```kusto

Syslog

| summarize LastRecord=max(TimeGenerated)

&#x20;   by HostName

| order by LastRecord desc

```



\---



\# First Seen



```kusto

DeviceProcessEvents

| where FileName =\~ "<PROCESS>"

| summarize FirstSeen=min(Timestamp)

```



\---



\# First and Last Seen



```kusto

DeviceProcessEvents

| where FileName =\~ "<PROCESS>"

| summarize

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp)

&#x20;   by DeviceName

```



\---



\# Time Difference



Suppose you want to calculate the time between two events.



Conceptually:



```text

Start Time

&#x20;   ↓

End Time

&#x20;   ↓

Duration

```



Example:



```kusto

DeviceProcessEvents

| summarize

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp)

&#x20;   by DeviceName

| extend Duration = LastSeen - FirstSeen

```



\---



\# bin()



`bin()` groups timestamps into fixed intervals.



Example:



```kusto

SecurityEvent

| where TimeGenerated > ago(24h)

| summarize Events=count()

&#x20;   by bin(TimeGenerated, 1h)

| order by TimeGenerated asc

```



This produces hourly counts.



\---



\# 5-Minute Time Bins



```kusto

DeviceLogonEvents

| where Timestamp > ago(1h)

| where ActionType == "LogonFailed"

| summarize Attempts=count()

&#x20;   by bin(Timestamp, 5m)

| order by Timestamp asc

```



Useful for identifying bursts.



\---



\# Daily Bins



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| summarize Events=count()

&#x20;   by bin(Timestamp, 1d)

| order by Timestamp asc

```



\---



\# Firewall Volume Over Time



```kusto

Syslog

| where TimeGenerated > ago(24h)

| where ProcessName == "filterlog"

| summarize Events=count()

&#x20;   by bin(TimeGenerated, 1h)

| order by TimeGenerated asc

```



This can help identify unusual spikes in firewall activity.



\---



\# Failed Logons Over Time



```kusto

SecurityEvent

| where TimeGenerated > ago(24h)

| where EventID == 4625

| summarize FailedLogons=count()

&#x20;   by bin(TimeGenerated, 1h)

| order by TimeGenerated asc

```



\---



\# Time Bins by Source IP



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonFailed"

| summarize Attempts=count()

&#x20;   by RemoteIP, bin(Timestamp, 1h)

| order by Timestamp asc

```



\---



\# Search During Working Hours



Time-of-day analysis can help provide context.



Example concept:



```text

Normal Working Hours

09:00 - 17:00



Activity at 03:00

&#x20;       ↓

May deserve additional review

```



Always account for:



```text

Shift work

Automation

Service accounts

Time zones

Remote workers

Scheduled jobs

```



\---



\# hour\_of\_day()



Where supported, extract the hour from a timestamp:



```kusto

SecurityEvent

| extend Hour = hourofday(TimeGenerated)

| summarize Events=count() by Hour

| order by Hour asc

```



This can help establish normal time-of-day behaviour.



\---



\# Day of Week



You can derive useful date context.



Example:



```kusto

SecurityEvent

| extend Day = dayofweek(TimeGenerated)

| summarize Events=count() by Day

```



Interpret results carefully because day-of-week output may be represented as a timespan depending on the function.



\---



\# Time Zone Considerations



Security telemetry may be displayed or stored in UTC.



Always confirm:



```text

Portal display time

Query timestamp

Local device time

UTC offset

```



A suspicious-looking time may simply be a time-zone conversion issue.



\---



\# UTC



Cloud security platforms often store timestamps in UTC.



Example:



```text

TimeGenerated \[UTC]

```



When comparing with:



```text

Local Event Viewer

Firewall logs

User-reported times

```



convert or account for time zones correctly.



\---



\# Incident Timeline



A good incident timeline normalises timestamps.



Example:



```text

14:01 Failed logon

14:03 Successful logon

14:04 PowerShell

14:06 External connection

14:08 File created

```



All events should use the same time reference.



\---



\# Correlating Around a Logon



Example:



```kusto

let LogonTime = datetime(2026-08-01 14:00:00);



DeviceProcessEvents

| where Timestamp between (

&#x20;   LogonTime ..

&#x20;   LogonTime + 10m

)

| order by Timestamp asc

```



This helps identify what happened immediately after authentication.



\---



\# Time Filtering Before summarize



Better:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

| summarize Attempts=count() by Account

```



Rather than aggregating the entire available dataset when only recent behaviour matters.



\---



\# Time Filtering Before join



When joining tables:



```text

Filter both sides first.

```



Example:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

...

| join (

&#x20;   DeviceProcessEvents

&#x20;   | where Timestamp > ago(1d)

&#x20;   ...

)

```



This reduces unnecessary data.



\---



\# Detection Frequency vs Lookback



Suppose a detection runs:



```text

Every 5 minutes

```



and queries:



```text

Last 15 minutes

```



There is overlap.



That may be intentional to reduce the chance of missing late-arriving events, but it may also create duplicate matches if the platform does not handle deduplication.



Test the behaviour.



\---



\# Example Detection Timing



```text

Query frequency:

5 minutes



Lookback:

10 minutes

```



Conceptually:



```text

10:00 query → 09:50-10:00

10:05 query → 09:55-10:05

10:10 query → 10:00-10:10

```



The overlap helps protect against ingestion delay but should be understood.



\---



\# Ingestion Delay



An event may occur at:



```text

10:00

```



but appear in the cloud platform at:



```text

10:03

```



This can happen because of:



```text

Network delay

Collector delay

Agent delay

Cloud ingestion

Processing

```



Detection lookback should account for realistic ingestion delay.



\---



\# Event Time vs Ingestion Time



Some data sources expose both event and ingestion context.



When troubleshooting delayed logs, distinguish:



```text

When the activity happened

```



from:



```text

When the platform received it

```



Where useful, KQL provides functions such as:



```kusto

ingestion\_time()

```



for supported data.



\---



\# Example Ingestion Delay Check



```kusto

Syslog

| where TimeGenerated > ago(1h)

| extend Ingested = ingestion\_time()

| extend Delay = Ingested - TimeGenerated

| project

&#x20;   TimeGenerated,

&#x20;   Ingested,

&#x20;   Delay,

&#x20;   HostName

| order by Delay desc

```



Use this as an investigative aid where ingestion time is available.



\---



\# Oldest and Newest Record



```kusto

Syslog

| summarize

&#x20;   Oldest=min(TimeGenerated),

&#x20;   Newest=max(TimeGenerated)

```



\---



\# Check Whether Ingestion Stopped



```kusto

Syslog

| summarize LastSeen=max(TimeGenerated) by HostName

| extend TimeSinceLastEvent = now() - LastSeen

| order by TimeSinceLastEvent desc

```



A stale source may indicate:



```text

Device stopped sending

Collector issue

AMA issue

DCR issue

Network problem

Source simply had no new events

```



Further validation is required.



\---



\# Time-Based Threshold Detection



Example:



```kusto

DeviceLogonEvents

| where Timestamp > ago(15m)

| where ActionType == "LogonFailed"

| summarize Attempts=count()

&#x20;   by AccountName, RemoteIP, DeviceName

| where Attempts >= 5

```



This detection means:



```text

At least 5 failed attempts

within the last 15 minutes

```



The time window is part of the detection logic.



\---



\# Choosing a Time Window



Ask:



```text

How quickly does the threat occur?

How much normal activity exists?

How quickly must we respond?

How delayed is ingestion?

How noisy is the source?

```



Examples:



```text

Brute force:

minutes



Slow password spray:

hours



Persistence:

days



Rare process execution:

days/weeks



Vulnerability activity:

longer-term

```



There is no universal correct time window.



\---



\# Troubleshooting Time Filters



If no results appear:



```text

Remove the time filter

&#x20;       ↓

Confirm table has data

&#x20;       ↓

Add 7 days

&#x20;       ↓

Add 1 day

&#x20;       ↓

Add 1 hour

&#x20;       ↓

Find the useful range

```



Do not begin by assuming the data source is broken.



\---



\# Common Mistakes



```text

Using Timestamp on a TimeGenerated table

Using TimeGenerated on a Defender table

Using too small a lookback

Forgetting UTC

Confusing event time with ingestion time

Using exact datetime with wrong date

Overlapping detection windows without understanding duplicates

Ignoring delayed ingestion

```



\---



\# Quick Reference



```text

ago(15m)        Last 15 minutes

ago(1h)         Last hour

ago(1d)         Last day

ago(7d)         Last 7 days



datetime(...)   Exact timestamp



between (...)   Time range



now()           Current query time



min()           Earliest timestamp



max()           Latest timestamp



bin()           Group time intervals



ingestion\_time()

&#x20;               Cloud ingestion timestamp where supported

```



\---



\# Security Considerations



\- Use a time range appropriate to the threat scenario.

\- Account for ingestion delay in detections.

\- Normalise time zones during incident investigations.

\- Avoid interpreting off-hours activity as malicious without business context.

\- Keep incident timelines in one consistent time zone.

\- Document the time window used by important detections.



\---



\# Lessons Learned



\- Time filters are one of the most common reasons valid queries return no results.

\- Increasing the lookback window is a useful first troubleshooting step.

\- Defender XDR and Log Analytics commonly use different timestamp field names.

\- UTC should be considered when comparing cloud telemetry with local logs.

\- `bin()` is useful for visualising spikes and trends.

\- Detection lookback windows should account for both threat behaviour and ingestion delay.

\- First-seen and last-seen timestamps help determine whether activity is historical or ongoing.

\- Event time and ingestion time are different concepts and can matter during troubleshooting.

