\# KQL Joins and Unions



\## Overview



KQL can combine data from multiple tables so that related security events can be investigated together.



Two important operators are:



```text

join

union

```



They solve different problems.



```text

join

=

Match related records using a common field



union

=

Combine rows from multiple tables

```



\---



\# Why Correlation Matters



Security investigations often require more than one telemetry source.



Example:



```text

Logon Event

    ↓

Process Execution

    ↓

Network Connection

```



A single table may not contain the complete story.



Correlation helps answer questions such as:



```text

Did a successful logon lead to suspicious process execution?

Did PowerShell make an outbound connection?

Did the same user appear across several devices?

Did a suspicious IP appear in more than one data source?

```



\---



\# Basic join



A `join` combines matching rows from two datasets.



Basic structure:



```kusto

TableA

| join kind=inner (

    TableB

) on CommonField

```



\---



\# Example Concept



Suppose:



```text

Table A

DeviceName

User



Table B

DeviceName

Process

```



Joining on:



```text

DeviceName

```



can combine user and process information for the same device.



\---



\# inner join



`inner` returns records where a match exists in both datasets.



Example:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| project DeviceName, AccountName

| join kind=inner (

    DeviceProcessEvents

    | where Timestamp > ago(1d)

    | project DeviceName, FileName, ProcessCommandLine

) on DeviceName

```



This returns devices that have both:



```text

Logon activity

and

Process activity

```



\---



\# Important Join Warning



The previous example can produce many combinations because every matching row for a device may be paired with many rows from the other table.



For investigations, time and entity filters should normally be applied before joining.



\---



\# Better Join Pattern



Filter both sides first:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where AccountName =\~ "<USERNAME>"

| project

    LogonTime=Timestamp,

    DeviceName,

    AccountName,

    RemoteIP

| join kind=inner (

    DeviceProcessEvents

    | where Timestamp > ago(1d)

    | where AccountName =\~ "<USERNAME>"

    | project

        ProcessTime=Timestamp,

        DeviceName,

        AccountName,

        FileName,

        ProcessCommandLine

) on DeviceName, AccountName

```



This narrows the correlation.



\---



\# Correlating Logon and Process Activity



Example workflow:



```text

User Logs On

     ↓

Same User

     ↓

Same Device

     ↓

Process Executes

```



Query:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonSuccess"

| project

    DeviceName,

    AccountName,

    LogonTime=Timestamp,

    RemoteIP

| join kind=inner (

    DeviceProcessEvents

    | where Timestamp > ago(1d)

    | project

        DeviceName,

        AccountName,

        ProcessTime=Timestamp,

        FileName,

        ProcessCommandLine

) on DeviceName, AccountName

```



The resulting rows still require time analysis to determine whether the process actually occurred after the relevant logon.



\---



\# Add Time Correlation



Example:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonSuccess"

| project

    DeviceName,

    AccountName,

    LogonTime=Timestamp,

    RemoteIP

| join kind=inner (

    DeviceProcessEvents

    | where Timestamp > ago(1d)

    | project

        DeviceName,

        AccountName,

        ProcessTime=Timestamp,

        FileName,

        ProcessCommandLine

) on DeviceName, AccountName

| where ProcessTime between (

    LogonTime ..

    LogonTime + 10m

)

| order by LogonTime asc

```



This looks for processes executed within ten minutes after the logon.



\---



\# Join Process and Network Activity



A common security question is:



```text

Did a suspicious process make a network connection?

```



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName in\~ (

    "powershell.exe",

    "pwsh.exe"

)

| project

    DeviceName,

    ProcessId,

    ProcessTime=Timestamp,

    FileName,

    ProcessCommandLine

| join kind=inner (

    DeviceNetworkEvents

    | where Timestamp > ago(1d)

    | project

        DeviceName,

        InitiatingProcessId,

        NetworkTime=Timestamp,

        RemoteIP,

        RemotePort,

        RemoteUrl

) on DeviceName

| where ProcessId == InitiatingProcessId

```



Check actual schema/field availability before relying on specific ID fields.



\---



\# Simpler Process-to-Network Correlation



Sometimes the initiating process fields in `DeviceNetworkEvents` provide enough context without a join.



Example:



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName in\~ (

    "powershell.exe",

    "pwsh.exe"

)

| project

    Timestamp,

    DeviceName,

    InitiatingProcessFileName,

    InitiatingProcessCommandLine,

    RemoteIP,

    RemotePort,

    RemoteUrl

```



A join should only be used when it adds useful context.



\---



\# leftouter join



`leftouter` keeps all records from the left side, even if there is no match on the right.



Example:



```kusto

DeviceInfo

| summarize arg\_max(Timestamp, \*) by DeviceName

| project DeviceName, OSPlatform

| join kind=leftouter (

    DeviceProcessEvents

    | where Timestamp > ago(1d)

    | summarize ProcessEvents=count() by DeviceName

) on DeviceName

```



This can show devices even when they have no matching process events in the selected time range.



\---



\# leftanti join



`leftanti` returns rows from the left side that have no match on the right.



This can help answer:



```text

Which devices have not reported a specific event?

```



Example:



```kusto

DeviceInfo

| summarize arg\_max(Timestamp, \*) by DeviceName

| project DeviceName

| join kind=leftanti (

    DeviceProcessEvents

    | where Timestamp > ago(1d)

    | summarize by DeviceName

) on DeviceName

```



Use carefully because absence of a matching event does not automatically indicate a problem.



\---



\# leftsemi join



`leftsemi` returns left-side rows where a match exists on the right, without adding the right-side columns.



Conceptually:



```text

Show me devices

that also exist

in this other result set.

```



\---



\# Join Field Names



A join works most cleanly when both datasets use the same field name.



Example:



```kusto

... on DeviceName

```



If fields have different names, rename them before joining.



Example:



```kusto

SecurityEvent

| project DeviceName=Computer, Account

```



Now it can more easily correlate with tables using:



```text

DeviceName

```



\---



\# Rename Before Join



Example:



```kusto

SecurityEvent

| where EventID == 4625

| project

    TimeGenerated,

    DeviceName=Computer,

    Account

| join kind=inner (

    DeviceInfo

    | summarize arg\_max(Timestamp, \*) by DeviceName

    | project DeviceName, OSPlatform

) on DeviceName

```



\---



\# Duplicate Columns



After a join, KQL may create fields such as:



```text

DeviceName

DeviceName1

Timestamp

Timestamp1

```



Use `project` to return only what is useful.



Example:



```kusto

| project

    DeviceName,

    Account,

    OSPlatform

```



\---



\# Join Performance



Joins can be expensive when used against large datasets.



Before joining:



```text

Filter time

Filter entities

Select only required columns

Aggregate if appropriate

```



Poor pattern:



```text

Huge table

      JOIN

Huge table

```



Better:



```text

Filtered small result

        JOIN

Filtered small result

```



\---



\# union



`union` combines rows from multiple tables.



Basic example:



```kusto

union

    DeviceProcessEvents,

    DeviceNetworkEvents

```



This combines rows but does not automatically make their schemas identical.



\---



\# Search Multiple Tables



Example:



```kusto

union

    DeviceProcessEvents,

    DeviceFileEvents,

    DeviceRegistryEvents

| where Timestamp > ago(1d)

```



This can be useful for broad investigation, though each table has different columns.



\---



\# union with source



Use `withsource` to identify where each record originated.



```kusto

union withsource=SourceTable

    DeviceProcessEvents,

    DeviceFileEvents,

    DeviceRegistryEvents

| where Timestamp > ago(1d)

| project

    Timestamp,

    SourceTable,

    DeviceName,

    ActionType

```



This helps distinguish the originating table.



\---



\# Hunt a Device Across Several Tables



Example:



```kusto

union withsource=SourceTable

    DeviceProcessEvents,

    DeviceNetworkEvents,

    DeviceFileEvents,

    DeviceRegistryEvents,

    DeviceLogonEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

| project

    Timestamp,

    SourceTable,

    DeviceName,

    ActionType

| order by Timestamp asc

```



Because the tables have different schemas, some fields may be empty for some records.



\---



\# Timeline Using union



A broad timeline can be created by normalising fields.



Example:



```kusto

union

(

    DeviceProcessEvents

    | where Timestamp > ago(1d)

    | project

        Timestamp,

        DeviceName,

        EventType="Process",

        Detail=ProcessCommandLine

),

(

    DeviceNetworkEvents

    | where Timestamp > ago(1d)

    | project

        Timestamp,

        DeviceName,

        EventType="Network",

        Detail=strcat(

            RemoteIP,

            ":",

            tostring(RemotePort)

        )

),

(

    DeviceLogonEvents

    | where Timestamp > ago(1d)

    | project

        Timestamp,

        DeviceName,

        EventType="Logon",

        Detail=strcat(

            AccountName,

            " - ",

            ActionType

        )

)

| where DeviceName =\~ "<DEVICE-NAME>"

| order by Timestamp asc

```



This can create a simplified chronological investigation timeline.



\---



\# Why Normalise Before union?



Different tables contain different fields.



Instead of:



```text

ProcessCommandLine

RemoteIP

AccountName

RegistryKey

```



you can create common output fields:



```text

Timestamp

DeviceName

EventType

Detail

```



This makes the combined timeline easier to read.



\---



\# Union Sentinel Tables



