\# Azure Monitor Agent (AMA)



\## Overview



Azure Monitor Agent (AMA) is Microsoft's monitoring agent used to collect telemetry from Windows and Linux machines and send it to Azure Monitor and Log Analytics.



In a hybrid environment, AMA can be installed on Azure Arc-enabled servers, allowing on-premises systems to send configured logs and monitoring data to Azure.



In my lab, AMA is used on the RHEL Syslog collector to support the ingestion of network security logs into Log Analytics and Microsoft Sentinel.



\---



\## Lab Architecture



```text

pfSense Firewall ──────┐

&#x20;                      │

Cisco Switch ──────────┼──> RHEL 9 Syslog Collector

&#x20;                      │          |

Network Devices ───────┘          | rsyslog

&#x20;                                 | Azure Arc

&#x20;                                 | Azure Monitor Agent

&#x20;                                 |

&#x20;                                 v

&#x20;                        Data Collection Rule

&#x20;                                 |

&#x20;                                 v

&#x20;                        Log Analytics Workspace

&#x20;                                 |

&#x20;                                 v

&#x20;                        Microsoft Sentinel

```



\---



\## Purpose



Azure Monitor Agent can collect telemetry such as:



\- Windows Event Logs

\- Linux Syslog

\- Performance data

\- Custom monitoring data where supported

\- Security-related events



The data collected depends on the configured Data Collection Rule.



\---



\## AMA and Azure Arc



For an on-premises server:



```text

On-Premises Server

&#x20;       |

&#x20;       v

&#x20;   Azure Arc

&#x20;       |

&#x20;       v

Azure Monitor Agent

```



Azure Arc connects the machine to Azure management.



AMA performs the configured telemetry collection.



These are separate components.



\---



\## AMA and Data Collection Rules



AMA does not independently decide which logs to collect.



A Data Collection Rule (DCR) defines:



```text

What data to collect

&#x20;       +

Which machines to collect it from

&#x20;       +

Where the data should be sent

```



Architecture:



```text

Source

&#x20; |

&#x20; v

Azure Monitor Agent

&#x20; |

&#x20; v

Data Collection Rule

&#x20; |

&#x20; v

Log Analytics Workspace

```



\---



\## Check AMA on Azure Arc



In the Azure portal:



```text

Azure Arc

→ Machines

→ <Server>

→ Extensions

```



Look for the Azure Monitor Agent extension.



On Linux this commonly appears as:



```text

AzureMonitorLinuxAgent

```



On Windows:



```text

AzureMonitorWindowsAgent

```



\---



\## Check AMA on Linux



Check installed Azure-related packages:



```bash

rpm -qa | grep -i azure

```



Check running processes:



```bash

ps -ef | grep -i azure

```



Depending on the installed version, AMA components and service names may differ.



\---



\## Check AMA Extension from Azure



Navigate to:



```text

Azure Arc

→ Machines

→ <RHEL Server>

→ Extensions

```



Verify:



```text

Provisioning State: Succeeded

```



\---



\## Check Azure Arc First



Before troubleshooting AMA, confirm Azure Arc itself is healthy:



```bash

azcmagent show

```



Then:



```bash

azcmagent check

```



The server should show as connected in Azure.



\---



\## Syslog Collection



On Linux, applications and network devices can send messages to rsyslog.



Example:



```text

pfSense

&#x20;  |

&#x20;  | UDP/TCP 514

&#x20;  v

RHEL rsyslog

&#x20;  |

&#x20;  v

Azure Monitor Agent

&#x20;  |

&#x20;  v

Data Collection Rule

&#x20;  |

&#x20;  v

Log Analytics

```



\---



\## Check rsyslog



```bash

systemctl status rsyslog

```



Restart if required:



```bash

sudo systemctl restart rsyslog

```



\---



\## Check Listening Syslog Ports



UDP:



```bash

sudo ss -lunp | grep 514

```



TCP:



```bash

sudo ss -ltnp | grep 514

```



\---



\## Verify Network Traffic Is Reaching the Collector



Use:



```bash

sudo tcpdump -i any port 514

```



For a specific source:



```bash

sudo tcpdump -i any host <SOURCE-IP> and port 514

```



This is extremely useful because it separates:



```text

Network problem

```



from:



```text

rsyslog / AMA / Azure problem

```



\---



\## Check Local Syslog



Depending on the rsyslog configuration, logs may be written to locations such as:



```text

/var/log/messages

```



or custom files such as:



```text

/var/log/network/remote.log

```



and:



```text

/var/log/pfsense.log

```



Check recent entries:



```bash

sudo tail -f /var/log/network/remote.log

```



Example:



```bash

sudo tail -f /var/log/pfsense.log

```



\---



\## Validate rsyslog Configuration



Before restarting rsyslog:



```bash

sudo rsyslogd -N1

```



A successful validation should report no configuration errors.



\---



\## Check Linux Firewall



```bash

sudo firewall-cmd --list-all

```



Check whether Syslog ports are open:



```bash

sudo firewall-cmd --list-ports

```



If required by the design:



```bash

sudo firewall-cmd --permanent --add-port=514/udp

```



```bash

sudo firewall-cmd --permanent --add-port=514/tcp

```



Reload:



```bash

sudo firewall-cmd --reload

```



\---



\## Verify Data in Log Analytics



