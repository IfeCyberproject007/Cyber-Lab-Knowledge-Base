\# Microsoft Defender XDR Hunting Queries



\## Overview



This page contains reusable KQL queries for Microsoft Defender XDR Advanced Hunting.



The queries cover common investigation areas including:



```text

Device health

Process execution

PowerShell

Authentication

Remote logons

Network activity

Files

Registry

Defender exclusions

Hashes

First / last seen

Investigation timelines

```



These queries should be treated as starting points and adapted to the environment and investigation.



\---



\# Core Defender Tables



```text

DeviceInfo

DeviceProcessEvents

DeviceNetworkEvents

DeviceLogonEvents

DeviceFileEvents

DeviceRegistryEvents

DeviceEvents

```



\---



\# 1. Check Reporting Devices



```kusto

DeviceInfo

| where Timestamp > ago(1d)

| summarize LastSeen=max(Timestamp) by DeviceName

| order by LastSeen desc

```



Useful when checking whether endpoints are providing recent telemetry.



\---



\# 2. Latest Device Information



```kusto

DeviceInfo

| summarize arg\_max(Timestamp, \*) by DeviceName

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   OSPlatform,

&#x20;   OSVersion,

&#x20;   RiskScore,

&#x20;   ExposureLevel

| order by DeviceName asc

```



Field availability can vary.



\---



\# 3. Hunt Processes on a Device



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



\---



\# 4. Hunt a Specific Process



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where FileName =\~ "<PROCESS-NAME>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   SHA1,

&#x20;   SHA256,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



\---



\# 5. Process First and Last Seen



```kusto

DeviceProcessEvents

| where Timestamp > ago(30d)

| where FileName =\~ "<PROCESS-NAME>"

| summarize

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp),

&#x20;   Executions=count(),

&#x20;   Devices=dcount(DeviceName),

&#x20;   DeviceList=make\_set(DeviceName, 20)

&#x20;   by FileName, SHA1

```



Useful for determining prevalence.



\---



\# 6. Rare Process Across Devices



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| summarize

&#x20;   Executions=count(),

&#x20;   DeviceCount=dcount(DeviceName),

&#x20;   Devices=make\_set(DeviceName, 20)

&#x20;   by FileName, SHA1

| where DeviceCount <= 2

| order by Executions asc

```



Rare does not automatically mean malicious.



\---



\# 7. PowerShell Activity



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

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



\---



\# 8. Suspicious PowerShell Indicators



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

| where ProcessCommandLine has\_any (

&#x20;   "-EncodedCommand",

&#x20;   "-ExecutionPolicy Bypass",

&#x20;   "-WindowStyle Hidden",

&#x20;   "DownloadString",

&#x20;   "Invoke-WebRequest",

&#x20;   "IEX",

&#x20;   "FromBase64String"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessAccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



These indicators require investigation context.



\---



\# 9. Tuned PowerShell Hunt



Example of removing validated management activity:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

| where InitiatingProcessFileName !\~ "gc\_worker.exe"

| where ProcessCommandLine has\_any (

&#x20;   "-EncodedCommand",

&#x20;   "-ExecutionPolicy Bypass",

&#x20;   "-WindowStyle Hidden",

&#x20;   "DownloadString",

&#x20;   "Invoke-WebRequest",

&#x20;   "IEX",

&#x20;   "FromBase64String"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessAccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

```



Exclusions should only be introduced after validation.



\---



\# 10. Investigate an Initiating Process



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where InitiatingProcessFileName =\~ "<PROCESS-NAME>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath,

&#x20;   InitiatingProcessSHA1,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



\---



\# 11. Command-Line Keyword Hunt



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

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



\---



\# 12. Encoded PowerShell



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where FileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

