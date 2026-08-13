\# KQL Filtering and Searching



\## Overview



Filtering is one of the most important skills when using Kusto Query Language (KQL).



Security telemetry can contain thousands or millions of events. Effective filtering allows an analyst to reduce that data to the events relevant to an investigation.



A useful approach is:



```text

Large Dataset

&#x20;    ↓

Time Filter

&#x20;    ↓

Device / User

&#x20;    ↓

Activity Type

&#x20;    ↓

Indicator

&#x20;    ↓

Relevant Events

```



The objective is not simply to make a query return fewer rows.



The objective is to return the \*\*right rows without accidentally excluding important evidence\*\*.



\---



\# The `where` Operator



`where` filters rows based on a condition.



Example:



```kusto

SecurityEvent

| where EventID == 4625

```



This returns Windows failed-logon events.



\---



\# Multiple `where` Statements



Filters can be separated:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

| where Computer contains "dc"

```



This is often easier to troubleshoot than placing everything on one line.



\---



\# Combined Conditions



The same query can be written:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

&#x20;   and EventID == 4625

&#x20;   and Computer contains "dc"

```



Both approaches are valid.



During investigation, separate filters can make query development easier.



\---



\# AND



Use `and` when all conditions must be true.



```kusto

DeviceProcessEvents

| where FileName =\~ "powershell.exe"

&#x20;   and ProcessCommandLine contains "EncodedCommand"

```



Conceptually:



```text

PowerShell

&#x20;   AND

EncodedCommand

```



Both must match.



\---



\# OR



Use `or` when either condition may match.



```kusto

DeviceProcessEvents

| where FileName =\~ "powershell.exe"

&#x20;   or FileName =\~ "pwsh.exe"

```



\---



\# Parentheses



Use parentheses when combining complex logic.



```kusto

DeviceProcessEvents

| where

&#x20;   (FileName =\~ "powershell.exe" or FileName =\~ "pwsh.exe")

&#x20;   and ProcessCommandLine contains "EncodedCommand"

```



Parentheses make the intended logic clear.



\---



\# Exact String Matching



Case-sensitive:



```kusto

DeviceProcessEvents

| where FileName == "powershell.exe"

```



Case-insensitive:



```kusto

DeviceProcessEvents

| where FileName =\~ "powershell.exe"

```



For security hunting, case-insensitive matching is often useful where casing is not important.



\---



\# Not Equal



Case-sensitive:



```kusto

| where FileName != "powershell.exe"

```



Case-insensitive:



```kusto

| where FileName !\~ "powershell.exe"

```



Example:



```kusto

DeviceProcessEvents

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| where InitiatingProcessFileName !\~ "gc\_worker.exe"

```



This removes events where the initiating process matches `gc\_worker.exe`.



\---



\# `in`



Use `in` when checking several exact values.



```kusto

DeviceProcessEvents

| where FileName in (

&#x20;   "powershell.exe",

&#x20;   "cmd.exe",

&#x20;   "wscript.exe"

)

```



\---



\# `in\~`



Use `in\~` for case-insensitive matching:



```kusto

DeviceProcessEvents

| where FileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe",

&#x20;   "cmd.exe"

)

```



This is especially useful for executable names.



\---



\# NOT IN



Exclude several values:



```kusto

DeviceProcessEvents

| where FileName !in\~ (

&#x20;   "explorer.exe",

&#x20;   "svchost.exe"

)

```



Exclusions should be used carefully in detection engineering.



\---



\# `contains`



`contains` searches for a character sequence anywhere within a string.



Example:



```kusto

DeviceProcessEvents

| where ProcessCommandLine contains "DownloadString"

```



This can match the text even when it appears inside a larger string.



\---



\# `!contains`



Exclude strings containing a value:



```kusto

DeviceProcessEvents

| where ProcessCommandLine !contains "known-script.ps1"

```



Be cautious with exclusions because attackers may imitate expected command-line patterns.



\---



\# `has`



`has` searches for a term/token.



Example:



```kusto

DeviceProcessEvents

| where ProcessCommandLine has "powershell"

```



This is often more efficient and semantically precise when searching for complete terms.



\---



\# `has` vs `contains`



These should not automatically be treated as identical.



Example data:



```text

powershell.exe -ExecutionPolicy Bypass

```



A query using:



```kusto

contains "power"

```



may match because the characters occur inside `powershell`.



But:



```kusto

has "power"

```



may not match because `power` is not necessarily represented as a complete indexed term.



Think broadly:



```text

contains

&#x20;  ↓

character sequence



has

&#x20;  ↓

term/token

```



Always test against actual telemetry.



\---



\# `has\_any`



Search for any value from a list:



