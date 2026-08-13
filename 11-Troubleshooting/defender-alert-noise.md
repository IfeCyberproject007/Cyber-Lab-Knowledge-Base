\# Troubleshooting Microsoft Defender Alert Noise



\## Overview



Security detections can generate alerts for legitimate administrative or system activity.



This document describes the process used to investigate and tune suspicious PowerShell activity detected in Microsoft Defender XDR.



The objective was not simply to suppress the alert, but to determine:



```text

What executed?

What started it?

Where did the parent process originate?

Was the behaviour expected?

Can the detection be safely tuned?

```



This approach helps reduce false positives while preserving useful detection coverage.



\---



\# Scenario



A custom Microsoft Defender XDR detection was created to identify potentially suspicious PowerShell execution.



The detection looked for command-line indicators such as:



```text

\-EncodedCommand

\-ExecutionPolicy Bypass

\-WindowStyle Hidden

DownloadString

Invoke-WebRequest

IEX

FromBase64String

```



Example detection logic:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| where ProcessCommandLine has\_any (

&#x20;   "-EncodedCommand",

&#x20;   "-ExecutionPolicy Bypass",

&#x20;   "-WindowStyle Hidden",

&#x20;   "DownloadString",

&#x20;   "Invoke-WebRequest",

&#x20;   "IEX",

&#x20;   "FromBase64String"

)

```



The query returned PowerShell activity that required investigation.



\---



\# Initial Observation



One recurring initiating process was:



```text

gc\_worker.exe

```



PowerShell was being launched from:



```text

C:\\Windows\\System32\\WindowsPowerShell\\v1.0\\powershell.exe

```



The presence of PowerShell and suspicious-looking command-line characteristics alone was not enough to classify the activity as malicious.



Further investigation was required.



\---



\# Step 1 – Identify the Parent Process



The first investigation step was to determine which process launched PowerShell.



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath

| order by Timestamp desc

```



The initiating process was identified as:



```text

gc\_worker.exe

```



\---



\# Step 2 – Check the Process Path



The process name alone should not be trusted.



A malicious executable can use the same filename as a legitimate application.



The initiating process path was therefore reviewed.



Observed path:



```text

C:\\Program Files\\AzureConnectedMachineAgent\\GCArcService2\\GC\\gc\_worker.exe

```



This strongly suggested that the process was associated with the Azure Connected Machine Agent installed on the server.



\---



\# Step 3 – Understand the Software Context



The affected server was connected to Azure using Azure Arc.



The presence of:



```text

AzureConnectedMachineAgent

```



was therefore expected.



The investigation now had additional context:



```text

Known Azure Arc server

&#x20;       ↓

Azure Connected Machine Agent installed

&#x20;       ↓

gc\_worker.exe under agent directory

&#x20;       ↓

PowerShell child process

```



This reduced suspicion but did not by itself prove that the activity was safe.



\---



\# Step 4 – Review the Command Line



Review the full PowerShell command line:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName =\~ "gc\_worker.exe"

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath

| order by Timestamp desc

```



Questions to consider:



```text

What command was executed?

Was the command expected for system management?

Was encoded content present?

Was external content downloaded?

Was a security control modified?

Did the process create files?

Did it make network connections?

```



\---



\# Step 5 – Check Frequency and Scope



Determine whether the behaviour occurs on:



```text

One device

Several Azure Arc devices

All managed servers

```



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName =\~ "gc\_worker.exe"

| summarize

&#x20;   Events = count(),

&#x20;   FirstSeen = min(Timestamp),

&#x20;   LastSeen = max(Timestamp)

&#x20;   by DeviceName

| order by Events desc

```



Repeated similar activity across systems running the same management agent can provide useful context.



\---



\# Step 6 – Investigate the Process Hash



Where available, review the process hash.



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName =\~ "gc\_worker.exe"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath,

&#x20;   InitiatingProcessSHA1,

&#x20;   InitiatingProcessSHA256

| distinct

&#x20;   DeviceName,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath,

&#x20;   InitiatingProcessSHA1,

&#x20;   InitiatingProcessSHA256

```



Hash information can be correlated with:



```text

Defender file information

Threat intelligence

Digital signature

Known-good software

Other devices

```



A hash should be treated as one piece of evidence rather than the sole basis for classification.



\---



\# Step 7 – Check Digital Signature



On the endpoint, PowerShell can be used to inspect the executable signature:



```powershell

Get-AuthenticodeSignature "C:\\Program Files\\AzureConnectedMachineAgent\\GCArcService2\\GC\\gc\_worker.exe"

```



Review:



```text

Status

SignerCertificate

Subject

Issuer

```



A valid expected signature provides additional evidence about the executable.



\---



\# Step 8 – Correlate Network Activity



Check whether the process generated network connections.



```kusto

DeviceNetworkEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName =\~ "gc\_worker.exe"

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



Investigate unexpected:



```text

External IP addresses

Domains

Ports

Connection frequency

```



Expected cloud-management communication should still be validated rather than automatically trusted.



\---



\# Step 9 – Correlate File Activity



Check files created or modified by the initiating process:



```kusto

DeviceFileEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName =\~ "gc\_worker.exe"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   FileName,

&#x20;   FolderPath,

&#x20;   SHA256,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



Look for:



```text

Unexpected executables

Scripts

Archives

Temporary payloads

Unusual directories

```



\---



\# Step 10 – Check Registry Activity



```kusto

DeviceRegistryEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName =\~ "gc\_worker.exe"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



Pay particular attention to unexpected changes involving:



```text

Persistence

Security controls

Defender exclusions

Startup configuration

Services

```



\---



\# Step 11 – Review Device Timeline



Microsoft Defender XDR Device Timeline can provide chronological context.



