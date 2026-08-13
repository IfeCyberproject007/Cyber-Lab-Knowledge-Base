\# Cybersecurity Troubleshooting Methodology



\## Overview



This document describes the structured troubleshooting methodology used throughout the Cyber Lab.



The approach is designed for cybersecurity, networking, endpoint, server, cloud, and SIEM troubleshooting.



The primary objective is not simply to restore functionality, but to understand:



```text

What happened?

What is affected?

Where is the failure?

What evidence supports the conclusion?

What is the root cause?

How can the issue be resolved safely?

How can the resolution be validated?

```



\---



\# Core Troubleshooting Workflow



```text

Identify the Problem

&#x20;       ↓

Confirm the Symptoms

&#x20;       ↓

Determine the Scope

&#x20;       ↓

Collect Evidence

&#x20;       ↓

Establish a Baseline

&#x20;       ↓

Form a Hypothesis

&#x20;       ↓

Test the Hypothesis

&#x20;       ↓

Implement a Controlled Change

&#x20;       ↓

Validate the Result

&#x20;       ↓

Determine Root Cause

&#x20;       ↓

Document Findings

```



\---



\# 1. Define the Problem



Start with a precise problem statement.



Avoid:



```text

Sentinel is not working.

```



Prefer:



```text

pfSense firewall events have not appeared

in the Microsoft Sentinel Syslog table

during the expected time window.

```



A precise problem statement makes the issue measurable and testable.



\---



\# 2. Confirm the Symptoms



Reproduce or verify the problem before making changes.



Questions include:



```text

What exactly is failing?

When did it start?

Is the failure consistent?

What was the expected result?

What is the actual result?

Was the service previously working?

```



Capture relevant:



```text

Error messages

Timestamps

Device names

IP addresses

Event IDs

Alert IDs

Screenshots

Logs

Query results

```



\---



\# 3. Determine the Scope



Establish how much of the environment is affected.



For example:



```text

One user?

One endpoint?

One server?

One VLAN?

All servers?

One security tool?

Entire environment?

```



Scope can significantly narrow the investigation.



Example:



```text

One server affected

&#x20;     ↓

Investigate server-specific configuration



All servers affected

&#x20;     ↓

Investigate shared infrastructure

```



\---



\# 4. Check Recent Changes



Determine whether anything changed before the issue started.



Examples:



```text

Firewall rule

DNS configuration

VLAN configuration

Software update

Agent deployment

DCR modification

Security policy

Certificate

Network change

Service restart

```



A recent change is not automatically the root cause, but it provides useful investigation context.



\---



\# 5. Collect Evidence Before Changing Configuration



Evidence may include:



```text

System logs

Security events

Network captures

Service status

Configuration

Process activity

Network connections

Authentication events

KQL results

Defender timeline

Azure resource status

```



Useful Linux commands:



```bash

systemctl status <service>

```



```bash

journalctl -u <service>

```



```bash

ss -tulpn

```



```bash

tcpdump

```



Useful Windows commands:



```powershell

Get-Service

```



```powershell

Get-WinEvent

```



```powershell

Get-NetIPConfiguration

```



```powershell

Test-NetConnection

```



\---



\# 6. Troubleshoot Layer by Layer



Complex systems should be broken into components.



For network communication:



```text

Physical

&#x20;  ↓

Interface

&#x20;  ↓

VLAN

&#x20;  ↓

IP Configuration

&#x20;  ↓

Gateway

&#x20;  ↓

Routing

&#x20;  ↓

Firewall

&#x20;  ↓

DNS

&#x20;  ↓

Application

```



For Sentinel ingestion:



```text

Log Source

&#x20;  ↓

Network

&#x20;  ↓

Collector

&#x20;  ↓

rsyslog

&#x20;  ↓

Azure Monitor Agent

&#x20;  ↓

Data Collection Rule

&#x20;  ↓

Log Analytics

&#x20;  ↓

Microsoft Sentinel

```



Validate each layer independently.



\---



\# 7. Start with Simple Tests



Begin with tests that quickly eliminate large groups of possible causes.



Examples:



```bash

ping <gateway>

```



```bash

ip route

```



```bash

ss -tulpn

```



Windows:



```powershell

ipconfig /all

```



```powershell

Resolve-DnsName microsoft.com

```



```powershell

Test-NetConnection <HOST> -Port <PORT>

```



Simple tests often reveal whether deeper troubleshooting is necessary.



\---



\# 8. Use Known-Good Comparisons



Compare the affected system with one that works.



