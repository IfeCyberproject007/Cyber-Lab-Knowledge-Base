\# Microsoft Sentinel Automation Rules



\## Overview



Microsoft Sentinel Automation Rules allow automated actions to be performed when security incidents or alerts meet specified conditions.



Automation rules can help standardise incident handling, reduce repetitive analyst tasks, and trigger Azure Logic App playbooks.



In my lab, an automation rule is used to trigger a Logic App playbook when a Sentinel incident is generated.



The playbook then sends an email notification.



\---



\# Lab Automation Workflow



```text

Security Telemetry

&#x20;      ↓

Analytics Rule

&#x20;      ↓

Alert

&#x20;      ↓

Sentinel Incident

&#x20;      ↓

Automation Rule

&#x20;      ↓

Logic App Playbook

&#x20;      ↓

Email Notification

```



This separates:



```text

Detection

&#x20;   ↓

Incident Management

&#x20;   ↓

Automation

&#x20;   ↓

Response Action

```



\---



\# Analytics Rule vs Automation Rule



These perform different functions.



\## Analytics Rule



An Analytics Rule determines:



```text

WHAT security activity should be detected?

```



Example:



```text

More than 5 failed logons

&#x20;       ↓

Generate Alert

&#x20;       ↓

Create Incident

```



\## Automation Rule



An Automation Rule determines:



```text

WHAT should happen after an alert or incident meets certain conditions?

```



Example:



```text

High Severity Incident

&#x20;       ↓

Run Playbook

```



\---



\# Automation Rule vs Playbook



These are also different components.



```text

Automation Rule

&#x20;     =

Determines when automation should happen



Playbook

&#x20;     =

Performs the automated workflow

```



Example:



```text

Incident Created

&#x20;     ↓

Automation Rule

&#x20;     ↓

Run Playbook

&#x20;     ↓

Send Email

```



\---



\# View Automation Rules



Navigate to:



```text

Microsoft Sentinel

→ Automation

```



From here you can manage:



```text

Automation Rules

Playbooks

```



Portal navigation may change over time.



\---



\# Create an Automation Rule



Navigate to:



```text

Microsoft Sentinel

→ Automation

→ Create

→ Automation rule

```



Configure:



```text

Automation rule name

Trigger

Conditions

Actions

Expiration

Order

```



\---



\# Trigger



An automation rule begins with a trigger.



Depending on the available Sentinel configuration, triggers can include events such as:



```text

When incident is created

When incident is updated

When alert is created

```



For an incident-notification workflow:



```text

When incident is created

```



is a common trigger.



\---



\# Conditions



Conditions determine whether the automation should execute.



Examples:



```text

Severity equals High



Analytics rule name contains Failed Logon



Incident title contains PowerShell



Provider equals Microsoft Defender XDR

```



Conditions help prevent unnecessary automation.



\---



\# Example



```text

Trigger:

Incident Created



Condition:

Severity = High



Action:

Run Playbook

```



Workflow:



```text

New High Severity Incident

&#x20;         ↓

Automation Rule

&#x20;         ↓

Playbook

&#x20;         ↓

Notification

```



\---



\# Multiple Conditions



More specific automation can use several conditions.



Example:



```text

Incident Created

&#x20;     ↓

Severity = High

&#x20;     ↓

Analytics Rule = Suspicious PowerShell

&#x20;     ↓

Run Playbook

```



This is more targeted than running the playbook for every incident.



\---



\# Actions



Automation Rules can perform supported actions such as:



```text

Change incident status

Change severity

Assign owner

Add tags

Run playbook

```



Available actions can change as Sentinel evolves.



\---



\# Change Incident Severity



Example:



```text

Incident Created

&#x20;     ↓

Specific Condition Matched

&#x20;     ↓

Change Severity

&#x20;     ↓

High

```



Severity changes should be based on meaningful security context.



\---



\# Assign Incident Owner



Automation can help route incidents.



Example:



```text

Incident Created

&#x20;     ↓

Automation Rule

&#x20;     ↓

Assign Owner

```



