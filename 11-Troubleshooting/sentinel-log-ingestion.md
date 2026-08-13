\# Troubleshooting Microsoft Sentinel Log Ingestion



\## Overview



This document describes the troubleshooting process used when expected Syslog data was not appearing in Microsoft Sentinel.



The lab uses a RHEL Linux server as a central Syslog collector. Network security logs are forwarded to the server and then ingested into Azure using Azure Arc, Azure Monitor Agent, Data Collection Rules, and Log Analytics.



The objective of troubleshooting is to identify exactly where the logging pipeline has failed.



\---



\# Architecture



The logging path is:



```text

Network Device

&#x20;    ↓

Syslog

&#x20;    ↓

RHEL Linux Collector

&#x20;    ↓

rsyslog

&#x20;    ↓

Azure Arc

&#x20;    ↓

Azure Monitor Agent

&#x20;    ↓

Data Collection Rule

&#x20;    ↓

Log Analytics Workspace

&#x20;    ↓

Microsoft Sentinel

```



A failure at any stage can result in missing data.



\---



\# Problem



Expected Syslog events are not visible in Microsoft Sentinel.



Example:



```text

pfSense is configured to forward firewall logs.



RHEL is expected to receive the events.



Microsoft Sentinel should display the events in the

Syslog table.



However, no matching records are returned.

```



\---



\# Troubleshooting Principle



Do not begin by repeatedly changing Sentinel configuration.



First determine where the data stops.



Use:



```text

Source

&#x20; ↓

Network

&#x20; ↓

Collector

&#x20; ↓

Local Logging

&#x20; ↓

Azure Agent

&#x20; ↓

DCR

&#x20; ↓

Workspace

&#x20; ↓

Sentinel

```



Each stage should be validated independently.



\---



\# Step 1 – Confirm the Source Is Sending Logs



For pfSense, verify that remote logging is enabled.



Confirm:



```text

Remote Syslog enabled

Correct destination IP

Correct port

Correct protocol

Required log categories selected

```



Lab collector:



```text

10.1.30.100

```



Typical Syslog port:



```text

514

```



If the source is not transmitting events, troubleshooting Azure will not resolve the issue.



\---



\# Step 2 – Verify Network Connectivity



Confirm that the source can reach the Syslog collector.



On the RHEL server:



```bash

ip addr

```



Confirm the expected interface and address.



Example:



```text

ens192

10.1.30.100

```



Check routing:



```bash

ip route

```



Confirm the default gateway is present.



\---



\# Step 3 – Capture Traffic



Packet capture is one of the most useful tests in the troubleshooting process.



Run:



```bash

sudo tcpdump -ni ens192 port 514

```



Generate activity on the sending device.



If packets appear:



```text

Source device

&#x20;     ↓

Network

&#x20;     ↓

RHEL server

&#x20;     ✓

```



This confirms that traffic is reaching the Linux server.



The problem is therefore likely further along the pipeline.



\---



\# Capture Traffic from a Specific Source



Example:



```bash

sudo tcpdump -ni ens192 host 10.1.30.1

```



Or:



```bash

sudo tcpdump -ni ens192 host 10.1.30.1 and port 514

```



This is useful when multiple devices are sending logs to the collector.



\---



\# Step 4 – Check rsyslog



Verify that the rsyslog service is running.



```bash

systemctl status rsyslog

```



A healthy service should normally show:



```text

active (running)

```



Check whether it starts automatically:



```bash

systemctl is-enabled rsyslog

```



Restart if required:



```bash

sudo systemctl restart rsyslog

```



Then verify again:



```bash

systemctl status rsyslog

```



\---



\# Step 5 – Check Port 514



Confirm that the server is listening for Syslog traffic.



UDP:



```bash

ss -lunp | grep 514

```



TCP:



```bash

ss -ltnp | grep 514

```



Both:



```bash

ss -tulpn | grep 514

```



If the expected listener is missing, review the rsyslog configuration.



\---



\# Step 6 – Review rsyslog Configuration



Configuration files may exist under:



```text

/etc/rsyslog.conf

```



and:



```text

/etc/rsyslog.d/

```



Review:



```bash

sudo cat /etc/rsyslog.conf

```



List additional configuration:



```bash

ls -l /etc/rsyslog.d/

```



\---



\# UDP Syslog Input



A configuration may include:



```text

module(load="imudp")

input(type="imudp" port="514")

```



\---



\# TCP Syslog Input



For TCP:



```text

module(load="imtcp")

input(type="imtcp" port="514")

```



Only enable the protocols required by the environment.



\---



\# Validate rsyslog Configuration



Before restarting after configuration changes:



```bash

sudo rsyslogd -N1

```



A successful validation helps identify syntax problems before they affect the running service.



Then restart:



```bash

sudo systemctl restart rsyslog

```



\---



\# Step 7 – Check firewalld



Confirm firewall status:



```bash

sudo firewall-cmd --state

```



Display the active configuration:



```bash

sudo firewall-cmd --list-all

```



Check configured ports:



```bash

sudo firewall-cmd --list-ports

```



If UDP 514 is required:



