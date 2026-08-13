\# Syslog and CEF Ingestion into Microsoft Sentinel



\## Overview



This document describes the ingestion of network-device security logs into Microsoft Sentinel using a Red Hat Enterprise Linux (RHEL) Syslog collector, Azure Arc, Azure Monitor Agent (AMA), Data Collection Rules (DCR), and Log Analytics.



The objective is to provide centralised visibility of firewall and network-device activity within Microsoft Sentinel.



\---



\# Lab Architecture



```text

&#x20;                 NETWORK DEVICES



&#x20;         pfSense Firewall     Cisco Switch

&#x20;                |                  |

&#x20;                +--------+---------+

&#x20;                         |

&#x20;                   Syslog / CEF

&#x20;                   UDP/TCP 514

&#x20;                         |

&#x20;                         v

&#x20;                RHEL Syslog Server

&#x20;                         |

&#x20;                      rsyslog

&#x20;                         |

&#x20;                         v

&#x20;                    Azure Arc

&#x20;                         |

&#x20;                         v

&#x20;              Azure Monitor Agent

&#x20;                         |

&#x20;                         v

&#x20;              Data Collection Rule

&#x20;                         |

&#x20;                         v

&#x20;             Log Analytics Workspace

&#x20;                         |

&#x20;                         v

&#x20;               Microsoft Sentinel

```



\---



\# RHEL Syslog Collector



The RHEL server acts as the central Syslog collector.



Its responsibilities include:



\- Receiving Syslog from network devices

\- Processing logs with rsyslog

\- Writing logs locally

\- Providing the collection point for Azure Monitor Agent

\- Forwarding configured telemetry into Azure



\---



\# Check RHEL IP Address



```bash

ip addr

```



Short version:



```bash

ip a

```



Check routing:



```bash

ip route

```



\---



\# Test Network Connectivity



Test the firewall:



```bash

ping <FIREWALL-IP>

```



Test another network device:



```bash

ping <NETWORK-DEVICE-IP>

```



\---



\# Check rsyslog



```bash

systemctl status rsyslog

```



Start if required:



```bash

sudo systemctl start rsyslog

```



Restart:



```bash

sudo systemctl restart rsyslog

```



Enable at boot:



```bash

sudo systemctl enable rsyslog

```



\---



\# Validate rsyslog Configuration



Before restarting after a configuration change:



```bash

sudo rsyslogd -N1

```



This checks the configuration for errors.



\---



\# rsyslog Configuration



Configuration files are commonly located in:



```text

/etc/rsyslog.conf

```



and:



```text

/etc/rsyslog.d/

```



List additional configurations:



```bash

ls -la /etc/rsyslog.d/

```



\---



\# Enable UDP Syslog



A typical rsyslog configuration can include:



```text

module(load="imudp")

input(type="imudp" port="514")

```



\---



\# Enable TCP Syslog



```text

module(load="imtcp")

input(type="imtcp" port="514")

```



After making changes:



```bash

sudo rsyslogd -N1

```



Then:



```bash

sudo systemctl restart rsyslog

```



\---



\# Check Port 514



UDP:



```bash

sudo ss -lunp | grep 514

```



TCP:



```bash

sudo ss -ltnp | grep 514

```



Alternative:



```bash

sudo netstat -tulpn | grep 514

```



if `netstat` is installed.



\---



\# RHEL Firewall



Check active configuration:



```bash

sudo firewall-cmd --list-all

```



Check open ports:



```bash

sudo firewall-cmd --list-ports

```



\---



\# Allow UDP 514



If required by the design:



```bash

sudo firewall-cmd --permanent --add-port=514/udp

```



\---



\# Allow TCP 514



```bash

sudo firewall-cmd --permanent --add-port=514/tcp

```



Reload:



```bash

sudo firewall-cmd --reload

```



Verify:



```bash

sudo firewall-cmd --list-ports

```



\---



\# Verify Incoming Syslog Traffic



One of the most useful troubleshooting commands is:



```bash

sudo tcpdump -i any port 514

```



For UDP only:



```bash

sudo tcpdump -i any udp port 514

```



For TCP:



```bash

sudo tcpdump -i any tcp port 514

```



\---



\# Check a Specific Source



```bash

sudo tcpdump -i any host <SOURCE-IP> and port 514

```



Example workflow:



```text

Logs visible in tcpdump

&#x20;       |

&#x20;       v

Network path is working

&#x20;       |

&#x20;       v

Investigate rsyslog / AMA / DCR

```



If nothing appears:



```text

Investigate source device

Routing

VLAN

Firewall

Destination IP

Port

Protocol

```



\---



\# Local Log Files



Logs can be stored locally for validation.



Examples:



```text

/var/log/network/remote.log

```



and:



```text

/var/log/pfsense.log

```



Check:



