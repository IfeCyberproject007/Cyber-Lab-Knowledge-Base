\# Microsoft Sentinel Troubleshooting Runbook



\## Overview



This runbook provides a structured approach for troubleshooting Microsoft Sentinel ingestion, KQL queries, analytics rules, incidents, automation rules, and Logic App playbooks.



The most important principle is:



```text

Start at the data source

and follow the telemetry path.

```



Do not immediately troubleshoot Sentinel if the source data has not reached Log Analytics.



\---



\# End-to-End Troubleshooting Model



```text

LOG SOURCE

&#x20;   ↓

NETWORK

&#x20;   ↓

COLLECTOR

&#x20;   ↓

AZURE ARC

&#x20;   ↓

AMA

&#x20;   ↓

DCR

&#x20;   ↓

LOG ANALYTICS

&#x20;   ↓

KQL

&#x20;   ↓

ANALYTICS RULE

&#x20;   ↓

ALERT

&#x20;   ↓

INCIDENT

&#x20;   ↓

AUTOMATION RULE

&#x20;   ↓

LOGIC APP

&#x20;   ↓

RESPONSE ACTION

```



Find the first stage that fails.



\---



\# 1. No Logs in Sentinel



First determine whether the source is generating telemetry.



For network Syslog:



```bash

sudo tcpdump -i any port 514

```



If packets are visible:



```text

Source

&#x20;  ↓

Network

&#x20;  ↓

RHEL



WORKING

```



Continue to rsyslog.



If packets are not visible, investigate:



```text

Source configuration

Destination IP

Port

Protocol

Routing

VLAN

Firewall

```



\---



\# 2. Check RHEL Syslog Collector



Check rsyslog:



```bash

systemctl status rsyslog

```



Check UDP 514:



```bash

sudo ss -lunp | grep 514

```



Check TCP 514:



```bash

sudo ss -ltnp | grep 514

```



Validate configuration:



```bash

sudo rsyslogd -N1

```



\---



\# 3. Check Local Logs



```bash

sudo tail -f /var/log/network/remote.log

```



or:



```bash

sudo tail -f /var/log/pfsense.log

```



If:



```text

tcpdump = YES

local logs = NO

```



investigate rsyslog.



If:



```text

local logs = YES

Azure logs = NO

```



move to Arc, AMA and DCR.



\---



\# 4. Check RHEL Firewall



```bash

sudo firewall-cmd --list-all

```



Check ports:



```bash

sudo firewall-cmd --list-ports

```



\---



\# 5. Check Azure Arc



```bash

azcmagent show

```



Connectivity:



```bash

azcmagent check

```



Verify in Azure:



```text

Azure Arc

→ Machines

→ <Server>

→ Connected

```



\---



\# 6. Check Azure Monitor Agent



Navigate to:



```text

Azure Arc

→ Machines

→ <Server>

→ Extensions

```



Verify the Azure Monitor Agent extension is healthy.



For Linux, look for:



```text

AzureMonitorLinuxAgent

```



Check that the provisioning state is successful.



\---



\# 7. Check Data Collection Rule



Verify:



```text

Correct server associated

Correct data source

Correct Syslog facility

Correct severity

Correct Log Analytics workspace

```



A DCR existing does not mean the correct resource is associated with it.



\---



\# 8. Check Log Analytics



Start broad:



```kusto

Syslog

| where TimeGenerated > ago(1d)

| order by TimeGenerated desc

```



If results appear, reduce the window:



```kusto

Syslog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



\---



\# Check Latest Syslog Record



```kusto

Syslog

| summarize LastRecord=max(TimeGenerated)

```



\---



\# Check Hosts



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by HostName

| order by Events desc

```



\---



\# Check CEF



```kusto

CommonSecurityLog

| where TimeGenerated > ago(1d)

| order by TimeGenerated desc

```



Remember:



```text

Syslog

&#x20;       ≠

CommonSecurityLog

```



Receiving Syslog does not automatically mean CEF data will exist.



\---



\# 9. KQL Returns No Results



Check:



```text

Correct table?

Correct time range?

Correct field names?

Correct hostname?

Correct event generated?

Correct workspace?

```



Start with:



