\# Troubleshooting Azure Arc Connectivity



\## Overview



This document describes a structured troubleshooting process for Azure Arc-enabled servers that are disconnected, not reporting correctly, or not sending expected monitoring data to Azure.



The Cyber Lab uses Azure Arc to extend Azure management and monitoring capabilities to Windows Server and RHEL systems running outside Azure.



The general architecture is:



```text

On-Premises / Lab Server

&#x20;       ↓

Azure Connected Machine Agent

&#x20;       ↓

HTTPS / DNS

&#x20;       ↓

Azure Arc

&#x20;       ↓

Azure Monitor Agent

&#x20;       ↓

Data Collection Rule

&#x20;       ↓

Log Analytics

&#x20;       ↓

Microsoft Sentinel

```



Azure Arc connectivity and Azure Monitor data collection are related, but they are not the same thing.



\---



\# Common Symptoms



Examples include:



```text

Server shows Disconnected in Azure Arc

Azure Arc agent reports an error

Heartbeat data is missing

Syslog data stops appearing

Azure Monitor Agent is unavailable

DCR data is not collected

Agent extension deployment fails

Server exists in Azure but telemetry is missing

```



The first task is to determine which component is actually failing.



\---



\# Important Distinction



These are separate checks:



```text

Azure Arc Connected

&#x20;       ≠

AMA Collecting Data

&#x20;       ≠

Sentinel Receiving Expected Logs

```



A machine can be connected to Azure Arc while a monitoring configuration is incorrect.



Similarly, a missing Sentinel event does not automatically mean Azure Arc is disconnected.



\---



\# Step 1 – Confirm Local Connectivity



Before investigating Azure Arc, confirm that the server has working network connectivity.



Linux:



```bash

ip addr

```



```bash

ip route

```



Windows:



```powershell

ipconfig /all

```



```powershell

Get-NetIPConfiguration

```



Confirm:



```text

Correct IP address

Correct subnet

Default gateway

DNS servers

Active network interface

```



\---



\# Step 2 – Test Gateway Connectivity



Linux:



```bash

ping <GATEWAY>

```



Windows:



```powershell

Test-Connection <GATEWAY>

```



If the local gateway cannot be reached, resolve the local network problem before troubleshooting Azure Arc.



\---



\# Step 3 – Test Internet Connectivity



Linux:



```bash

ping 8.8.8.8

```



Windows:



```powershell

Test-Connection 8.8.8.8

```



A successful IP test indicates basic external routing is functioning.



However, Azure Arc also depends on DNS and HTTPS connectivity.



\---



\# Step 4 – Test DNS



Linux:



```bash

nslookup microsoft.com

```



or:



```bash

dig microsoft.com

```



Windows:



```powershell

Resolve-DnsName microsoft.com

```



If IP connectivity works but DNS resolution fails, investigate DNS before modifying the Azure Arc agent.



\---



\# Step 5 – Test HTTPS



Azure management services normally communicate over HTTPS.



Windows:



```powershell

Test-NetConnection management.azure.com -Port 443

```



Linux:



```bash

curl -I https://management.azure.com

```



An HTTP response such as an authentication-related response can still demonstrate that DNS, TCP and TLS connectivity are functioning.



The objective of this test is connectivity, not authentication to the API.



\---



\# Step 6 – Check Azure Connected Machine Agent



The primary Azure Arc troubleshooting utility is:



```text

azcmagent

```



Check status:



```bash

azcmagent show

```



On Windows PowerShell:



```powershell

azcmagent show

```



Review information such as:



```text

Connection status

Agent version

Azure resource

Subscription

Resource group

Tenant

Region

Machine name

```



A healthy machine should normally report:



```text

Connected

```



\---



\# Step 7 – Check Agent Version



Run:



```bash

azcmagent version

```



This helps identify the installed Connected Machine Agent version.



Record the version when troubleshooting agent-specific behaviour.



\---



\# Step 8 – Run Azure Arc Connectivity Check



The Connected Machine Agent includes diagnostic capabilities.



A useful command is:



```bash

azcmagent check

```



This can test connectivity to required Azure Arc endpoints.



Review failures carefully rather than assuming that all connectivity problems are firewall related.



Potential causes include:



```text

DNS

Proxy

Firewall

TLS inspection

Routing

Expired configuration

Service problem

Azure endpoint access

```