```kusto

DeviceProcessEvents

| where ProcessCommandLine has\_any (

&#x20;   "-EncodedCommand",

&#x20;   "-ExecutionPolicy",

&#x20;   "DownloadString",

&#x20;   "Invoke-WebRequest",

&#x20;   "FromBase64String"

)

```



This is useful for security detections.



\---



\# `has\_all`



Require all specified terms:



```kusto

DeviceProcessEvents

| where ProcessCommandLine has\_all (

&#x20;   "powershell",

&#x20;   "EncodedCommand"

)

```



Use this only where requiring every term matches the intended behaviour.



\---



\# `startswith`



```kusto

SecurityEvent

| where Account startswith "admin"

```



This could identify accounts using a particular naming convention.



\---



\# `endswith`



```kusto

DeviceFileEvents

| where FileName endswith ".ps1"

```



Useful for identifying file extensions.



\---



\# Case-Insensitive Variants



KQL provides case-insensitive variants for several string operators.



For example:



```kusto

startswith\_cs

endswith\_cs

contains\_cs

```



The `\_cs` variants are case-sensitive.



Know whether casing matters before selecting the operator.



\---



\# Search for PowerShell Scripts



```kusto

DeviceFileEvents

| where Timestamp > ago(7d)

| where FileName endswith ".ps1"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



\---



\# Search Command Lines



Command-line hunting is particularly useful because process names alone provide limited context.



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where ProcessCommandLine contains "Invoke-WebRequest"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine

```



\---