This can reduce manual triage effort.



\---



\# Add Tags



Tags can help categorise incidents.



Examples:



```text

Authentication

Endpoint

Firewall

Malware

HighPriority

Lab-Test

```



Example:



```text

Failed Logon Incident

&#x20;      ↓

Automation Rule

&#x20;      ↓

Add Tag:

Authentication

```



\---



\# Run a Playbook



A key automation action is:



```text

Run playbook

```



Example:



```text

Incident Created

&#x20;     ↓

Automation Rule

&#x20;     ↓

Run Playbook

&#x20;     ↓

Logic App

&#x20;     ↓

Send Email

```



\---



\# Playbook Permissions



A playbook may exist but still fail to run if Sentinel does not have the required permissions.



Check:



```text

Microsoft Sentinel

→ Automation

```



and the permissions associated with the playbook and resource group.



Also review:



```text

Azure RBAC

Managed Identity

Logic App Connections

```



where applicable.



\---



\# Managed Identity



Where supported, managed identity can allow automation components to authenticate without storing credentials.



Conceptually:



```text

Logic App

&#x20;   ↓

Managed Identity

&#x20;   ↓

Microsoft Entra ID

&#x20;   ↓

Azure RBAC

&#x20;   ↓

Azure Resource

```



Managed identity provides authentication.



RBAC determines what the identity is authorised to do.



\---



\# Automation Rule Order



Multiple automation rules may apply to the same incident.



Rule order determines the sequence in which applicable rules execute.



Example:



```text

Rule 1

Add Tag



Rule 2

Change Severity



Rule 3

Run Playbook

```



Review rule ordering when troubleshooting unexpected behaviour.



\---



\# Expiration



Automation rules can optionally have an expiration date.



This can be useful for:



```text

Temporary response workflows

Testing

Short-term incident handling

Temporary threat monitoring

```



Permanent operational rules should be reviewed periodically even when they do not expire.



\---



\# Lab Example - Email Notification



The lab workflow:



```text

Sentinel Detection

&#x20;      ↓

Alert Generated

&#x20;      ↓

Incident Created

&#x20;      ↓

Automation Rule Triggered

&#x20;      ↓

Logic App Playbook Executed

&#x20;      ↓

Email Sent

```



Successful email delivery confirms more than just the email connector.



It demonstrates that the automation chain reached the Logic App action.



\---



\# Testing Automation



Automation should be tested end-to-end.



```text

1\. Generate test security activity

&#x20;           ↓

2\. Confirm telemetry

&#x20;           ↓

3\. Confirm analytics rule match

&#x20;           ↓

4\. Confirm alert

&#x20;           ↓

5\. Confirm incident

&#x20;           ↓

6\. Confirm automation rule

&#x20;           ↓

7\. Confirm playbook execution

&#x20;           ↓

8\. Confirm final action

```



\---



\# Check Automation Activity



When troubleshooting an incident, review the incident's activity and automation information.



Look for:



```text

Automation rule executed

Playbook started

Playbook completed

Playbook failed

Incident modified

```



\---



\# Logic App Run History



If the playbook is triggered but the expected action does not occur:



```text

Azure Portal

→ Logic App

→ Run history

```



Open the relevant run.



Check each step.



Typical status:



```text

Succeeded

Failed

Skipped

```



\---



\# Troubleshooting - Automation Rule Does Not Run



Check:



```text

Is the automation rule enabled?

Is the correct trigger selected?

Do the conditions match?

Is the rule expired?

Is the rule associated with the expected workflow?

Was the incident actually created?

```



\---



\# Troubleshooting - Playbook Does Not Run



If the automation rule runs but the playbook does not:



Check:



```text

Playbook permissions

Azure RBAC

Resource Group permissions

Logic App state

Trigger configuration

Managed identity

Connector authentication

```



\---



\# Troubleshooting - Playbook Runs but Email Fails



If:



```text

Incident = YES

Automation = YES

Playbook = YES

Email = NO

```



investigate the Logic App.



Check:



```text

Run history

Email action

Connector authentication

Recipient

Dynamic content

Failed action message

```



This isolates the problem to the playbook/action layer rather than Sentinel detection.



\---



\# Troubleshooting Model



Use:



```text

Did the detection trigger?

&#x20;       |

&#x20;      YES

&#x20;       ↓

Was an incident created?

&#x20;       |

&#x20;      YES

&#x20;       ↓

Did automation run?

&#x20;       |

&#x20;      YES

&#x20;       ↓

Did the playbook start?

&#x20;       |

&#x20;      YES

&#x20;       ↓

Did the Logic App succeed?

&#x20;       |

&#x20;      YES

&#x20;       ↓

Did the final action occur?

```



Find the first point where the answer becomes:



```text

NO

```



and troubleshoot that component.



\---



\# Avoid Over-Automation



Not every security incident should automatically perform containment.



For example:



```text

Alert

&#x20;  ↓

Automatically disable account

```



could cause business disruption if the detection is a false positive.



A safer initial automation may be:



```text

Alert

&#x20;  ↓

Incident

&#x20;  ↓

Notify Analyst

&#x20;  ↓

Human Validation

&#x20;  ↓

Contain if required

```



\---



\# Automation Maturity



Automation can gradually progress from:



```text

Level 1

Notification

```



to:



```text

Level 2

Enrichment

```



to:



```text

Level 3

Analyst Assistance

```



to:



```text

Level 4

Automated Response

```



Higher-impact actions require stronger detection confidence and appropriate safeguards.



\---



\# Example Safe Workflow



```text

Suspicious Authentication

&#x20;       ↓

Sentinel Incident

&#x20;       ↓

Automation Rule

&#x20;       ↓

Playbook

&#x20;       ↓

Email Security Analyst

&#x20;       ↓

Analyst Investigates

&#x20;       ↓

Response Decision

```



\---



\# Cost Considerations



Automation Rules themselves should be distinguished from the Azure services they trigger.



For example:



```text

Sentinel Incident

&#x20;      ↓

Automation Rule

&#x20;      ↓

Logic App

&#x20;      ↓

Connector / Actions

```



Logic App executions and related Azure services can have consumption costs depending on the plan and configuration.



Monitor costs through:



```text

Azure Cost Management

→ Cost analysis

```



\---



\# Security Considerations



\- Apply least privilege.

\- Restrict who can modify automation rules.

\- Review playbook permissions.

\- Use managed identities where appropriate.

\- Protect connector credentials.

\- Avoid unnecessary privileged automation.

\- Test automation before production use.

\- Document automated containment actions.

\- Review failed Logic App executions.

\- Monitor changes to automation rules.



\---



\# Documentation



For each automation rule record:



```text

Rule name

Purpose

Trigger

Conditions

Actions

Playbook

Permissions

Owner

Testing procedure

Expected result

Failure procedure

Change history

```



\---



\# Validation Checklist



```text

\[ ] Automation rule enabled

\[ ] Correct trigger selected

\[ ] Conditions reviewed

\[ ] Actions configured

\[ ] Rule order reviewed

\[ ] Expiration reviewed

\[ ] Playbook selected

\[ ] Required permissions assigned

\[ ] Logic App enabled

\[ ] Connector authenticated

\[ ] Test incident generated

\[ ] Automation rule executed

\[ ] Playbook executed

\[ ] Final action succeeded

\[ ] Run history reviewed

```



\---



\# Lessons Learned



\- Analytics Rules detect security activity; Automation Rules determine what happens afterwards.

\- Automation Rules and Logic App playbooks are separate components.

\- A playbook can exist and work manually but still fail from Sentinel if permissions or trigger configuration are incorrect.

\- Logic App Run History is one of the most useful places to troubleshoot failed playbooks.

\- End-to-end testing should validate the final action, not merely the automation trigger.

\- Email notification is a useful first automation because it provides value without automatically performing disruptive containment.

\- High-impact response actions should require strong detection confidence and appropriate safeguards.

\- Automation should reduce repetitive work while retaining human judgement where investigation is required.