```bash

sudo tail -f /var/log/network/remote.log

```



or:



```bash

sudo tail -f /var/log/pfsense.log

```



\---



\# Search Logs



```bash

sudo grep "keyword" /var/log/network/remote.log

```



Search for an IP:



```bash

sudo grep "<IP-ADDRESS>" /var/log/pfsense.log

```



\---



\# Generate a Test Syslog Message



Generate a local test message:



```bash

logger "Sentinel Syslog Test Message"

```



Then search:



```bash

grep "Sentinel Syslog Test Message" /var/log/messages

```



The exact destination depends on the rsyslog configuration.



\---



\# pfSense Configuration



Configure remote logging in pfSense from the web interface.



Typical path:



```text

Status

→ System Logs

→ Settings

→ Remote Logging

```



Configure:



```text

Remote Log Server:

<RHEL-IP>:514

```



Select the required log categories.



For security monitoring, firewall events are particularly useful.



\---



\# pfSense Firewall Events



pfSense commonly generates firewall events using:



```text

filterlog

```



Once ingested into Log Analytics:



```kusto

Syslog

| where ProcessName == "filterlog"

| top 20 by TimeGenerated desc

```



\---



\# Cisco Syslog



A Cisco IOS switch can be configured to send Syslog to the collector.



Example:



```text

configure terminal

logging host <RHEL-IP>

logging trap informational

logging on

end

```



Verify:



```text

show logging

```



Exact commands can vary by Cisco platform and IOS version.



\---



\# Cisco Syslog Severity



Common Cisco logging levels include:



```text

0 Emergencies

1 Alerts

2 Critical

3 Errors

4 Warnings

5 Notifications

6 Informational

7 Debugging

```



Example:



```text

logging trap informational

```



collects severity 6 and more severe events.



Avoid enabling unnecessary debugging for normal monitoring.



\---



\# Azure Arc



The RHEL collector is onboarded to Azure Arc.



Check:



```bash

azcmagent show

```



Connectivity test:



```bash

azcmagent check

```



In Azure verify:



```text

Azure Arc

→ Machines

→ RHEL Collector

→ Status: Connected

```



\---



\# Azure Monitor Agent



Check the Arc machine:



```text

Azure Arc

→ Machines

→ RHEL Collector

→ Extensions

```



Verify:



```text

AzureMonitorLinuxAgent

```



has a successful provisioning state.



\---



\# Data Collection Rule



The DCR determines which Syslog data AMA collects.



Verify:



```text

Data Collection Rule

├── Correct RHEL resource

├── Syslog data source

├── Required facilities

├── Required severity levels

└── Correct Log Analytics destination

```



\---



\# Log Analytics Validation



Check for recent Syslog:



```kusto

Syslog

| where TimeGenerated > ago(30m)

| order by TimeGenerated desc

```



\---



\# Check Source Hosts



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize Events=count() by HostName

| order by Events desc

```



\---



\# Check Facilities



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize Events=count() by Facility

| order by Events desc

```



\---



\# Check Severity



```kusto

Syslog

| where TimeGenerated > ago(1h)

| summarize Events=count() by SeverityLevel

| order by Events desc

```



\---



\# Check pfSense



```kusto

Syslog

| where TimeGenerated > ago(1h)

| where ProcessName == "filterlog"

| project

&#x20;   TimeGenerated,

&#x20;   HostName,

&#x20;   Facility,

&#x20;   SeverityLevel,

&#x20;   SyslogMessage

| order by TimeGenerated desc

```



\---



\# Common Event Format



CEF is a standardised security-event format.



The architecture can be:



```text

Security Device

&#x20;     |

&#x20;     | CEF over Syslog

&#x20;     v

RHEL Collector

&#x20;     |

&#x20;     v

AMA

&#x20;     |

&#x20;     v

Log Analytics

&#x20;     |

&#x20;     v

CommonSecurityLog

```



\---



\# Validate CEF



```kusto

CommonSecurityLog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



\---



\# Identify CEF Products



```kusto

CommonSecurityLog

| where TimeGenerated > ago(24h)

| summarize Events=count()

&#x20;   by DeviceVendor, DeviceProduct

| order by Events desc

```



\---



\# Syslog vs CEF



```text

Raw / Standard Syslog

&#x20;       ↓

Syslog table



CEF-formatted Security Events

&#x20;       ↓

CommonSecurityLog table

```



Do not assume that enabling both connectors means every source will automatically populate both tables.



The source must actually generate the appropriate format and the collection configuration must support it.



\---



\# End-to-End Troubleshooting



Use this sequence:



```text

SOURCE DEVICE

&#x20;     |

&#x20;     | 1. Is logging enabled?

&#x20;     v

NETWORK

&#x20;     |

&#x20;     | 2. Is routing correct?

&#x20;     v

RHEL

&#x20;     |

