\# KQL Troubleshooting



\## Overview



KQL troubleshooting is often less about fixing syntax and more about understanding why a query returns unexpected results.



Common problems include:



\- No results

\- Wrong time range

\- Wrong table

\- Incorrect field names

\- Case sensitivity

\- Empty values

\- Over-filtering

\- Schema differences

\- Noisy output

\- Detection queries that work manually but not in rules



A structured approach makes KQL much easier to troubleshoot.



\---



\# Troubleshooting Workflow



Use:



```text

Start Broad

&#x20;  ↓

Confirm Table

&#x20;  ↓

Confirm Data Exists

&#x20;  ↓

Check Time Range

&#x20;  ↓

Check Field Names

&#x20;  ↓

Add Filters One at a Time

&#x20;  ↓

Review Output

&#x20;  ↓

Add Aggregation / Detection Logic

```



\---



\# 1. Query Returns No Results



Do not immediately assume the data source is broken.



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



If this works, the table contains data.



\---



\# 2. Increase the Time Range



A common problem is an overly small time window.



Example:



```kusto

DeviceLogonEvents

| where Timestamp > ago(15m)

```



If there are no results, try:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

```



Then narrow the range once data is confirmed.



\---



\# 3. Check the Correct Time Field



Microsoft Sentinel / Log Analytics commonly uses:



```text

TimeGenerated

```



Microsoft Defender XDR commonly uses:



```text

Timestamp

```



Example:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

```



versus:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

```



Using the wrong field can cause an error or unexpected results.



\---



\# 4. Check the Table



Make sure the telemetry is in the expected table.



Examples:



```text

SecurityEvent

Syslog

CommonSecurityLog

DeviceProcessEvents

DeviceLogonEvents

```



Do not assume all security telemetry appears in one table.



\---



\# 5. Inspect Raw Data



Before filtering heavily:



```kusto

Syslog

| take 20

```



Review the actual field values.



This helps identify:



```text

Correct hostname

Process name

Facility

Severity

Message format

```



\---



\# 6. Check Field Names



If a column does not exist, inspect the schema or sample rows.



Example:



```kusto

SecurityEvent

| take 5

```



Then confirm whether the field is:



```text

Account

AccountName

IpAddress

RemoteIP

Computer

DeviceName

```



Different tables use different field names.



\---



\# 7. Case Sensitivity



Case-sensitive:



```kusto

| where FileName == "powershell.exe"

```



Case-insensitive:



```kusto

| where FileName =\~ "powershell.exe"

```



If casing is inconsistent, use the appropriate case-insensitive operator.



\---



\# 8. Test `contains` vs `has`



Example:



```kusto

| where ProcessCommandLine contains "DownloadString"

```



versus:



```kusto

| where ProcessCommandLine has "DownloadString"

```



These can behave differently.



If one returns nothing, test the other and inspect the raw data.



\---



\# 9. Remove Filters One at a Time



If this returns nothing:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "server01"

| where FileName =\~ "powershell.exe"

| where ProcessCommandLine contains "EncodedCommand"

```



remove the last filter:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "server01"

| where FileName =\~ "powershell.exe"

```



If results return, the command-line condition caused the mismatch.



\---



\# 10. Use Progressive Filtering



Good:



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

| where FileName =\~ "powershell.exe"

```



Then:



```kusto

| where ProcessCommandLine contains "EncodedCommand"

```



This makes it easier to identify the failing condition.



\---



\# 11. Empty Values



Some fields may legitimately be empty.



Check:



```kusto

DeviceLogonEvents

| where isempty(RemoteIP)

```



or:



```kusto

DeviceLogonEvents

| where isnotempty(RemoteIP)

```



Do not assume an empty field means data loss.



\---



\# 12. Wrong Assumption About Values



Before filtering:



```kusto

DeviceLogonEvents

| distinct ActionType

```



This tells you the actual values present.



Likewise:



```kusto

DeviceLogonEvents

| distinct LogonType

```



This is safer than guessing field values.



\---



\# 13. Explore Distinct Values



Example:



```kusto

Syslog

| distinct ProcessName

```



or:



```kusto

Syslog

| distinct Facility

```



Useful when building filters.



\---



\# 14. Check Latest Data



```kusto

Syslog

| summarize LastRecord=max(TimeGenerated)

```



or:



```kusto

DeviceProcessEvents

| summarize LastRecord=max(Timestamp)

```