You can also combine Sentinel/Log Analytics tables when there is a meaningful investigation reason.



Example:



```kusto

union withsource=SourceTable

    SecurityEvent,

    Syslog

| where TimeGenerated > ago(1h)

```



However, different log sources often use different schemas.



Normalisation may be needed.



\---



\# Defender vs Sentinel Timestamp



Remember:



```text

Defender tables

Timestamp



Log Analytics tables

TimeGenerated

```



If combining them conceptually, standardise the field.



Example:



```kusto

SecurityEvent

| project

    EventTime=TimeGenerated,

    Source="SecurityEvent"

```



and:



```kusto

DeviceProcessEvents

| project

    EventTime=Timestamp,

    Source="DeviceProcessEvents"

```



\---



\# Example Normalised Union



Where the environment supports access to both datasets in the same query context:



```kusto

union

(

    SecurityEvent

    | project

        EventTime=TimeGenerated,

        Source="SecurityEvent",

        Device=Computer

),

(

    DeviceProcessEvents

    | project

        EventTime=Timestamp,

        Source="DeviceProcessEvents",

        Device=DeviceName

)

| order by EventTime desc

```



Cross-service table availability depends on the portal and integration context.



\---



\# Join vs union



Use:



```text

join

```



when the question is:



```text

How are these records related?

```



Use:



```text

union

```



when the question is:



```text

Can I view these events together?

```



\---



\# Example Decision



Question:



```text

Which successful logons were followed

by PowerShell execution?

```



Use:



```text

join

```



Question:



```text

Show process, file and registry events

in one timeline.

```



Use:



```text

union

```



\---



\# Correlation Workflow



```text

Identify Entity

      ↓

Filter Relevant Tables

      ↓

Normalise Fields

      ↓

Join or Union

      ↓

Order by Time

      ↓

Investigate Sequence

```



\---



\# Avoid Over-Correlation



Not every event sharing a device or account is related.



For example:



```text

User logged on at 09:00



PowerShell ran at 16:00

```



A simple join may pair them together even though there is no meaningful relationship.



Always consider:



```text

Time

Device

User

Process

Session

Context

```



\---



\# Use Time Windows



Example:



```kusto

| where ProcessTime between (

    LogonTime ..

    LogonTime + 10m

)

```



Time proximity helps improve correlation quality.



\---



\# Security Example



Suppose investigation identifies:



```text

Remote logon

      ↓

PowerShell

      ↓

Outbound connection

```



You might first identify the logon in:



```text

DeviceLogonEvents

```



then investigate PowerShell using:



```text

DeviceProcessEvents

```



then investigate network activity using:



```text

DeviceNetworkEvents

```



A combination of targeted queries, joins, or a normalised union can build the timeline.



\---



\# Common Join Mistakes



```text

Joining very large tables without filtering

Joining only on DeviceName

Ignoring timestamps

Using the wrong join type

Keeping unnecessary columns

Assuming matching rows mean causation

Not checking duplicate results

```



\---



\# Common Union Mistakes



```text

Assuming schemas are identical

Ignoring source table

Combining unrelated telemetry

Using too many fields

Not normalising timestamp columns

Treating blank fields as missing telemetry

```



\---



\# Troubleshooting a Join



If a join returns no results:



```text

1\. Run left query independently

2\. Run right query independently

3\. Confirm join field exists

4\. Compare actual values

5\. Check case/casing

6\. Check time range

7\. Rename fields where needed

8\. Simplify join

```



\---



\# Troubleshooting union



If fields appear empty:



```text

Check whether that field exists

in every source table.

```



For example:



```text

ProcessCommandLine

```



will not naturally exist in every table.



Normalise the output.



\---



\# Quick Reference



```text

join kind=inner

Match records present in both sides



join kind=leftouter

Keep every left-side row and matching right data



join kind=leftanti

Return left-side rows with no match



join kind=leftsemi

Return left-side rows that have a match



union

Combine rows from multiple datasets



union withsource=

Show which source table produced each row

```



\---



\# Security Considerations



\- Correlation does not automatically establish causation.

\- Always consider timestamps and entity context.

\- Filter large datasets before joining.

\- Do not expose real incident identifiers in public examples.

\- Validate field values before building detections from joins.

\- Keep queries readable so other analysts can understand the correlation logic.



\---



\# Lessons Learned



\- `join` is useful when records need to be matched through a common entity.

\- `union` is useful for building combined views and timelines.

\- Filtering before joining improves both performance and accuracy.

\- Joining only on a hostname can produce misleading combinations.

\- Time proximity is important when correlating security events.

\- Normalising fields makes union-based timelines easier to read.

\- `withsource` is useful when combining multiple tables.

\- Correlated activity should still be validated manually before it is treated as part of the same incident.

