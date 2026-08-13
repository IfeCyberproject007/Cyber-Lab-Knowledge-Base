\# Cybersecurity Lab Troubleshooting



\## Overview



This folder documents troubleshooting scenarios encountered while building and operating the Cyber Lab environment.



Unlike general command references, these documents focus on practical problems, investigation steps, root causes, validation methods, and lessons learned.



The troubleshooting scenarios cover technologies including:



```text

Microsoft Sentinel

Microsoft Defender XDR

Azure Arc

Azure Monitor Agent

RHEL Linux

rsyslog

pfSense

Cisco VLANs

DNS

Windows Server

```



The objective is to demonstrate a structured troubleshooting methodology rather than simply documenting the final solution.



\---



\# Folder Structure



```text

11-Troubleshooting/

│

├── README.md

├── sentinel-log-ingestion.md

├── syslog-not-received.md

├── azure-arc-connectivity.md

├── defender-alert-noise.md

├── vlan-connectivity.md

├── dns-resolution.md

└── troubleshooting-methodology.md

```



\---



\# Troubleshooting Approach



Most issues in the lab are investigated using the following process:



```text

Identify Problem

&#x20;     ↓

Confirm Symptoms

&#x20;     ↓

Establish Scope

&#x20;     ↓

Check Configuration

&#x20;     ↓

Collect Evidence

&#x20;     ↓

Test Connectivity

&#x20;     ↓

Review Logs

&#x20;     ↓

Form Hypothesis

&#x20;     ↓

Test Change

&#x20;     ↓

Validate Resolution

&#x20;     ↓

Document Findings

```



Changes should be based on evidence rather than assumptions.



\---



\# Microsoft Sentinel Log Ingestion



`sentinel-log-ingestion.md`



Covers troubleshooting situations where expected logs are not appearing in Microsoft Sentinel or Log Analytics.



Areas investigated include:



```text

Data Collection Rules

Azure Monitor Agent

Azure Arc

Log Analytics workspace

Syslog configuration

CEF configuration

Source devices

Network connectivity

KQL validation

```



A typical troubleshooting path is:



```text

Source Device

&#x20;    ↓

Log Forwarder

&#x20;    ↓

Azure Monitor Agent

&#x20;    ↓

Data Collection Rule

&#x20;    ↓

Log Analytics

&#x20;    ↓

Microsoft Sentinel

```



Each stage should be validated independently.



\---



\# Syslog Not Received



`syslog-not-received.md`



Documents troubleshooting for missing pfSense Syslog events on the RHEL log collector.



Investigation areas include:



```text

pfSense remote logging configuration

RHEL network connectivity

rsyslog service

UDP/TCP port 514

firewalld

rsyslog configuration

tcpdump packet capture

Log files

```



Useful validation commands include:



```bash

systemctl status rsyslog

```



```bash

ss -lunp | grep 514

```



```bash

sudo tcpdump -ni ens192 port 514

```



The objective is to determine whether the issue exists at the:



```text

Sender

Network

Receiver

Service

Configuration

```



layer.



\---



\# Azure Arc Connectivity



`azure-arc-connectivity.md`



Documents troubleshooting for Azure Arc Connected Machine Agent connectivity.



Checks may include:



```text

Agent status

Network connectivity

DNS resolution

HTTPS access

Azure Arc service status

Azure resource state

Azure Monitor Agent

Heartbeat data

```



Example Sentinel/Log Analytics validation:



```kusto

Heartbeat

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



Heartbeat data can help verify that the connected machine is communicating with Azure monitoring services.



\---



\# Microsoft Defender Alert Noise



`defender-alert-noise.md`



Documents investigation and tuning of security detections that produce legitimate or expected activity.



An example from the lab involved PowerShell activity initiated by:



```text

gc\_worker.exe

```



Investigation identified the initiating process path as associated with the Azure Connected Machine Agent.



Rather than immediately suppressing PowerShell detections, the activity was investigated using:



```text

Process name

Process path

Parent process

Command line

Device

Account

File hash

Associated service

Expected system behaviour

```



After validation, the detection logic could be tuned to reduce known legitimate noise.



Example:



```kusto

| where InitiatingProcessFileName !\~ "gc\_worker.exe"

```



The important principle is:



```text

Alert

&#x20; ↓

Investigate

&#x20; ↓

Validate

&#x20; ↓

Understand Cause

&#x20; ↓

Tune

```



not:



```text

Alert

&#x20; ↓

Exclude Immediately

```



\---



\# VLAN Connectivity



`vlan-connectivity.md`



Documents troubleshooting of communication between segmented network environments.



The lab contains multiple VLANs, including separate endpoint and infrastructure networks.



Troubleshooting includes:



```text

Switch access ports

802.1Q trunk configuration

Allowed VLANs

pfSense VLAN interfaces

Default gateways

Firewall rules

DHCP

Routing

DNS

ESXi networking

```



A useful troubleshooting order is:



```text

Physical Link

&#x20;    ↓

Switch Port

&#x20;    ↓

VLAN Membership

&#x20;    ↓

Trunk

&#x20;    ↓

Gateway

&#x20;    ↓

Routing

&#x20;    ↓

Firewall

&#x20;    ↓

DNS