| where ProcessCommandLine has\_any (

&#x20;   "-EncodedCommand",

&#x20;   "-enc"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



Encoded PowerShell is not automatically malicious.



\---



\# 13. Failed Logons



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonFailed"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   RemoteIP,

&#x20;   LogonType

| order by Timestamp desc

```



\---



\# 14. Failed Logon Count



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonFailed"

| summarize

&#x20;   FailedAttempts=count(),

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp)

&#x20;   by AccountName, RemoteIP, DeviceName

| order by FailedAttempts desc

```



\---



\# 15. Failed Logon Threshold



```kusto

DeviceLogonEvents

| where Timestamp > ago(1h)

| where ActionType == "LogonFailed"

| summarize

&#x20;   FailedAttempts=count(),

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp)

&#x20;   by AccountName, RemoteIP, DeviceName

| where FailedAttempts > 5

| order by FailedAttempts desc

```



The threshold should be tuned to the environment.



\---



\# 16. Successful Logons



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where ActionType == "LogonSuccess"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   RemoteIP,

&#x20;   LogonType

| order by Timestamp desc

```



Always verify the actual `ActionType` values available in the environment.



\---



\# 17. Remote Logon Activity



Start broad:



```kusto

DeviceLogonEvents

| where Timestamp > ago(1d)

| where isnotempty(RemoteIP)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   RemoteIP,

&#x20;   LogonType,

&#x20;   ActionType

| order by Timestamp desc

```



Then narrow based on the actual `LogonType` values observed.



\---



\# 18. Account Across Devices



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where AccountName =\~ "<ACCOUNT-NAME>"

| summarize

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp),

&#x20;   Events=count()

&#x20;   by DeviceName, RemoteIP, LogonType

| order by LastSeen desc

```



\---



\# 19. Accounts Using Many Source IPs



```kusto

DeviceLogonEvents

| where Timestamp > ago(7d)

| where isnotempty(RemoteIP)

| summarize

&#x20;   UniqueSourceIPs=dcount(RemoteIP),

&#x20;   SourceIPs=make\_set(RemoteIP, 20)

&#x20;   by AccountName

| order by UniqueSourceIPs desc

```



This is an investigation aid rather than proof of account compromise.



\---



\# 20. Network Activity



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1d)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   RemoteUrl,

&#x20;   Protocol,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



\---



\# 21. Network Activity for a Device



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

| project

&#x20;   Timestamp,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   RemoteUrl,

&#x20;   Protocol,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



\---



\# 22. Hunt a Remote IP



```kusto

DeviceNetworkEvents

| where Timestamp > ago(7d)

| where RemoteIP == "<IP-ADDRESS>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



\---



\# 23. Network Connections from PowerShell



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   RemoteIP,

&#x20;   RemotePort,

&#x20;   RemoteUrl,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



\---



\# 24. File Activity



```kusto

DeviceFileEvents

| where Timestamp > ago(1d)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   SHA1,

&#x20;   SHA256,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



\---



\# 25. Hunt a Specific File



```kusto

DeviceFileEvents

| where Timestamp > ago(7d)

| where FileName =\~ "<FILE-NAME>"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   SHA1,

&#x20;   SHA256,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



\---



\# 26. Hunt by SHA256



```kusto

DeviceFileEvents

| where Timestamp > ago(30d)

| where SHA256 == "<SHA256-HASH>"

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



\# 27. Hash Prevalence



```kusto

DeviceFileEvents

| where Timestamp > ago(30d)

| where SHA256 == "<SHA256-HASH>"

| summarize

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp),

&#x20;   Devices=dcount(DeviceName),

&#x20;   DeviceList=make\_set(DeviceName, 50)

```



\---



\# 28. PowerShell-Created Files



```kusto

DeviceFileEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   SHA256,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



\---



\# 29. Registry Activity



```kusto

DeviceRegistryEvents

| where Timestamp > ago(1d)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



\---



\# 30. Registry Run-Key Persistence