\# Search for Multiple Suspicious Indicators



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where ProcessCommandLine has\_any (

&#x20;   "certutil",

&#x20;   "bitsadmin",

&#x20;   "DownloadString",

&#x20;   "Invoke-WebRequest",

&#x20;   "FromBase64String"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



A keyword match should trigger investigation, not an automatic assumption of malicious activity.



\---



\# Filtering by Device



Exact case-insensitive match:



```kusto

DeviceProcessEvents

| where DeviceName =\~ "<DEVICE-NAME>"

```



Partial search:



```kusto

DeviceProcessEvents

| where DeviceName contains "server"

```



Use exact matching when you already know the device.



\---



\# Filtering by Account



```kusto

DeviceLogonEvents

| where AccountName =\~ "<USERNAME>"

```



Partial:



```kusto

DeviceLogonEvents

| where AccountName contains "admin"

```



\---



\# Filtering by IP Address



```kusto

DeviceNetworkEvents

| where RemoteIP == "<IP-ADDRESS>"

```



IP addresses should normally be matched exactly.



\---



\# Multiple IP Addresses



```kusto

DeviceNetworkEvents

| where RemoteIP in (

&#x20;   "<IP-1>",

&#x20;   "<IP-2>",

&#x20;   "<IP-3>"

)

```



\---



\# Filter Remote Port



```kusto

DeviceNetworkEvents

| where RemotePort == 443

```



Multiple ports:



```kusto

DeviceNetworkEvents

| where RemotePort in (22, 3389, 5985, 5986)

```



A port number alone does not prove which application or protocol was actually used.



\---



\# Filter by URL



```kusto

DeviceNetworkEvents

| where RemoteUrl contains "example"

```



Where the exact domain is known, use the most precise field/operator supported by the telemetry.



\---



\# Filter Failed Logons



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonFailed"

```



Then narrow:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonFailed"

| where isnotempty(RemoteIP)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   RemoteIP,

&#x20;   LogonType

```



\---



\# Filtering Empty Values



Find empty fields:



```kusto

DeviceLogonEvents

| where isempty(RemoteIP)

```



Find populated fields:



```kusto

DeviceLogonEvents

| where isnotempty(RemoteIP)

```



This can be useful when investigating remote authentication.



\---



\# Filtering by Process Path



```kusto

DeviceProcessEvents

| where FolderPath contains @"\\Windows\\System32\\"

```



The `@` prefix is useful for strings containing backslashes.



\---



\# Filtering an Initiating Process Path



```kusto

DeviceProcessEvents

| where InitiatingProcessFolderPath contains

&#x20;   @"\\AzureConnectedMachineAgent\\"

```



Process path can provide stronger context than process name alone.



\---



\# Filtering by Hash



Example SHA256:



```kusto

DeviceFileEvents

| where SHA256 == "<SHA256-HASH>"

```



Hashes should normally be matched exactly.



\---



\# Search Across Several Devices



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where DeviceName in\~ (

&#x20;   "device01",

&#x20;   "device02",

&#x20;   "server01"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   FileName,

&#x20;   ProcessCommandLine

```



\---



\# Filtering Windows Security Events



Failed logon:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

```



Successful logon:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4624

```



Both:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID in (4624, 4625)

```



\---



\# Filtering Syslog



```kusto

Syslog

| where TimeGenerated > ago(1h)

| where ProcessName == "filterlog"

```



Then:



```kusto

Syslog

| where TimeGenerated > ago(1h)

| where ProcessName == "filterlog"

| where SyslogMessage contains "block"

```



Always inspect actual message structure before relying on a string filter.



\---



\# Progressive Filtering



One of the safest ways to build a query is progressively.



Start:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

```



Then:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE>"

```



Then:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE>"

| where FileName =\~ "powershell.exe"

```



Finally:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE>"

| where FileName =\~ "powershell.exe"

| where ProcessCommandLine contains "EncodedCommand"

```



If results disappear, you know which filter caused it.



\---



\# Filtering Too Early



A common mistake is:



```text

No Results

```



followed by the assumption:



```text

No activity occurred.

```



The real cause could be:



```text

Wrong time range

Wrong device name

Wrong field

Wrong operator

Case mismatch

Overly restrictive filter

```



Always validate the underlying data first.



\---



\# Exclusions in Detection Engineering



Exclusions can reduce false or benign positives.



Example:



```kusto

| where InitiatingProcessFileName !\~ "gc\_worker.exe"

```



But every exclusion creates some reduction in visibility.



Before excluding, validate:



```text

Process

Path

Publisher

Hash

Account

Device

Expected behaviour

Command line

```



\---



\# Narrow vs Broad Exclusion



Broad:



```kusto

| where FileName !\~ "powershell.exe"

```



This removes all PowerShell activity.



That would defeat a PowerShell detection.



Narrower:



```kusto

| where InitiatingProcessFileName !\~ "gc\_worker.exe"

```



Better still, where appropriate, combine additional validated context such as path or device scope.



\---



\# Filter Before Project



Generally:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName =\~ "powershell.exe"

| project Timestamp, DeviceName, ProcessCommandLine

```



is easier to reason about than removing columns before you finish filtering.



Do not `project` away fields you still need later in the query.



\---



\# Security Hunting Pattern



A practical filtering sequence is:



```text

TIME

&#x20;↓

DEVICE

&#x20;↓

USER

&#x20;↓

PROCESS

&#x20;↓

COMMAND LINE

&#x20;↓

INDICATOR

&#x20;↓

CONTEXT

```



Not every investigation requires every step.



\---



\# Example Investigation



Suppose suspicious PowerShell activity is reported.



Start:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName in\~ ("powershell.exe", "pwsh.exe")

```



Then inspect:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



Then search suspicious indicators:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| where ProcessCommandLine has\_any (

&#x20;   "-EncodedCommand",

&#x20;   "DownloadString",

&#x20;   "Invoke-WebRequest",

&#x20;   "IEX"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

```



This progression preserves context while narrowing the investigation.



\---



\# Common Filtering Mistakes



```text

Using the wrong field

Using too small a time range

Case-sensitive comparison when unnecessary

Confusing has with contains

Adding too many filters at once

Using broad exclusions

Filtering before understanding normal behaviour

Assuming a keyword means malicious

```



\---



\# Filtering Checklist



```text

\[ ] Correct table selected

\[ ] Time range appropriate

\[ ] Field exists

\[ ] Field contains expected values

\[ ] Case sensitivity considered

\[ ] Exact vs partial matching considered

\[ ] Filters added progressively

\[ ] Exclusions validated

\[ ] Results manually reviewed

\[ ] Query tested against known activity

```



\---



\# Quick Reference



```text

==          Exact case-sensitive equality

=\~          Case-insensitive equality

!=          Case-sensitive inequality

!\~          Case-insensitive inequality



in          Match values

in\~         Case-insensitive match values

!in         Exclude values

!in\~        Case-insensitive exclusion



contains    Character sequence

has         Term/token

has\_any     Any listed term

has\_all     All listed terms



startswith  Starts with value

endswith    Ends with value



isempty     Field empty

isnotempty  Field populated



and         Both conditions

or          Either condition

```



\---



\# Lessons Learned



\- Good KQL filtering reduces noise without unnecessarily removing evidence.

\- Start broad and narrow progressively.

\- Exact matching is preferable when the exact device, account, hash, or IP is already known.

\- `has` and `contains` should be selected deliberately.

\- Case-insensitive operators are useful when casing is not relevant.

\- Command-line context is often more useful than process name alone.

\- A suspicious keyword is an investigation lead, not proof of compromise.

\- Exclusions should be narrow, validated, documented, and periodically reviewed.

\- If a query suddenly returns no results, remove the most recent filter before assuming the telemetry disappeared.