If the latest record is old, the issue may be ingestion rather than query logic.



\---



\# 15. Check Data by Host



```kusto

Syslog

| summarize LastRecord=max(TimeGenerated) by HostName

| order by LastRecord desc

```



This can identify a specific source that stopped reporting.



\---



\# 16. Query Works Manually but Detection Does Not Fire



If the KQL returns results manually but the rule does not trigger, check:



```text

Rule enabled

Query frequency

Lookback period

Threshold

Suppression

Rule schedule

Required fields

Alert settings

Incident settings

```



The query may be correct while the detection configuration is not.



\---



\# 17. Query Uses the Wrong Time Window for a Rule



Example:



```text

Rule runs every 5 minutes

Query looks back only 1 minute

```



This may miss events.



Conversely:



```text

Rule runs every 5 minutes

Query looks back 1 day

```



may create excessive repeated matches.



The lookback period should fit the rule frequency and threat scenario.



\---



\# 18. Too Many Results



A query that returns too much data may need:



```text

Shorter time range

More specific filters

Aggregation

Threshold

Entity filtering

Known benign exclusions

```



Example:



```kusto

SecurityEvent

| where EventID == 4625

```



may be noisy.



Better:



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| where EventID == 4625

| summarize FailedAttempts=count()

&#x20;   by Account, IpAddress, Computer

| where FailedAttempts > 5

```



\---



\# 19. Noisy Detection



Do not immediately disable a noisy detection.



Use:



```text

Alert

&#x20;↓

Investigate

&#x20;↓

Identify recurring benign pattern

&#x20;↓

Validate pattern

&#x20;↓

Create narrow exclusion

&#x20;↓

Retest

```



\---



\# 20. Broad Exclusion Problem



Poor tuning:



```kusto

| where FileName !\~ "powershell.exe"

```



This could remove the entire behaviour the rule is meant to detect.



Narrower:



```kusto

| where InitiatingProcessFileName !\~ "gc\_worker.exe"

```



Even narrow exclusions should be validated carefully.



\---



\# 21. summarize Produces Unexpected Results



If aggregation looks wrong, check what fields you grouped by.



Example:



```kusto

SecurityEvent

| summarize Count=count()

&#x20;   by Account, Computer, IpAddress

```



Adding more grouping fields creates more result rows.



Sometimes the extra field is unnecessary.



\---



\# 22. Too Many Groups



Compare:



```kusto

SecurityEvent

| summarize Count=count() by Account

```



with:



```kusto

SecurityEvent

| summarize Count=count()

&#x20;   by Account, Computer, IpAddress, EventID

```



The second query produces much more granular output.



Use only the grouping fields needed for the question.



\---



\# 23. dcount Is Approximate



```kusto

dcount(DeviceName)

```



provides an approximate distinct count.



If exact values are needed for a small result set, inspect the records directly or use another appropriate approach.



\---



\# 24. make\_set Output Is Too Large



Limit output:



```kusto

make\_set(DeviceName, 20)

```



Avoid creating unnecessarily large arrays.



\---



\# 25. Join Returns No Results



Troubleshoot each side independently.



Left:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| take 20

```



Right:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| take 20

```



Then confirm:



```text

Join field exists

Values match

Time ranges overlap

Case/casing is compatible

```



\---



\# 26. Join Returns Too Many Rows



Joining only on:



```text

DeviceName

```



can create many combinations.



Add more context:



```text

DeviceName

AccountName

Time window

Process/session identifiers

```



where appropriate.



\---



\# 27. Union Has Empty Columns



This is normal when tables have different schemas.



For example:



```text

ProcessCommandLine

```



exists in process telemetry but not every other table.



Normalise the output:



```kusto

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   EventType,

&#x20;   Detail

```



\---



\# 28. Syslog Parsing Is Wrong



If using:



```kusto

split(SyslogMessage, ",")

```



always inspect raw messages first.



Example:



```kusto

Syslog

| where ProcessName == "filterlog"

| project SyslogMessage

| take 20

```



Then verify the actual position of fields.



Do not assume:



```kusto

Parts\[18]

```



will always represent the same value across formats or versions.



\---



\# 29. CEF Query Returns No Results



Check:



```text

Is the source actually sending CEF?

Is CommonSecurityLog populated?

Is the CEF connector configured?

Is the data only arriving as standard Syslog?

```



Test:



```kusto