&#x20;     | 3. tcpdump sees packets?

&#x20;     v

RSYSLOG

&#x20;     |

&#x20;     | 4. Is rsyslog running?

&#x20;     v

LOCAL LOG

&#x20;     |

&#x20;     | 5. Are events written locally?

&#x20;     v

AZURE ARC

&#x20;     |

&#x20;     | 6. Connected?

&#x20;     v

AMA

&#x20;     |

&#x20;     | 7. Extension healthy?

&#x20;     v

DCR

&#x20;     |

&#x20;     | 8. Correct resource/facility/severity?

&#x20;     v

LOG ANALYTICS

&#x20;     |

&#x20;     | 9. Syslog/CommonSecurityLog populated?

&#x20;     v

SENTINEL

&#x20;     |

&#x20;     | 10. Detection query working?

&#x20;     v

ANALYTICS RULE

```



\---



\# Troubleshooting Commands



```bash

ip a

ip route

ping <SOURCE-IP>



systemctl status rsyslog



sudo ss -lunp | grep 514

sudo ss -ltnp | grep 514



sudo firewall-cmd --list-all



sudo tcpdump -i any port 514



sudo rsyslogd -N1



sudo tail -f /var/log/network/remote.log



azcmagent show

azcmagent check

```



\---



\# Common Problem - No Packets



If:



```bash

sudo tcpdump -i any port 514

```



shows nothing, investigate:



```text

Source logging configuration

Wrong destination IP

Wrong port

Wrong protocol

Routing

VLAN

Network firewall

RHEL firewall

```



\---



\# Common Problem - Packets Arrive but No Local Log



If `tcpdump` shows traffic but the local file is empty:



Check:



```bash

systemctl status rsyslog

```



Then:



```bash

sudo rsyslogd -N1

```



Review:



```text

/etc/rsyslog.conf

/etc/rsyslog.d/

```



\---



\# Common Problem - Local Logs but No Azure Logs



If:



```text

tcpdump = YES

local logs = YES

Log Analytics = NO

```



check:



```text

Azure Arc

AMA

DCR association

Syslog facility

Severity

Workspace destination

```



\---



\# Common Problem - Syslog Works but CEF Does Not



Check whether the source is actually generating valid CEF-formatted events.



Receiving normal Syslog does not automatically mean:



```text

CommonSecurityLog

```



will contain data.



\---



\# Common Problem - Missing Recent Records



Temporarily widen the KQL time range:



```kusto

Syslog

| where TimeGenerated > ago(1d)

| order by TimeGenerated desc

```



If older records exist but recent ones do not, investigate the ingestion pipeline.



\---



\# Security Considerations



\- Restrict access to the RHEL collector.

\- Permit Syslog only from required network sources where practical.

\- Keep RHEL patched.

\- Protect Azure Arc and AMA configuration.

\- Apply least privilege to the Log Analytics workspace.

\- Review DCR modifications.

\- Protect security logs from unauthorised modification.

\- Do not expose Syslog collection ports unnecessarily.

\- Use encrypted transport where supported and required.

\- Never store Azure credentials or secrets in GitHub.



\---



\# Cost Considerations



Firewall logs can produce high event volumes.



Consider:



```text

Required log categories

Syslog facility

Severity

Duplicate collection

Debug logging

Retention

```



Avoid collecting data solely because it is available.



The goal is:



```text

Security Value

&#x20;     >

Unnecessary Noise and Cost

```



\---



\# Validation Checklist



```text

\[ ] pfSense/Cisco logging enabled

\[ ] Correct RHEL destination IP

\[ ] Correct protocol and port

\[ ] RHEL reachable

\[ ] Port 514 listening

\[ ] RHEL firewall configured

\[ ] tcpdump receives packets

\[ ] rsyslog running

\[ ] rsyslog configuration valid

\[ ] Local logs populated

\[ ] Azure Arc connected

\[ ] AMA healthy

\[ ] DCR associated

\[ ] Correct facilities selected

\[ ] Correct severities selected

\[ ] Correct workspace selected

\[ ] Syslog table populated

\[ ] CommonSecurityLog checked where CEF is used

\[ ] Sentinel query tested

```



\---



\# Lessons Learned



\- Validate the ingestion pipeline one stage at a time.

\- `tcpdump` is one of the most useful tools for separating network problems from collector/Azure problems.

\- Seeing packets on port 514 does not prove rsyslog is processing them.

\- Seeing local logs does not prove AMA is forwarding them.

\- Azure Arc connectivity does not prove log ingestion is working.

\- AMA requires the correct DCR configuration and resource association.

\- Syslog and CEF should not be treated as interchangeable.

\- Firewall logs should be tuned to balance detection value, noise, and ingestion volume.

\- Always confirm data in Log Analytics before troubleshooting Sentinel analytics rules.