Review activity around the detection time:



```text

Parent process

PowerShell execution

Network connection

File creation

Registry changes

Authentication

Defender alerts

```



The timeline can help determine whether the PowerShell event is isolated or part of a larger attack sequence.



\---



\# Investigation Result



The recurring activity was associated with:



```text

gc\_worker.exe

```



located under:



```text

C:\\Program Files\\AzureConnectedMachineAgent\\

```



The affected system was known to use Azure Arc.



The activity was therefore identified as expected Azure Connected Machine Agent behaviour in the lab context after investigation.



The next objective was to reduce this known noise without weakening the entire PowerShell detection.



\---



\# Incorrect Tuning Approach



A poor response would be:



```text

PowerShell caused false positives

&#x20;       ↓

Exclude powershell.exe

```



This would significantly reduce detection visibility.



Another poor approach would be:



```text

Alert looks legitimate

&#x20;       ↓

Ignore all future alerts

```



Both approaches create unnecessary detection gaps.



\---



\# Better Tuning Approach



Exclude the validated initiating process while retaining the suspicious PowerShell indicators.



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where FileName in\~ ("powershell.exe", "pwsh.exe")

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

&#x20;   AccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath,

&#x20;   ProcessCommandLine

```



This reduces known noise while preserving visibility into suspicious PowerShell launched by other processes.



\---



\# Important Security Consideration



Filename-only exclusions should be used carefully.



This:



```kusto

InitiatingProcessFileName !\~ "gc\_worker.exe"

```



is simple and useful in a controlled lab, but a production detection may require stronger validation.



For example, consider correlating:



```text

Filename

Expected folder path

Digital signature

Hash

Device role

Expected software installation

```



This reduces the risk of trusting a malicious executable simply because it uses the same filename.



\---



\# More Specific Hunting Logic



For investigation, the expected path can also be examined:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| where InitiatingProcessFileName =\~ "gc\_worker.exe"

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessFolderPath,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



Verify that the path is consistent with the expected Azure Connected Machine Agent installation.



\---



\# Detection Tuning Workflow



```text

Detection fires

&#x20;     ↓

Review event

&#x20;     ↓

Identify process

&#x20;     ↓

Identify parent process

&#x20;     ↓

Check path

&#x20;     ↓

Check command line

&#x20;     ↓

Check hash/signature

&#x20;     ↓

Correlate network/file/registry activity

&#x20;     ↓

Understand business/system context

&#x20;     ↓

Classify activity

&#x20;     ↓

Tune if appropriate

&#x20;     ↓

Retest detection

```



\---



\# False Positive vs Benign Positive



It is useful to distinguish between:



```text

False Positive

```



and:



```text

Benign Positive

```



A detection may correctly identify behaviour matching its logic even when the activity is legitimate.



For example:



```text

Detection:

PowerShell with suspicious command-line characteristic



Observed:

PowerShell legitimately launched by a management agent

```



The detection logic worked as designed.



The event may therefore be better described as legitimate/benign activity requiring tuning rather than a completely incorrect detection.



\---



\# Validate the Tuned Query



After adding the exclusion, rerun the query.



Confirm:



```text

Known gc\_worker.exe activity removed

Other suspicious PowerShell activity still returned

Query still executes successfully

Required telemetry still available

```



Never assume that a tuning change works without testing it.



\---



\# Test Detection Coverage



A useful tuning principle is:



```text

Reduce Noise

&#x20;    +

Preserve Detection

```



not:



```text

Reduce Noise

&#x20;    =

Remove Detection

```



The tuned query should still identify suspicious PowerShell initiated by other processes.



\---



\# Document the Exclusion



For every detection exclusion, document:



```text

What was excluded?

Why was it excluded?

Who/what validated it?

What evidence supported the decision?

What detection coverage remains?

When should the exclusion be reviewed?

```



This is particularly important in production environments.



\---



\# Troubleshooting Matrix



| Observation | Investigation |

|---|---|

| PowerShell detection fires repeatedly | Review command line and parent process |

| Same parent appears repeatedly | Investigate parent software |

| Parent located in expected software directory | Validate signature/hash/context |

| Unexpected parent path | Increase investigation priority |

| Unexpected external connections | Investigate destination |

| Security settings modified | Investigate potential defence evasion |

| Same legitimate management behaviour across servers | Consider careful tuning |

| Exclusion removes too many events | Make exclusion more specific |



\---



\# MITRE ATT\&CK Context



Suspicious PowerShell activity may relate to techniques such as:



```text

T1059.001 – PowerShell

```



However, the presence of PowerShell does not establish malicious intent.



MITRE ATT\&CK should provide investigation context rather than being used as proof that an attack occurred.



\---



\# Key Detection Engineering Principle



A useful detection should balance:



```text

Visibility

&#x20;  +

Fidelity

&#x20;  +

Operational Value

```



Too broad:



```text

High noise

Analyst fatigue

Legitimate activity dominates

```



Too narrow:



```text

Missed activity

Detection gaps

Reduced visibility

```



Tuning should improve signal quality without unnecessarily reducing coverage.



\---



\# Lessons Learned



\- Do not classify PowerShell as malicious based solely on its presence.

\- Investigate the parent process and full process tree.

\- Validate executable paths rather than relying only on filenames.

\- Use hashes and digital signatures as supporting evidence.

\- Correlate process activity with network, file and registry telemetry.

\- Understand legitimate management tools present on the endpoint.

\- Do not create exclusions before investigating the source of the alert.

\- Prefer narrow, evidence-based exclusions.

\- Test detection logic after every tuning change.

\- Document why an exclusion exists.

\- Review exclusions periodically as environments change.

\- Detection tuning is an important part of maintaining useful security monitoring.