```kusto

SecurityEvent

| take 10

```



Then progressively add filters.



\---



\# Bad Troubleshooting Approach



Starting immediately with:



```kusto

SecurityEvent

| where TimeGenerated > ago(5m)

| where EventID == 4625

| where Account contains "specific-user"

| where IpAddress == "specific-IP"

```



may hide the actual problem.



\---



\# Better Approach



Start broad:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| take 50

```



Then:



```kusto

SecurityEvent

| where TimeGenerated > ago(1d)

| where EventID == 4625

```



Then add additional filters.



```text

Broad

&#x20;↓

Confirm Data

&#x20;↓

Add Filter

&#x20;↓

Validate

&#x20;↓

Add Next Filter

```



\---



\# 10. Analytics Rule Not Firing



First run the rule query manually.



If the KQL returns no results:



```text

The Analytics Rule is not the first problem.

```



Fix the telemetry/query issue first.



If the KQL works, check:



```text

Rule enabled

Query frequency

Lookup period

Threshold

Suppression

Rule errors

Correct workspace

```



\---



\# Query Frequency vs Lookup Period



Example:



```text

Run query every:

5 minutes



Look back:

10 minutes

```



The query frequency determines how often the rule executes.



The lookup period determines how much historical data each execution evaluates.



These values should match the intended detection behaviour.



\---



\# 11. Alert Generated but No Incident



Check the analytics rule's incident settings.



Verify:



```text

Incident creation enabled

Alert grouping settings

Existing grouped incident

```



Multiple alerts may have been grouped into an existing incident.



\---



\# 12. Too Many Incidents



Investigate:



```text

Threshold too low?

Query too broad?

Known benign activity?

Service account?

Management process?

Expected source IP?

Alert grouping disabled?

```



Do not immediately disable the detection.



Investigate the noise first.



\---



\# Detection Tuning



Example:



```text

Alert

&#x20;↓

Investigate

&#x20;↓

Known legitimate activity

&#x20;↓

Validate process/path/account

&#x20;↓

Create narrow exclusion

&#x20;↓

Retest

```



Avoid broad exclusions.



\---



\# 13. Suspicious PowerShell Noise



Example detection:



```kusto

DeviceProcessEvents

| where Timestamp > ago(15m)

| where FileName in\~ ("powershell.exe","pwsh.exe")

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



Legitimate management software may generate similar activity.



Review:



```text

Initiating process

Executable path

Command line

Account

Device

Publisher

Expected software

```



before tuning.



\---



\# Example Narrow Exclusion



After validating expected Azure Arc Guest Configuration activity:



```kusto

| where InitiatingProcessFileName !\~ "gc\_worker.exe"

```



The exclusion should remain as narrow as practical.



\---



\# 14. Automation Rule Not Running



Check:



```text

Automation rule enabled?

Correct trigger?

Conditions match?

Rule expired?

Correct rule order?

Incident actually created?

```



\---



\# 15. Playbook Not Running



If the incident exists but the playbook does not execute:



```text

Incident

&#x20;  ✓

Automation

&#x20;  ?

Playbook

&#x20;  ?

```



Check:



```text

Automation Rule action

Playbook selection

Sentinel permissions

Azure RBAC

Logic App enabled

Managed identity

```



\---



\# 16. Logic App Troubleshooting



Navigate to:



```text

Azure Portal

→ Logic App

→ Run history

```



Check:



```text

Succeeded

Failed

Skipped

Cancelled

```



Open the relevant run.



\---



\# Find the Failed Step



Example:



```text

Sentinel Trigger       ✓

&#x20;     ↓

Incident Data          ✓

&#x20;     ↓

Send Email             X

```



The problem is now isolated to the email action.



\---



\# 17. Email Not Received



Check:



```text

Did Logic App run?

Did email action succeed?

Correct recipient?

Connector authenticated?

Mailbox working?

Junk/spam?

```



Do not rebuild the Sentinel detection if the Logic App shows that only the email action failed.



\---



\# 18. Windows Failed Logon Detection



Verify raw telemetry:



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



Then test threshold logic:



```kusto

SecurityEvent

| where TimeGenerated > ago(1h)

| where EventID == 4625

| summarize FailedAttempts=count()

&#x20;   by Account, IpAddress, Computer

| where FailedAttempts > 5

```



\---



\# Defender XDR Validation



Where Defender endpoint telemetry is being used:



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



Do not assume Sentinel and Defender tables contain identical telemetry.



\---



\# 19. Check Heartbeat



Where applicable:



```kusto

Heartbeat

| summarize LastHeartbeat=max(TimeGenerated) by Computer

| order by LastHeartbeat desc

```



A missing or stale heartbeat can provide a clue about monitoring connectivity, but should be considered alongside Arc and AMA health.



\---



\# 20. Cost / Unexpected Ingestion



If Azure costs increase unexpectedly, investigate telemetry volume.



Example:



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by HostName

| order by Events desc

```



Check process:



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count() by ProcessName

| order by Events desc

```



Check hourly volume:



```kusto

Syslog

| where TimeGenerated > ago(24h)

| summarize Events=count()

&#x20;   by bin(TimeGenerated, 1h)

| order by TimeGenerated asc

```



Event count is useful for identifying noisy sources but is not the same as billable data size.



\---



\# Common Problems Quick Reference



| Problem | First Check |

|---|---|

| No Syslog | `tcpdump` |

| Packets but no local logs | rsyslog |

| Local logs but no Azure logs | AMA / DCR |

| Arc disconnected | `azcmagent show` |

| No KQL results | Table + time range |

| Rule not firing | Run KQL manually |

| Alert but no incident | Incident settings/grouping |

| Too many alerts | Detection tuning |

| Automation not running | Trigger/conditions |

| Playbook not running | Permissions |

| Logic App failed | Run History |

| Email missing | Email action/connector |

| High ingestion | Source volume |



\---



\# Core Linux Commands



```bash

ip a

ip route

ping <IP>



systemctl status rsyslog



sudo ss -lunp | grep 514

sudo ss -ltnp | grep 514



sudo tcpdump -i any port 514



sudo rsyslogd -N1



sudo tail -f /var/log/network/remote.log



sudo firewall-cmd --list-all



azcmagent show

azcmagent check

```



\---



\# Core KQL Validation



```kusto

Syslog

| top 20 by TimeGenerated desc

```



```kusto

CommonSecurityLog

| top 20 by TimeGenerated desc

```



```kusto

SecurityEvent

| top 20 by TimeGenerated desc

```



```kusto

Heartbeat

| summarize LastHeartbeat=max(TimeGenerated) by Computer

```



\---



\# Troubleshooting Principle



Use:



```text

OBSERVE

&#x20;  ↓

VERIFY DATA

&#x20;  ↓

IDENTIFY FAILURE POINT

&#x20;  ↓

FORM HYPOTHESIS

&#x20;  ↓

TEST

&#x20;  ↓

MAKE ONE CHANGE

&#x20;  ↓

VALIDATE

&#x20;  ↓

DOCUMENT

```



Avoid changing multiple components simultaneously.



\---



\# Final Validation



After resolving an issue, validate the complete path again:



```text

Source

&#x20; ✓

Network

&#x20; ✓

Collector

&#x20; ✓

AMA/DCR

&#x20; ✓

Log Analytics

&#x20; ✓

KQL

&#x20; ✓

Analytics Rule

&#x20; ✓

Incident

&#x20; ✓

Automation

&#x20; ✓

Playbook

&#x20; ✓

Final Action

&#x20; ✓

```



\---



\# Lessons Learned



\- Start troubleshooting at the original telemetry source.

\- Find the first broken stage rather than changing every component.

\- `tcpdump` is extremely useful for Syslog troubleshooting.

\- Local logs should be confirmed before investigating Azure ingestion.

\- Azure Arc connectivity does not prove AMA/DCR ingestion is working.

\- A wider KQL time range can help identify whether data exists.

\- Always run analytics-rule KQL manually before troubleshooting the rule.

\- Alert noise should be investigated and tuned rather than simply ignored.

\- Logic App Run History is critical for automation troubleshooting.

\- Detection, incident management, automation, and response should be tested end-to-end.

\- Document the final cause and solution so the same problem can be resolved faster next time.