Examples:



```text

Working server vs affected server

Working VLAN vs affected VLAN

Working endpoint vs affected endpoint

Working DCR association vs affected association

```



Compare:



```text

Configuration

Services

Agent versions

Firewall rules

DNS

Routes

Policies

Logs

```



This can reveal differences quickly.



\---



\# 9. Form a Hypothesis



Based on the evidence, develop a testable explanation.



Example:



```text

Evidence:

Syslog packets reach the RHEL server,

but no events are written to pfsense.log.



Hypothesis:

The problem exists in the local rsyslog

configuration or log-routing rules.

```



A useful hypothesis should predict what the next test will show.



\---



\# 10. Test the Hypothesis



Choose a test that can confirm or reject the hypothesis.



Example:



```bash

sudo rsyslogd -N1

```



or:



```bash

sudo tcpdump -ni ens192 port 514

```



If the result contradicts the hypothesis, return to the evidence and form a new one.



Do not force evidence to fit the original assumption.



\---



\# 11. Change One Thing at a Time



Avoid making multiple configuration changes simultaneously.



Prefer:



```text

Change

&#x20;  ↓

Test

&#x20;  ↓

Observe

&#x20;  ↓

Document

```



rather than:



```text

Change firewall

Change DNS

Change VLAN

Restart services

Reinstall agent

&#x20;       ↓

Problem disappears

&#x20;       ↓

Root cause unknown

```



Controlled changes make troubleshooting repeatable.



\---



\# 12. Prefer Reversible Changes



Before changing configuration, consider:



```text

Can this be rolled back?

What was the original value?

Could this affect production?

Could evidence be destroyed?

```



Where appropriate, record the original configuration before modification.



\---



\# 13. Avoid Disabling Security Controls



Do not immediately disable:



```text

Firewall

Antivirus

EDR

SELinux

Conditional Access

Security policy

```



to solve a problem.



Instead determine whether the control is actually responsible.



If temporary testing requires a security change, keep it:



```text

Scoped

Documented

Time-limited

Reversible

```



and restore the intended security posture afterward.



\---



\# 14. Use Packet Capture When Appropriate



Packet capture can answer:



```text

Did the traffic reach the destination?

```



Example:



```bash

sudo tcpdump -ni ens192 port 514

```



If packets arrive:



```text

Sender

Network

Routing

&#x20;       ↓

Likely functioning to the capture point

```



The investigation can move further up the stack.



If packets do not arrive, investigate upstream components.



\---



\# 15. Read Logs Before Restarting Services



Restarting a service may temporarily resolve a symptom while destroying useful context.



Before restarting, inspect:



```bash

journalctl -u <service>

```



Windows:



```powershell

Get-WinEvent

```



Security platforms:



```text

Device timeline

Alert evidence

Incident timeline

Audit logs

```



Preserve useful evidence when investigating security incidents.



\---



\# 16. Distinguish Symptom from Root Cause



Example:



```text

Symptom:

Sentinel has no pfSense logs.



Possible cause:

AMA not collecting Syslog.



Root cause:

RHEL resource was not associated with

the required Data Collection Rule.

```



Fixing the symptom without understanding the root cause may allow the issue to return.



\---



\# 17. Distinguish Correlation from Causation



A change occurring shortly before a failure does not automatically prove it caused the failure.



Use evidence.



Example:



```text

Windows update installed

&#x20;       +

Application stopped working

```



does not automatically mean:



```text

Windows update caused the failure.

```



Validate the relationship.



\---



\# 18. Security Alert Investigation



For a security alert:



```text

Alert

&#x20;  ↓

Validate telemetry

&#x20;  ↓

Identify affected device/user

&#x20;  ↓

Review process tree

&#x20;  ↓

Review command line

&#x20;  ↓

Review network activity

&#x20;  ↓

Review file activity

&#x20;  ↓

Review authentication

&#x20;  ↓

Correlate evidence

&#x20;  ↓

Classify

```



Possible classifications include:



```text

True Positive

Benign Positive

False Positive

Expected Administrative Activity

Requires Further Investigation

```



\---



\# 19. Do Not Tune Before Investigating



Detection noise should be investigated before exclusions are created.



Example:



```text

Suspicious PowerShell

&#x20;      ↓

Identify parent

&#x20;      ↓

Validate executable

&#x20;      ↓

Check path

&#x20;      ↓

Check hash/signature

&#x20;      ↓

Understand software context

&#x20;      ↓

Tune if justified

```



This protects detection coverage.