CommonSecurityLog

| take 20

```



and:



```kusto

Syslog

| take 20

```



\---



\# 30. Sentinel vs Defender Tables



Do not mix schemas without checking.



Example:



```text

SecurityEvent

Computer

Account

IpAddress

TimeGenerated

```



versus:



```text

DeviceLogonEvents

DeviceName

AccountName

RemoteIP

Timestamp

```



The concepts are similar, but the field names differ.



\---



\# 31. Check Query Syntax



If KQL shows a syntax error, inspect:



```text

Missing pipe

Missing bracket

Missing quote

Incorrect function

Incorrect field

Comma placement

Parentheses

```



Break the query into smaller parts.



\---



\# 32. Test Small Query Sections



Instead of debugging:



```kusto

Table

| filter

| extend

| summarize

| join

| project

| order

```



test:



```kusto

Table

| filter

```



Then add:



```kusto

| extend

```



Then:



```kusto

| summarize

```



This isolates the failing stage.



\---



\# 33. Comments for Troubleshooting



Use comments:



```kusto

// Check whether raw PowerShell telemetry exists

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName =\~ "powershell.exe"

```



Comments make complex queries easier to maintain.



\---



\# 34. Use let for Repeated Values



Instead of repeating:



```text

server01

```



multiple times:



```kusto

let TargetDevice = "server01";



DeviceProcessEvents

| where DeviceName =\~ TargetDevice

```



This makes editing easier.



\---



\# 35. Validate Before Creating Detection



Use:



```text

Raw data

&#x20;  ↓

Working query

&#x20;  ↓

Expected results

&#x20;  ↓

Known false positives

&#x20;  ↓

Threshold/tuning

&#x20;  ↓

Detection

```



A query should not become an alert rule until it is understood.



\---



\# 36. Quick No-Results Checklist



```text

\[ ] Correct workspace?

\[ ] Correct table?

\[ ] Correct time field?

\[ ] Time range large enough?

\[ ] Raw telemetry exists?

\[ ] Correct field name?

\[ ] Actual field values checked?

\[ ] Case sensitivity considered?

\[ ] Too many filters?

\[ ] Empty values considered?

\[ ] Device/source still reporting?

```



\---



\# 37. Quick Noisy-Query Checklist



```text

\[ ] Time range too large?

\[ ] Query too broad?

\[ ] Missing threshold?

\[ ] Service account noise?

\[ ] Management-agent noise?

\[ ] Known benign IP?

\[ ] Expected process?

\[ ] Aggregation needed?

\[ ] Alert grouping needed?

\[ ] Narrow exclusion justified?

```



\---



\# 38. Troubleshooting Principle



Use:



```text

OBSERVE

&#x20;  ↓

CONFIRM DATA

&#x20;  ↓

REDUCE COMPLEXITY

&#x20;  ↓

TEST ONE CONDITION

&#x20;  ↓

IDENTIFY FAILURE POINT

&#x20;  ↓

FIX

&#x20;  ↓

VALIDATE

&#x20;  ↓

DOCUMENT

```



Avoid changing several parts of the query simultaneously.



\---



\# 39. Good Query-Building Habit



Start:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

```



Then add:



```kusto

| where DeviceName =\~ "<DEVICE>"

```



Then:



```kusto

| where FileName =\~ "<PROCESS>"

```



Then:



```kusto

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   FileName,

&#x20;   ProcessCommandLine

```



Then add detection logic only after understanding the data.



\---



\# 40. Final Validation



Before saving an important query:



```text

\[ ] Query runs

\[ ] Results expected

\[ ] Time range appropriate

\[ ] Fields validated

\[ ] Comments added where useful

\[ ] Sensitive values removed

\[ ] False positives considered

\[ ] Query readable

\[ ] Detection use case documented

```



\---



\## Lessons Learned



\- Most KQL problems are easier to solve by simplifying the query.

\- `No results` does not automatically mean telemetry is missing.

\- Time range is one of the first things to check.

\- Different Microsoft security tables often use different field names.

\- Distinct-value queries are useful when you are unsure what values actually exist.

\- Filters should be added one at a time during troubleshooting.

\- Raw telemetry should be validated before aggregation or detection logic is added.

\- A noisy query should be investigated and tuned rather than immediately disabled.

\- Joining and parsing should only be introduced after simpler query stages are working.

\- Good formatting and comments make future troubleshooting much easier.