```kusto

DeviceRegistryEvents

| where Timestamp > ago(7d)

| where RegistryKey has\_any (

&#x20;   @"\\Software\\Microsoft\\Windows\\CurrentVersion\\Run",

&#x20;   @"\\Software\\Microsoft\\Windows\\CurrentVersion\\RunOnce"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



Run keys have legitimate uses, so investigate context.



\---



\# 31. Defender Exclusion Changes



```kusto

DeviceRegistryEvents

| where Timestamp > ago(7d)

| where RegistryKey contains "Windows Defender"

| where RegistryKey contains "Exclusions"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



Unexpected security-control exclusions should be investigated.



\---



\# 32. PowerShell Registry Activity



```kusto

DeviceRegistryEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName in\~ (

&#x20;   "powershell.exe",

&#x20;   "pwsh.exe"

)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



\---



\# 33. Explore DeviceEvents



Start by discovering available event types:



```kusto

DeviceEvents

| where Timestamp > ago(1d)

| summarize Events=count() by ActionType

| order by Events desc

```



Then investigate an interesting action type:



```kusto

DeviceEvents

| where Timestamp > ago(1d)

| where ActionType == "<ACTION-TYPE>"

| order by Timestamp desc

```



\---



\# 34. Device Investigation Around a Known Time



```kusto

let StartTime = datetime(2026-08-01 14:00:00);

let EndTime   = datetime(2026-08-01 14:30:00);



DeviceProcessEvents

| where Timestamp between (StartTime .. EndTime)

| where DeviceName =\~ "<DEVICE-NAME>"

| project

&#x20;   Timestamp,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

| order by Timestamp asc

```



Replace the example values with the actual investigation time.



\---



\# 35. Process Timeline Around an Alert



```kusto

let AlertTime = datetime(2026-08-01 14:15:00);



DeviceProcessEvents

| where Timestamp between (

&#x20;   AlertTime - 15m

&#x20;   ..

&#x20;   AlertTime + 15m

)

| where DeviceName =\~ "<DEVICE-NAME>"

| project

&#x20;   Timestamp,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

| order by Timestamp asc

```



\---



\# 36. Simplified Multi-Table Device Timeline



```kusto

union

(

&#x20;   DeviceProcessEvents

&#x20;   | project

&#x20;       Timestamp,

&#x20;       DeviceName,

&#x20;       EventType="Process",

&#x20;       Detail=ProcessCommandLine

),

(

&#x20;   DeviceNetworkEvents

&#x20;   | project

&#x20;       Timestamp,

&#x20;       DeviceName,

&#x20;       EventType="Network",

&#x20;       Detail=strcat(

&#x20;           RemoteIP,

&#x20;           ":",

&#x20;           tostring(RemotePort)

&#x20;       )

),

(

&#x20;   DeviceLogonEvents

&#x20;   | project

&#x20;       Timestamp,

&#x20;       DeviceName,

&#x20;       EventType="Logon",

&#x20;       Detail=strcat(

&#x20;           AccountName,

&#x20;           " - ",

&#x20;           ActionType

&#x20;       )

)

| where Timestamp > ago(1d)

| where DeviceName =\~ "<DEVICE-NAME>"

| order by Timestamp asc

```



This creates a simplified investigation timeline.



\---



\# 37. First Suspicious Activity



When hunting a known process:



```kusto

DeviceProcessEvents

| where Timestamp > ago(30d)

| where FileName =\~ "<PROCESS-NAME>"

| summarize arg\_min(Timestamp, \*) by DeviceName

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine

```



\---



\# 38. Last Suspicious Activity



```kusto

DeviceProcessEvents

| where Timestamp > ago(30d)

| where FileName =\~ "<PROCESS-NAME>"

| summarize arg\_max(Timestamp, \*) by DeviceName

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine

```



\---



\# 39. Process Across Environment



```kusto

DeviceProcessEvents

| where Timestamp > ago(7d)

| where FileName =\~ "<PROCESS-NAME>"

| summarize

&#x20;   FirstSeen=min(Timestamp),

&#x20;   LastSeen=max(Timestamp),