\---



\# 20. Use Time as an Investigation Pivot



Timestamps are essential when correlating security events.



Start from a known event:



```text

14:32 – Failed authentication

14:34 – PowerShell execution

14:35 – External connection

14:36 – File created

```



This can reveal relationships that are not obvious when each event is viewed independently.



\---



\# 21. Use KQL Broadly Before Narrowing



When troubleshooting missing security data, begin broadly.



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(1d)

| order by Timestamp desc

```



Then add filters.



Similarly:



```kusto

Syslog

| where TimeGenerated > ago(1d)

| order by TimeGenerated desc

```



Then narrow to:



```kusto

| where ProcessName == "filterlog"

```



This helps identify which filter removes the expected data.



\---



\# 22. Expand the Time Range



If a query returns nothing:



```text

15 minutes

&#x20;   ↓

1 hour

&#x20;   ↓

1 day

```



No result in a short time window does not automatically mean telemetry is missing.



There may simply be no recent matching activity.



\---



\# 23. Validate the Fix



After implementing a change, reproduce the original test.



Example:



```text

Original problem:

pfSense events missing from Sentinel.



Validation:

Generate firewall activity

&#x20;       ↓

Confirm packet on RHEL

&#x20;       ↓

Confirm local log

&#x20;       ↓

Confirm Syslog table

&#x20;       ↓

Confirm Sentinel detection

```



The change itself is not the validation.



\---



\# 24. Monitor After Resolution



Some issues reappear after:



```text

Service restart

DHCP renewal

Policy refresh

Agent update

Reboot

Log rotation

Configuration sync

```



Where appropriate, continue monitoring after the immediate fix.



\---



\# 25. Document the Root Cause



A troubleshooting record should contain:



```text

Problem

Environment

Impact

Symptoms

Evidence

Investigation

Root Cause

Resolution

Validation

Lessons Learned

```



This turns a one-time fix into reusable operational knowledge.



\---



\# Root Cause Analysis Template



```text

Problem:

What failed?



Impact:

What systems/users/services were affected?



Timeline:

When did the issue begin?



Evidence:

What logs, commands or telemetry were collected?



Root Cause:

What actually caused the issue?



Resolution:

What change corrected the issue?



Validation:

How was successful recovery confirmed?



Prevention:

What could reduce the chance of recurrence?

```



\---



\# Example – Syslog Investigation



```text

Problem:

pfSense events missing.



Step 1:

Confirm pfSense logging configuration.



Step 2:

Capture UDP 514 on RHEL.



Step 3:

Check rsyslog service.



Step 4:

Check listening port.



Step 5:

Check local log file.



Step 6:

Check Azure Arc / AMA.



Step 7:

Check DCR association.



Step 8:

Query Syslog table.



Step 9:

Generate new test event.



Step 10:

Confirm end-to-end ingestion.

```



\---



\# Example – Endpoint Detection Investigation



```text

Problem:

Suspicious PowerShell detected.



Step 1:

Review command line.



Step 2:

Identify parent process.



Step 3:

Check executable path.



Step 4:

Check file hash/signature.



Step 5:

Review network activity.



Step 6:

Review file and registry activity.



Step 7:

Review device context.



Step 8:

Classify activity.



Step 9:

Tune detection only if justified.



Step 10:

Retest detection coverage.

```



\---



\# Example – Network Troubleshooting



```text

Problem:

Endpoint cannot reach server.



Step 1:

Check client IP.



Step 2:

Check local gateway.



Step 3:

Check switch access VLAN.



Step 4:

Check trunk.



Step 5:

Check pfSense interface.



Step 6:

Check routing.



Step 7:

Check firewall.



Step 8:

Check destination firewall.



Step 9:

Check listening service.



Step 10:

Test the application.

```



\---



\# Key Principles



```text

Evidence before assumptions

Scope before changes

Simple tests before complex tests

One change at a time

Validate every layer

Preserve security controls

Document the root cause

Retest the original symptom

```



\---



\# Final Troubleshooting Model



```text

OBSERVE

&#x20;  ↓

SCOPE

&#x20;  ↓

COLLECT

&#x20;  ↓

ANALYSE

&#x20;  ↓

HYPOTHESISE

&#x20;  ↓

TEST

&#x20;  ↓

REMEDIATE

&#x20;  ↓

VALIDATE

&#x20;  ↓

DOCUMENT

```



This methodology provides a consistent approach for investigating cybersecurity, networking, cloud, endpoint, server, and monitoring problems throughout the lab.