\---



\# Step 9 – Check Azure Arc Services on Windows



Azure Arc components can be inspected using:



```powershell

Get-Service |

Where-Object {

&#x20;   $\_.Name -match "himds|gc|extension"

}

```



You can also inspect a specific service if present:



```powershell

Get-Service himds

```



The Hybrid Instance Metadata Service (`himds`) is an important Connected Machine Agent component.



\---



\# Step 10 – Check Azure Arc Services on Linux



Search for relevant services:



```bash

systemctl list-units --type=service | grep -Ei "himds|azure|arc"

```



Check a discovered service with:



```bash

systemctl status <service>

```



Avoid assuming that every agent version exposes identical service names.



\---



\# Step 11 – Review Agent Logs



Logs can provide more detail than the Azure portal status alone.



On Linux, inspect Azure-related logs under locations such as:



```text

/var/opt/azcmagent/log/

```



List available files:



```bash

sudo ls -lah /var/opt/azcmagent/log/

```



Review recent entries as appropriate.



For example:



```bash

sudo tail -100 /var/opt/azcmagent/log/himds.log

```



Log names can vary by agent version.



\---



\# Windows Agent Logs



Azure Connected Machine Agent logs are commonly stored under:



```text

C:\\ProgramData\\AzureConnectedMachineAgent\\Log\\

```



PowerShell:



```powershell

Get-ChildItem "C:\\ProgramData\\AzureConnectedMachineAgent\\Log"

```



Review recent files rather than deleting or modifying them during troubleshooting.



\---



\# Step 12 – Check Azure Portal Status



In Azure:



```text

Azure Portal

&#x20;  ↓

Azure Arc

&#x20;  ↓

Machines

&#x20;  ↓

Select Server

```



Review:



```text

Status

Last connectivity

Agent version

Operating system

Resource group

Subscription

Extensions

```



Compare the Azure portal status with:



```text

azcmagent show

```



This helps determine whether the problem is local, communication-related, or portal/resource related.



\---



\# Step 13 – Check Extensions



Azure Arc extensions can provide functionality such as monitoring and security integration.



Review installed extensions in Azure Arc.



Look for:



```text

Provisioning state

Failed extensions

Pending deployment

Azure Monitor Agent

Dependency Agent

Other management extensions

```



A connected Arc server can still have a failed extension.



\---



\# Step 14 – Azure Monitor Agent



If Azure Arc is connected but monitoring data is missing, investigate Azure Monitor Agent separately.



The troubleshooting path becomes:



```text

Azure Arc

&#x20;  ✓

&#x20;  ↓

AMA

&#x20;  ?

&#x20;  ↓

DCR

&#x20;  ?

&#x20;  ↓

Log Analytics

&#x20;  ?

```



Do not repeatedly reconnect Azure Arc if the actual issue is AMA or the DCR.



\---



\# Step 15 – Verify Data Collection Rule



Check the DCR associated with the server.



Confirm:



```text

Correct server associated

Correct data source

Correct destination

Correct Log Analytics workspace

Required facilities/events selected

```



For Linux Syslog collection, also verify:



```text

Syslog facilities

Severity levels

```



\---



\# Step 16 – Check Heartbeat



Use Log Analytics or Microsoft Sentinel:



```kusto

Heartbeat

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



To identify reporting systems:



```kusto

Heartbeat

| where TimeGenerated > ago(1h)

| summarize

&#x20;   Heartbeats = count(),

&#x20;   LastHeartbeat = max(TimeGenerated)

&#x20;   by Computer

| order by LastHeartbeat desc

```



\---



\# Check a Specific Server



```kusto

Heartbeat

| where TimeGenerated > ago(1d)

| where Computer =\~ "<HOSTNAME>"

| project

&#x20;   TimeGenerated,

&#x20;   Computer,

&#x20;   OSType,

&#x20;   Version

| order by TimeGenerated desc

```



Replace:



```text

<HOSTNAME>

```



with the system being investigated.



\---



\# Step 17 – Interpret Missing Heartbeat Carefully



If Heartbeat is missing, possible causes include:



```text

Server powered off

Network failure

DNS failure

Azure Arc connectivity issue

AMA problem

DCR/monitoring configuration issue

Agent service failure

Extension failure

