\# Microsoft Sentinel Logic App Playbooks



\## Overview



Microsoft Sentinel playbooks use Azure Logic Apps to automate security operations and incident-response workflows.



A playbook can be triggered by Microsoft Sentinel and perform actions such as:



\- Send email notifications

\- Enrich incidents

\- Add incident comments

\- Update incident properties

\- Notify security teams

\- Integrate with external systems

\- Perform approved response actions



In my lab, a Logic App playbook is triggered from a Microsoft Sentinel Automation Rule and sends an email notification when the configured incident conditions are met.



\---



\# Lab Workflow



```text

Security Event

&#x20;     ↓

Log Analytics

&#x20;     ↓

Sentinel Analytics Rule

&#x20;     ↓

Alert

&#x20;     ↓

Incident

&#x20;     ↓

Automation Rule

&#x20;     ↓

Logic App Playbook

&#x20;     ↓

Email Notification

```



\---



\# Components



The automation chain contains several separate components:



```text

Analytics Rule

&#x20;     |

&#x20;     | Detects activity

&#x20;     v

Incident

&#x20;     |

&#x20;     | Security case

&#x20;     v

Automation Rule

&#x20;     |

&#x20;     | Decides when to automate

&#x20;     v

Playbook

&#x20;     |

&#x20;     | Logic App workflow

&#x20;     v

Action

&#x20;     |

&#x20;     v

Email

```



Understanding these boundaries makes troubleshooting much easier.



\---



\# What Is a Playbook?



A Sentinel playbook is an Azure Logic App designed to automate security operations.



Conceptually:



```text

Trigger

&#x20;  ↓

Actions

&#x20;  ↓

Result

```



Example:



```text

Sentinel Incident Trigger

&#x20;       ↓

Get Incident Information

&#x20;       ↓

Construct Notification

&#x20;       ↓

Send Email

```



\---



\# Create a Playbook



From Microsoft Sentinel:



```text

Microsoft Sentinel

→ Automation

→ Create

→ Playbook

```



Depending on the portal experience, this may redirect to Azure Logic Apps.



Provide information such as:



```text

Subscription

Resource Group

Logic App name

Region

```



\---



\# Naming



Use descriptive names.



Examples:



```text

pb-sentinel-email-notification

pb-high-severity-notification

pb-failed-logon-notification

```



A consistent naming convention makes automation easier to manage.



\---



\# Sentinel Trigger



The playbook needs an appropriate Microsoft Sentinel trigger.



Common Sentinel-related triggers can include:



```text

Microsoft Sentinel incident

Microsoft Sentinel alert

Microsoft Sentinel entity

```



For an incident automation workflow, use the appropriate incident trigger.



\---



\# Automation Rule



The playbook can then be called by an Automation Rule.



Example:



```text

Trigger:

Incident Created



Condition:

Analytics Rule Name = Failed Logon Detection



Action:

Run Playbook

```



\---



\# Email Notification Workflow



A simple notification playbook can look like:



```text

Microsoft Sentinel Incident

&#x20;         ↓

Incident Details

&#x20;         ↓

Send Email

```



The email can contain dynamic information from the incident.



\---



\# Useful Email Information



Useful notification fields can include:



```text

Incident title

Severity

Incident number

Creation time

Description

Affected entities

Analytics rule

Incident URL

```



Only include information appropriate for the recipient.



\---



\# Example Email Subject



```text

Microsoft Sentinel Alert - \[Incident Title]

```



Dynamic content can be used to populate the actual incident title.



\---



\# Example Email Structure



```text

A new Microsoft Sentinel security incident has been generated.



Incident:

<Incident Title>



Severity:

<Severity>



Created:

<Created Time>



Incident Number:

<Incident Number>



Please review the incident in Microsoft Sentinel.

```



Avoid including passwords, tokens, secrets, or unnecessary sensitive data in notifications.



\---



\# Dynamic Content