After AMA and the DCR are configured, query the workspace.



Example:



```kusto

Syslog

| order by TimeGenerated desc

```



Check recent data:



```kusto

Syslog

| where TimeGenerated > ago(30m)

| order by TimeGenerated desc

```



\---



\## Check a Specific Host



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize Count=count() by HostName

| order by Count desc

```



\---



\## Check Syslog Process Names



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize Count=count() by ProcessName

| order by Count desc

```



This can help identify sources such as firewall `filterlog` events.



\---



\## Example pfSense Query



```kusto

Syslog

| where TimeGenerated > ago(30m)

| where ProcessName == "filterlog"

| project TimeGenerated,

&#x20;         HostName,

&#x20;         Facility,

&#x20;         SeverityLevel,

&#x20;         SyslogMessage

| order by TimeGenerated desc

```



\---



\## Heartbeat / Agent Health



Depending on the configured Azure monitoring components and data sources, agent/resource health can also be checked from Azure Monitor and the Arc resource.



Do not rely on a single query alone to determine whether the entire telemetry pipeline is healthy.



Check:



```text

Azure Arc connection

AMA extension status

DCR association

Local log generation

Log Analytics ingestion

```



\---



\## Troubleshooting No Logs in Sentinel



Follow the data path in order:



```text

Network Device

&#x20;    |

&#x20;    v

RHEL Network Interface

&#x20;    |

&#x20;    v

rsyslog

&#x20;    |

&#x20;    v

Local Log

&#x20;    |

&#x20;    v

Azure Monitor Agent

&#x20;    |

&#x20;    v

Data Collection Rule

&#x20;    |

&#x20;    v

Log Analytics

&#x20;    |

&#x20;    v

Microsoft Sentinel

```



Do not begin with Sentinel if the logs are not even reaching the RHEL server.



\---



\## Step 1 - Check Incoming Traffic



```bash

sudo tcpdump -i any port 514

```



If nothing appears, investigate:



\- Network device Syslog configuration

\- Routing

\- VLANs

\- Firewall rules

\- Source/destination IP

\- UDP/TCP configuration



\---



\## Step 2 - Check rsyslog



```bash

systemctl status rsyslog

```



Validate:



```bash

sudo rsyslogd -N1

```



Check local log files.



\---



\## Step 3 - Check Azure Arc



```bash

azcmagent show

```



Then:



```bash

azcmagent check

```



\---



\## Step 4 - Check AMA Extension



Azure:



```text

Azure Arc

→ Machine

→ Extensions

```



Verify the Azure Monitor Agent extension is healthy.



\---



\## Step 5 - Check DCR Association



Confirm that the correct RHEL Arc-enabled server is associated with the Data Collection Rule.



Also verify:



\- Syslog data source

\- Required facilities

\- Required severity levels

\- Destination workspace



\---



\## Step 6 - Query Log Analytics



```kusto

Syslog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



If the data exists in Log Analytics, the collection pipeline is functioning.



\---



\## Common Problem



A common troubleshooting mistake is assuming:



```text

Azure Arc Connected

```



means:



```text

Logs are reaching Sentinel

```



It does not.



A healthy Arc connection only confirms that the machine is connected to Azure Arc.



The rest of the telemetry pipeline must also be configured correctly.



\---



\## Security Considerations



\- Apply least privilege to Azure resources.

\- Protect the Log Analytics workspace.

\- Review DCR changes.

\- Monitor agent health.

\- Keep AMA updated.

\- Collect only required telemetry.

\- Avoid unnecessary high-volume ingestion.

\- Protect the Syslog collector from unauthorised access.

\- Restrict network access to Syslog ports where practical.



\---



\## Cost Consideration



Log ingestion can contribute to Azure monitoring and Microsoft Sentinel costs.



High-volume sources such as firewall logs can generate significant numbers of events.



Useful practices include:



\- Collect only required facilities and severities.

\- Avoid unnecessary duplicate ingestion.

\- Tune noisy sources.

\- Monitor workspace ingestion.

\- Review Azure Cost Management regularly.



Detection alerts and incidents should not be confused with the underlying volume of ingested telemetry.



\---



\## Validation Checklist



```text

\[ ] Network device sending Syslog

\[ ] RHEL receiving traffic on port 514

\[ ] rsyslog running

\[ ] Local log file receiving events

\[ ] Azure Arc connected

\[ ] AMA extension healthy

\[ ] DCR associated with correct server

\[ ] Correct Syslog facilities configured

\[ ] Correct Log Analytics workspace selected

\[ ] Syslog table receiving events

\[ ] Sentinel able to query the data

```



\---



\## Lessons Learned



\- Azure Arc and AMA perform different functions.

\- AMA requires a Data Collection Rule to define the telemetry collection.

\- `tcpdump` should be used early when troubleshooting Syslog ingestion.

\- Local log files should be checked before troubleshooting Azure.

\- `rsyslogd -N1` is useful for validating rsyslog configuration before restarting the service.

\- A healthy AMA installation does not guarantee that the correct DCR is associated.

\- The telemetry pipeline should be tested one stage at a time.

\- Firewall logs can be very noisy, so ingestion and detection rules should be tuned appropriately.

\- Successful ingestion into Log Analytics should be confirmed before troubleshooting Sentinel analytics.