```



Do not conclude:



```text

Server compromised

```



based solely on missing Heartbeat.



\---



\# Step 18 – Compare Multiple Servers



If several servers use the same monitoring architecture, compare them.



Example:



```kusto

Heartbeat

| where TimeGenerated > ago(1d)

| summarize

&#x20;   LastHeartbeat = max(TimeGenerated)

&#x20;   by Computer

| order by LastHeartbeat desc

```



If:



```text

Server01 works

Server02 works

Server03 fails

```



the problem may be specific to Server03.



If all systems fail simultaneously, investigate shared components such as:



```text

DCR

Workspace

Network

Azure service

Firewall

Configuration change

```



\---



\# Step 19 – Check Time



Incorrect system time can cause authentication and cloud communication problems.



Linux:



```bash

timedatectl

```



Windows:



```powershell

w32tm /query /status

```



Check:



```text

Current time

Time zone

NTP synchronisation

Clock drift

```



\---



\# Step 20 – Check Proxy Configuration



If the environment uses a proxy, confirm that Azure Arc is configured appropriately.



Check the agent configuration:



```bash

azcmagent show

```



and:



```bash

azcmagent config list

```



Do not configure a proxy unless the environment actually requires one.



\---



\# Step 21 – Check Firewall Restrictions



If `azcmagent check` reports unreachable endpoints, investigate outbound filtering.



Potential controls include:



```text

pfSense

Windows Firewall

Linux firewalld

Corporate firewall

Proxy

Web filtering

TLS inspection

```



Azure Arc primarily requires outbound connectivity.



Avoid creating broad allow rules before identifying the blocked requirement.



\---



\# Step 22 – Verify Local Firewall



Linux:



```bash

sudo firewall-cmd --state

```



```bash

sudo firewall-cmd --list-all

```



Windows:



```powershell

Get-NetFirewallProfile

```



Do not disable the firewall as the first troubleshooting step.



\---



\# Step 23 – Check Azure Resource Identity



Confirm that the machine is connected to the intended:



```text

Tenant

Subscription

Resource group

Azure region

```



Use:



```bash

azcmagent show

```



This is especially important when working with multiple Azure environments.



\---



\# Step 24 – Avoid Duplicate Arc Resources



Reinstalling or reconnecting agents without understanding the existing state can create confusion.



Before reconnecting, check:



```text

Does the Azure Arc resource already exist?

Is the local agent already connected?

Is the machine connected to the correct tenant?

Is only the monitoring extension failing?

```



Troubleshoot the existing connection before rebuilding it unnecessarily.



\---



\# Step 25 – Security Agent vs Azure Arc



Microsoft Defender for Endpoint and Azure Arc serve different purposes.



For example:



```text

Microsoft Defender for Endpoint

&#x20;       ↓

Endpoint detection and response

Threat protection

Device security telemetry

Investigation and response

```



Azure Arc:



```text

Azure Arc

&#x20;  ↓

Azure management of non-Azure machines

Extensions

Policy

Monitoring integration

Azure services

```



A server can therefore be:



```text

Onboarded to MDE

```



and:



```text

Connected to Azure Arc

```



at the same time.



This is expected when both capabilities are required.



\---



\# Step 26 – Validate Defender Separately



If the server is also onboarded to Microsoft Defender for Endpoint, confirm Defender visibility separately.



Examples:



```text

Device visible in Defender XDR

Recent device timeline

Sensor health

Recent Advanced Hunting telemetry

```



Do not use Defender visibility alone as proof that Azure Arc is healthy.



\---



\# Step 27 – Check Sentinel After Arc Recovery



Once connectivity is restored, confirm telemetry in Log Analytics/Sentinel.



Heartbeat:



```kusto

Heartbeat

| where TimeGenerated > ago(1h)

| where Computer =\~ "<HOSTNAME>"

| order by TimeGenerated desc

```



Linux Syslog:



```kusto

Syslog

| where TimeGenerated > ago(1h)

| where Computer =\~ "<HOSTNAME>"

| order by TimeGenerated desc

```



\---



\# Troubleshooting Decision Tree



```text

Arc server appears disconnected

&#x20;           |

&#x20;           v

Is server online?

&#x20;     |           |

&#x20;    No          Yes

&#x20;     |           |

Start server   Check network