&#x20;   Executions=count(),

&#x20;   Devices=dcount(DeviceName),

&#x20;   DeviceList=make\_set(DeviceName, 50)

&#x20;   by FileName, SHA1

```



This can help determine whether an artefact is isolated or widespread.



\---



\# 40. Quick Device Investigation



When an alert identifies a device, a practical order is:



```text

1\. DeviceInfo

2\. DeviceLogonEvents

3\. DeviceProcessEvents

4\. DeviceNetworkEvents

5\. DeviceFileEvents

6\. DeviceRegistryEvents

7\. DeviceEvents

```



Think:



```text

WHO

&#x20;↓

WHAT EXECUTED

&#x20;↓

WHERE IT CONNECTED

&#x20;↓

WHAT IT CREATED

&#x20;↓

WHAT IT CHANGED

```



\---



\# Investigation Pivot Workflow



```text

Alert

&#x20; ↓

Device

&#x20; ↓

User

&#x20; ↓

Process

&#x20; ↓

Command Line

&#x20; ↓

File / Hash

&#x20; ↓

Remote IP

&#x20; ↓

Registry

&#x20; ↓

Other Devices

```



Each artefact can become the starting point for another query.



\---



\# Query Development Workflow



```text

Start Broad

&#x20;   ↓

Confirm Telemetry

&#x20;   ↓

Filter Time

&#x20;   ↓

Filter Device

&#x20;   ↓

Filter Behaviour

&#x20;   ↓

Review Context

&#x20;   ↓

Pivot

```



\---



\# When a Query Returns No Results



Start broad:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| take 20

```



Then progressively add:



```text

Device

Process

Account

Command line

Indicator

```



Do not add every filter simultaneously while troubleshooting.



\---



\# Hunting vs Detection



A hunting query is designed for investigation.



A custom detection is designed for continuous monitoring.



```text

Hunting Query

&#x20;    ↓

Validate Behaviour

&#x20;    ↓

Understand Normal Activity

&#x20;    ↓

Tune

&#x20;    ↓

Custom Detection

```



Do not automatically convert every hunting query into a detection.



\---



\# Important Hunting Principles



```text

Process name alone is not enough.



IP reputation alone is not enough.



A hash alone may not explain execution context.



A suspicious keyword is not proof of compromise.



Rare does not automatically mean malicious.



High event volume does not automatically mean malicious.



Correlation provides stronger evidence.

```



\---



\# Security Considerations



\- Replace placeholders before running queries.

\- Validate field names against the current schema.

\- Use appropriate time ranges.

\- Investigate initiating processes.

\- Correlate process, network, file, registry and logon activity.

\- Validate exclusions before using them in detections.

\- Avoid publishing real incident information in a public repository.

\- Remove internal hostnames, usernames, IP addresses, hashes, tokens and other sensitive information where appropriate.

\- Never commit credentials or secrets to GitHub.



\---



\# Quick Investigation Checklist



```text

\[ ] Device reporting?

\[ ] User identified?

\[ ] Logon reviewed?

\[ ] Process reviewed?

\[ ] Parent/initiating process reviewed?

\[ ] Command line reviewed?

\[ ] Network connections reviewed?

\[ ] Files reviewed?

\[ ] Hash prevalence checked?

\[ ] Registry reviewed?

\[ ] Timeline established?

\[ ] Other devices checked?

\[ ] Findings documented?

```



\---



\# Lessons Learned



\- Advanced Hunting is most effective when multiple telemetry sources are correlated.

\- Start broad before applying narrow filters.

\- Parent and initiating-process context can distinguish legitimate automation from suspicious execution.

\- Authentication activity can provide important context before process execution.

\- Process telemetry should be correlated with network, file and registry activity.

\- First-seen, last-seen and prevalence queries help determine scope.

\- Hunting queries should be adapted to the environment rather than treated as universal detections.

\- Detection engineering should follow validated hunting and tuning.