```bash

sudo firewall-cmd --permanent --add-port=514/udp

sudo firewall-cmd --reload

```



For TCP:



```bash

sudo firewall-cmd --permanent --add-port=514/tcp

sudo firewall-cmd --reload

```



Only open the protocol actually required.



\---



\# Step 8 – Confirm Logs Are Written Locally



Before troubleshooting Azure ingestion, confirm that Linux is actually processing the events.



Possible log locations include:



```text

/var/log/messages

/var/log/remote.log

/var/log/pfsense.log

```



Examples:



```bash

sudo tail -f /var/log/messages

```



```bash

sudo tail -f /var/log/remote.log

```



```bash

sudo tail -f /var/log/pfsense.log

```



If events appear locally:



```text

Source

&#x20;  ✓

Network

&#x20;  ✓

RHEL

&#x20;  ✓

rsyslog

&#x20;  ✓

Local log

&#x20;  ✓

```



The next investigation area is Azure ingestion.



\---



\# Step 9 – Verify Azure Arc



The Linux server must be correctly connected to Azure Arc for the lab architecture.



Check the Azure Connected Machine Agent:



```bash

azcmagent show

```



Review:



```text

Agent status

Resource name

Resource group

Subscription

Tenant

Connection state

```



The machine should report as connected.



\---



\# Azure Arc Service



Depending on the installed agent/version, inspect relevant services with:



```bash

systemctl list-units --type=service | grep -i azure

```



and:



```bash

systemctl list-units --type=service | grep -i himds

```



Avoid assuming a service name if the installed version uses a different component structure.



\---



\# Step 10 – Verify Azure Monitor Agent



Check whether Azure Monitor Agent components are present.



Example:



```bash

systemctl list-units --type=service | grep -i azuremonitor

```



You can also inspect installed packages:



```bash

rpm -qa | grep -i azure

```



The exact component names may vary by agent version.



\---



\# Step 11 – Verify the Data Collection Rule



In Azure, review the Data Collection Rule associated with the Linux machine.



Confirm:



```text

Correct DCR

Correct machine/resource association

Correct Log Analytics destination

Syslog data source enabled

Required facilities selected

Required severity levels selected

```



A healthy agent does not guarantee that the correct data is being collected.



The DCR determines what data should be sent and where.



\---



\# Important DCR Principle



Think of the DCR as:



```text

What data?

&#x20;    +

From which resource?

&#x20;    +

Send it where?

```



All three must be correct.



\---



\# Step 12 – Check DCR Association



Confirm that the RHEL Azure Arc resource is associated with the intended DCR.



A correctly configured DCR with no relevant resource association will not provide the expected collection path.



Review:



```text

Azure Portal

&#x20;  ↓

Monitor

&#x20;  ↓

Data Collection Rules

&#x20;  ↓

Resources

```



Confirm the Linux machine is present.



\---



\# Step 13 – Verify Log Analytics Workspace



Run the query directly in the Log Analytics workspace.



Start broadly:



```kusto

Syslog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



If records appear, ingestion is working.



\---



\# Check the Collector



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize

&#x20;   Events = count(),

&#x20;   FirstSeen = min(TimeGenerated),

&#x20;   LastSeen = max(TimeGenerated)

&#x20;   by Computer

| order by Events desc

```



This helps confirm which Linux systems are contributing Syslog data.



\---



\# Check Syslog Process Names



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize Events = count() by ProcessName

| order by Events desc

```



This can help identify firewall-related records such as:



```text

filterlog

```



from pfSense.



\---



\# Step 14 – Search for pfSense Logs



Example:



```kusto

Syslog

| where TimeGenerated > ago(1h)

| where ProcessName == "filterlog"

| order by TimeGenerated desc

```



If this returns data, pfSense firewall events are reaching the workspace.



\---



\# Search the Raw Message



```kusto

Syslog

| where TimeGenerated > ago(1h)

| where SyslogMessage contains "filterlog"

| project

&#x20;   TimeGenerated,

&#x20;   Computer,

&#x20;   ProcessName,

&#x20;   SyslogMessage

| order by TimeGenerated desc

```



\---



\# Step 15 – Expand the Time Range



A common troubleshooting mistake is using a time window that is too small.



For example:



```kusto

Syslog

| where TimeGenerated > ago(15m)

```



may return nothing even though ingestion is working.



Expand the window:



```kusto

Syslog

| where TimeGenerated > ago(1h)

```



Then:



```kusto

Syslog

| where TimeGenerated > ago(1d)

```



This helps distinguish:



```text

No ingestion

```



from:



```text

No recent matching events

```



\---



\# Step 16 – Check Heartbeat



Heartbeat provides another useful signal that the monitored resource is communicating.



```kusto

Heartbeat

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



Filter to a specific machine if necessary:



```kusto

Heartbeat

| where TimeGenerated > ago(1h)

| where Computer contains "<HOSTNAME>"

| order by TimeGenerated desc

```



Heartbeat does not prove that Syslog collection is correctly configured.



It confirms a different part of the monitoring path.



\---



\# Important Distinction



This:



```text

Heartbeat present

```



does NOT automatically mean:



```text

Syslog ingestion working

```



It means the machine is communicating through the monitoring infrastructure.



The Syslog data source and DCR still need to be validated.



\---



\# Step 17 – Check Time Fields



Different Microsoft security tables may use different timestamp fields.



For example:



Microsoft Sentinel / Log Analytics:



```text

TimeGenerated

```



Microsoft Defender Advanced Hunting:



```text

Timestamp

```



Using the wrong field can cause query errors or misleading troubleshooting.



\---



\# Step 18 – Generate Test Activity



Do not rely entirely on historical events.



Generate known activity where appropriate.



For example:



```text

Create firewall traffic

Trigger a blocked connection

Send a test Syslog message

```



Linux test message:



```bash

logger "Sentinel Syslog ingestion test"

```



Then search:



```kusto

Syslog

| where TimeGenerated > ago(15m)

| where SyslogMessage contains "Sentinel Syslog ingestion test"

| order by TimeGenerated desc

```



This creates a known event with a known timestamp.



\---



\# Step 19 – Separate Syslog and CEF



Syslog and CEF are related but not identical.



```text

Syslog

```



is the transport/message logging mechanism.



```text

CEF

```



is a structured event format commonly used by security products.



Do not assume that enabling one connector automatically validates the other.



Confirm the intended:



```text

Data source

Connector

DCR

Destination table

```



\---



\# Troubleshooting Matrix



| Observation | Likely Investigation Area |

|---|---|

| No packets in tcpdump | Sender, routing, VLAN or firewall |

| Packets arrive but no port listener | rsyslog configuration |

| Port listening but no local logs | rsyslog rules/configuration |

| Local logs present but no Azure data | AMA, DCR or Azure connectivity |

| Heartbeat present but no Syslog | DCR/Syslog data source |

| Syslog present but no pfSense records | Source configuration or filtering |

| Data appears with 1d but not 15m | No recent events or ingestion delay |

| Query errors | Table, field name or syntax |



\---



\# Example Investigation



\## Symptom



```text

pfSense firewall logs are expected in Sentinel,

but the query returns no results.

```



\---



\## Investigation 1



Check RHEL interface:



```bash

ip addr show ens192

```



Expected collector address:



```text

10.1.30.100

```



\---



\## Investigation 2



Check Syslog packets:



```bash

sudo tcpdump -ni ens192 port 514

```



Result:



```text

Packets observed.

```



Conclusion:



```text

pfSense is transmitting and the network path to RHEL is working.

```



\---



\## Investigation 3



Check rsyslog:



```bash

systemctl status rsyslog

```



Result:



```text

active (running)

```



\---



\## Investigation 4



Check listening port:



```bash

ss -lunp | grep 514

```



Result:



```text

UDP 514 listening.

```



\---



\## Investigation 5



Check local logs:



```bash

sudo tail -f /var/log/pfsense.log

```



Result:



```text

pfSense events observed locally.

```



Conclusion:



```text

The source-to-RHEL logging path is operational.

```



\---



\## Investigation 6



Check Azure Arc/AMA and DCR association.



Confirm:



```text

RHEL machine connected through Azure Arc

Azure Monitor Agent installed

DCR associated

Syslog data source configured

Correct workspace selected

```



\---



\## Investigation 7



Run:



```kusto

Syslog

| where TimeGenerated > ago(1d)

| order by TimeGenerated desc

```



Then:



```kusto

Syslog

| where TimeGenerated > ago(1d)

| where ProcessName == "filterlog"

| order by TimeGenerated desc

```



Result:



```text

Firewall records returned.

```



\---



\# Validation



A successful resolution should be validated end-to-end.



```text

Generate pfSense traffic

&#x20;       ↓

tcpdump sees packet on RHEL

&#x20;       ↓

rsyslog processes event

&#x20;       ↓

Local log receives event

&#x20;       ↓

AMA collects event

&#x20;       ↓

DCR routes event

&#x20;       ↓

Log Analytics receives event

&#x20;       ↓

KQL returns event

&#x20;       ↓

Sentinel can use event

```



\---



\# Root Cause Documentation



After resolving an ingestion issue, document the actual root cause.



Examples:



```text

Incorrect DCR association

Required Syslog facility not selected

Port 514 blocked by firewalld

rsyslog input module not enabled

Incorrect destination address

Azure Monitor Agent unavailable

Query time range too narrow

Incorrect KQL table or field

```



Do not document a suspected cause as confirmed unless evidence supports it.



\---



\# Lessons Learned



\- Troubleshoot log ingestion from the source toward Sentinel.

\- Verify packet arrival before changing application configuration.

\- A running rsyslog service does not prove it is listening on the required port.

\- A listening port does not prove events are being written locally.

\- Local logs do not prove Azure ingestion is functioning.

\- Azure Arc connectivity and Syslog collection are separate checks.

\- Heartbeat does not prove that the Syslog DCR is correct.

\- Verify DCR resource associations and workspace destinations.

\- Use broad KQL queries before applying detailed filters.

\- Expand the query time range when troubleshooting missing records.

\- Generate known test events to validate ingestion.

\- Record the confirmed root cause and validation evidence.