```



This prevents application-level troubleshooting when the actual issue exists lower in the network stack.



\---



\# DNS Resolution



`dns-resolution.md`



Documents troubleshooting where a device has network connectivity but cannot correctly access or resolve a service.



The investigation distinguishes between:



```text

Network connectivity

DNS resolution

Routing

Firewall filtering

Application problems

```



Example:



```bash

ping 8.8.8.8

```



may succeed while:



```bash

ping example.com

```



fails.



This suggests that basic IP connectivity exists and DNS should be investigated.



Useful tools include:



```text

nslookup

dig

Resolve-DnsName

ipconfig /all

Get-DnsClientServerAddress

```



\---



\# Troubleshooting Methodology



`troubleshooting-methodology.md`



Documents the general troubleshooting approach used throughout the lab.



The methodology emphasises:



```text

Evidence collection

Layer-by-layer investigation

Controlled changes

Validation

Rollback awareness

Documentation

Root cause analysis

```



The goal is not simply to make a problem disappear.



The goal is to understand:



```text

What failed?

Why did it fail?

What evidence confirms the cause?

What change resolved it?

How was the resolution validated?

Could the issue happen again?

```



\---



\# Useful Windows Commands



Display IP configuration:



```powershell

ipconfig /all

```



Test connectivity:



```powershell

Test-Connection 10.1.30.1

```



Test a specific TCP port:



```powershell

Test-NetConnection 10.1.30.100 -Port 514

```



Check DNS:



```powershell

Resolve-DnsName microsoft.com

```



Display routes:



```powershell

route print

```



\---



\# Useful Linux Commands



Network configuration:



```bash

ip addr

```



Routing:



```bash

ip route

```



Listening services:



```bash

ss -tulpn

```



Service status:



```bash

systemctl status <service>

```



Recent service logs:



```bash

journalctl -u <service>

```



Packet capture:



```bash

sudo tcpdump -ni <interface>

```



DNS:



```bash

dig microsoft.com

```



\---



\# Useful KQL Validation



Check recent Syslog:



```kusto

Syslog

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



Check heartbeat:



```kusto

Heartbeat

| where TimeGenerated > ago(1h)

| order by TimeGenerated desc

```



Check endpoint processes:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1h)

| order by Timestamp desc

```



\---



\# Troubleshooting Principles



\## Start with the Symptom



Clearly define what is failing.



Avoid:



```text

Sentinel is broken.

```



Prefer:



```text

pfSense firewall events are not appearing in the

Syslog table in Log Analytics.

```



This provides a testable problem statement.



\---



\## Change One Thing at a Time



Making several changes simultaneously can hide the real root cause.



Prefer:



```text

Change

&#x20; ↓

Test

&#x20; ↓

Record Result

&#x20; ↓

Continue

```



\---



\## Validate Every Layer



For a logging pipeline such as:



```text

pfSense

&#x20;  ↓

RHEL

&#x20;  ↓

rsyslog

&#x20;  ↓

AMA

&#x20;  ↓

DCR

&#x20;  ↓

Log Analytics

&#x20;  ↓

Sentinel

```



do not assume the entire pipeline is broken.



Validate each stage independently.



\---



\## Use Packet Capture When Necessary



Packet capture can answer a very important question:



```text

Is the traffic actually reaching the server?

```



Example:



```bash

sudo tcpdump -ni ens192 port 514

```



If packets are visible:



```text

Sender and network path are probably functioning.

```



The investigation can then move toward:



```text

Firewall

Listening service

rsyslog configuration

File routing

Agent ingestion

```



\---



\## Read the Logs



Error messages often provide more useful information than repeatedly changing configuration.



Useful examples:



```bash

journalctl -u rsyslog

```



```bash

journalctl -xe

```



Windows:



```powershell

Get-WinEvent

```



Azure:



```text

Azure Arc status

AMA status

DCR configuration

Log Analytics tables

```



\---



\## Validate the Resolution



A successful configuration change does not automatically prove the original problem is resolved.



Validation should reproduce the original test.



Example:



```text

Problem:

pfSense logs missing from Sentinel.



Change:

Corrected Syslog/DCR configuration.



Validation:

Generate firewall activity

&#x20;       ↓

Confirm packet reaches RHEL

&#x20;       ↓

Confirm local log written

&#x20;       ↓

Confirm event appears in Log Analytics

&#x20;       ↓

Run KQL

&#x20;       ↓

Confirm Sentinel visibility

```



\---



\# Documentation



Each troubleshooting document should record:



```text

Problem

Environment

Symptoms

Investigation

Evidence

Root Cause

Resolution

Validation

Lessons Learned

```



This creates a repeatable technical reference and provides evidence of practical troubleshooting experience.



\---



\# Key Lessons



\- Clearly define the problem before changing configuration.

\- Troubleshoot from evidence rather than assumptions.

\- Validate each layer independently.

\- Use packet capture to confirm whether traffic reaches a destination.

\- Check service status and listening ports before changing configuration.

\- Distinguish connectivity problems from DNS problems.

\- Verify DCR and AMA configuration when troubleshooting Azure log ingestion.

\- Investigate legitimate security activity before creating exclusions.

\- Tune detections only after understanding the source of noise.

\- Make controlled changes and validate the effect.

\- Document both the root cause and the final resolution.