&#x20;                 |

&#x20;                 v

&#x20;             Check DNS

&#x20;                 |

&#x20;                 v

&#x20;             Check HTTPS

&#x20;                 |

&#x20;                 v

&#x20;           azcmagent show

&#x20;                 |

&#x20;                 v

&#x20;           azcmagent check

&#x20;                 |

&#x20;         +-------+-------+

&#x20;         |               |

&#x20;    Arc failure      Arc connected

&#x20;         |               |

&#x20; Agent/network      Check AMA

&#x20; troubleshooting         |

&#x20;                         v

&#x20;                     Check DCR

&#x20;                         |

&#x20;                         v

&#x20;                   Check Heartbeat

&#x20;                         |

&#x20;                         v

&#x20;                   Check data tables

```



\---



\# Troubleshooting Matrix



| Observation | Investigation Area |

|---|---|

| No gateway connectivity | Local network/VLAN |

| IP works but DNS fails | DNS |

| DNS works but TCP 443 fails | Firewall/proxy/routing |

| `azcmagent show` disconnected | Arc agent/connectivity |

| `azcmagent check` endpoint failure | DNS/firewall/proxy |

| Arc connected but no Heartbeat | AMA/DCR/monitoring |

| Heartbeat present but no Syslog | Syslog DCR/data source |

| One server fails | Server-specific issue |

| Multiple servers fail | Shared configuration/service |

| MDE works but Arc fails | Troubleshoot Arc independently |



\---



\# Example Investigation



\## Symptom



```text

RHEL server is expected to send monitoring data

to Microsoft Sentinel, but no recent records appear.

```



\## Check 1 – Local Network



```bash

ip addr

ip route

```



Result:



```text

Network configuration valid.

```



\## Check 2 – DNS



```bash

nslookup microsoft.com

```



Result:



```text

Resolution successful.

```



\## Check 3 – Azure Arc



```bash

azcmagent show

```



Review the connection state.



\## Check 4 – Connectivity



```bash

azcmagent check

```



Review failed endpoints if present.



\## Check 5 – Azure Portal



Confirm:



```text

Machine exists

Arc status connected

Expected extensions present

```



\## Check 6 – Heartbeat



```kusto

Heartbeat

| where TimeGenerated > ago(1d)

| where Computer =\~ "<HOSTNAME>"

| order by TimeGenerated desc

```



\## Check 7 – DCR



Confirm:



```text

RHEL resource associated

Syslog configured

Correct workspace selected

```



\## Check 8 – Syslog



```kusto

Syslog

| where TimeGenerated > ago(1d)

| where Computer =\~ "<HOSTNAME>"

| order by TimeGenerated desc

```



This separates Arc connectivity from actual log collection.



\---



\# Validation



After correcting an issue, validate the entire required path:



```text

Server online

&#x20;    ↓

Network working

&#x20;    ↓

DNS working

&#x20;    ↓

HTTPS working

&#x20;    ↓

Azure Arc Connected

&#x20;    ↓

AMA operational

&#x20;    ↓

DCR associated

&#x20;    ↓

Heartbeat received

&#x20;    ↓

Expected logs received

```



\---



\# Root Cause Examples



Possible confirmed root causes include:



```text

DNS misconfiguration

Outbound HTTPS blocked

Incorrect proxy configuration

Connected Machine Agent service failure

Incorrect Arc registration

Failed AMA extension

Missing DCR association

Incorrect DCR destination

Server powered off

Network/VLAN problem

Clock synchronisation problem

```



Only record the root cause supported by investigation evidence.



\---



\# Lessons Learned



\- Azure Arc connectivity and monitoring data collection are separate layers.

\- Start with basic network and DNS checks before reinstalling agents.

\- Use `azcmagent show` to inspect the current connection.

\- Use `azcmagent check` to test required connectivity.

\- Review agent logs when command output is insufficient.

\- A connected Arc resource does not prove AMA is collecting data.

\- Heartbeat is useful for validating monitoring communication but does not prove every data source is working.

\- Compare affected systems with healthy systems when possible.

\- Check DCR resource associations and destinations.

\- Do not repeatedly reconnect or reinstall agents without identifying the failure.

\- MDE and Azure Arc can coexist because they provide different capabilities.

\- Validate the complete monitoring path after remediation.