Logic Apps can pass information from the Sentinel trigger into later actions.



Example:



```text

Sentinel Incident

&#x20;     |

&#x20;     +--> Title

&#x20;     |

&#x20;     +--> Severity

&#x20;     |

&#x20;     +--> Description

&#x20;     |

&#x20;     +--> Incident Number

&#x20;     |

&#x20;     +--> Incident URL

```



These values can then be inserted into the email action.



\---



\# Email Connector



Depending on the environment, the email action may use a supported connector such as:



```text

Microsoft 365 Outlook

```



The connection must be authenticated and authorised.



\---



\# Connector Authentication



If the email action fails, check:



```text

Connection exists

Authentication is valid

Account has permission

Connector has not expired

Recipient is valid

```



\---



\# Managed Identity



Managed identity can be used for supported Azure actions to reduce reliance on stored credentials.



Conceptually:



```text

Logic App

&#x20;   ↓

Managed Identity

&#x20;   ↓

Microsoft Entra ID

&#x20;   ↓

RBAC

&#x20;   ↓

Azure Resource

```



Not every connector uses managed identity in the same way.



Check the authentication methods supported by the specific Logic App connector.



\---



\# Sentinel Permissions



The playbook may require appropriate permissions to interact with Sentinel.



Check:



```text

Resource Group

→ Access control (IAM)

```



Also review:



```text

Logic App identity

Sentinel permissions

Automation permissions

Connector permissions

```



Use least privilege.



\---



\# Test the Complete Workflow



Do not only test the email action.



Test:



```text

Generate Security Event

&#x20;       ↓

Analytics Rule Matches

&#x20;       ↓

Alert Generated

&#x20;       ↓

Incident Created

&#x20;       ↓

Automation Rule Runs

&#x20;       ↓

Playbook Starts

&#x20;       ↓

Logic App Executes

&#x20;       ↓

Email Received

```



This proves the entire workflow.



\---



\# Logic App Run History



Run History is one of the most important troubleshooting tools.



Navigate to:



```text

Azure Portal

→ Logic App

→ Run history

```



You should see executions and their status.



Examples:



```text

Succeeded

Failed

Cancelled

Running

```



\---



\# Inspect a Run



Open the relevant execution.



The workflow will show individual actions:



```text

Sentinel Trigger        ✓

&#x20;       ↓

Get Incident            ✓

&#x20;       ↓

Send Email              ✓

```



If an action fails:



```text

Sentinel Trigger        ✓

&#x20;       ↓

Get Incident            ✓

&#x20;       ↓

Send Email              X

```



you immediately know the problem is occurring at the email/action stage.



\---



\# Successful Run



A successful run should show:



```text

Trigger = Succeeded

Actions = Succeeded

Overall Run = Succeeded

```



Then verify the final result.



For example:



```text

Email received

```



A successful Logic App status alone should not replace verification of the expected outcome.



\---



\# Troubleshooting - No Logic App Run



If no execution appears in Run History, check:



```text

Was an incident created?

Did the Automation Rule execute?

Did the conditions match?

Is the Automation Rule enabled?

Is the correct playbook selected?

Does Sentinel have permission to run it?

Is the Logic App enabled?

```



\---



\# Troubleshooting - Trigger Works but Action Fails



If the Logic App starts but an action fails:



```text

Open Run History

&#x20;     ↓

Open Failed Run

&#x20;     ↓

Locate Failed Step

&#x20;     ↓

Open Inputs / Outputs

&#x20;     ↓

Read Error

```



Investigate that action rather than rebuilding the entire workflow.



\---



\# Troubleshooting - Email Not Received



Check:



```text

Did the Logic App run?

Did Send Email succeed?

Was the correct recipient used?

Did the email connector authenticate?

Was the message delivered to Junk/Spam?

Was the mailbox able to receive mail?

```



The troubleshooting path should be:



```text

Sentinel

&#x20;  ↓

Automation

&#x20;  ↓

Logic App

&#x20;  ↓

Email Action

&#x20;  ↓

Mail Delivery

```



\---



\# Troubleshooting - Playbook Cannot Be Selected



Possible causes include:



```text

Incorrect trigger

Insufficient permissions

Different subscription/resource configuration

Unsupported Logic App configuration

Playbook not available to Sentinel

```



Review the playbook and Sentinel permissions.



\---



\# Troubleshooting - Permission Failure



Check:



```text

Logic App identity

RBAC assignments

Sentinel permissions

Resource Group scope

Connector authentication

```



Remember:



```text

Authentication

&#x20;     ≠

Authorisation

```



An identity may successfully authenticate but still lack permission to perform an action.



\---



\# Safe Automation



Notification is a good starting point for security automation.



Example:



```text

High Severity Incident

&#x20;      ↓

Send Notification

&#x20;      ↓

Analyst Investigates

&#x20;      ↓

Human Decision

&#x20;      ↓

Containment

```



This reduces the risk of automatically disrupting legitimate business activity.



\---



\# Higher-Risk Automation



Actions such as:



```text

Disable user

Isolate endpoint

Block IP

Delete email

Revoke sessions

```



can have significant operational impact.



They should only be automated when:



```text

Detection confidence is high

Permissions are tightly controlled

Actions are tested

Rollback is understood

Business impact is considered

```



\---



\# Playbook Documentation



For each playbook document:



```text

Playbook name

Purpose

Trigger

Automation Rule

Conditions

Actions

Connections

Identity

RBAC

Expected result

Testing procedure

Troubleshooting procedure

Owner

Change history

```



\---



\# Security Considerations



\- Apply least privilege.

\- Protect Logic App connections.

\- Review connector permissions.

\- Use managed identities where supported.

\- Never hard-code credentials.

\- Never commit Logic App secrets to GitHub.

\- Review automation before enabling high-impact actions.

\- Monitor failed runs.

\- Document changes.

\- Restrict who can modify playbooks.



\---



\# Cost Considerations



Azure Logic Apps can incur charges depending on:



```text

Logic App plan

Number of executions

Number of actions

Connectors used

Other Azure services called

```



A workflow that runs for every low-value incident may create unnecessary executions.



Use conditions to trigger automation only where useful.



\---



\# Lab Validation



The lab workflow is considered successfully validated when:



```text

\[✓] Security event generated

\[✓] Sentinel analytics rule triggered

\[✓] Alert generated

\[✓] Incident created

\[✓] Automation rule executed

\[✓] Logic App playbook started

\[✓] Logic App completed successfully

\[✓] Email notification received

```



\---



\# Quick Troubleshooting Flow



```text

EMAIL NOT RECEIVED

&#x20;      |

&#x20;      v

Was Incident Created?

&#x20;      |

&#x20;     YES

&#x20;      v

Did Automation Rule Run?

&#x20;      |

&#x20;     YES

&#x20;      v

Did Logic App Run?

&#x20;      |

&#x20;     YES

&#x20;      v

Did Email Action Succeed?

&#x20;      |

&#x20;   +--+--+

&#x20;   |     |

&#x20;  YES    NO

&#x20;   |     |

&#x20;   v     v

Check   Inspect

Mail    Failed Step

Delivery in Run History

```



\---



\# Lessons Learned



\- Sentinel playbooks are implemented using Azure Logic Apps.

\- Analytics Rules, Automation Rules, and playbooks perform different functions.

\- Run History should be checked early when troubleshooting a playbook.

\- A successful trigger does not prove every Logic App action succeeded.

\- The final outcome, such as email delivery, should also be verified.

\- Permissions are a common cause of automation failures.

\- Notification workflows provide useful automation without immediately introducing disruptive response actions.

\- High-impact containment automation should only be introduced after detection quality and permissions are well understood.

\- Successful end-to-end testing demonstrates that detection, incident creation, automation, and notification are working together.

