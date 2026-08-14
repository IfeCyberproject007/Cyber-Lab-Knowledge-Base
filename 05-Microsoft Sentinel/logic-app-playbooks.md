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

      ↓

Log Analytics

      ↓

Sentinel Analytics Rule

      ↓

Alert

      ↓

Incident

      ↓

Automation Rule

      ↓

Logic App Playbook

      ↓

Email Notification

```



\---



\# Components



The automation chain contains several separate components:



```text

Analytics Rule

      |

      | Detects activity

      v

Incident

      |

      | Security case

      v

Automation Rule

      |

      | Decides when to automate

      v

Playbook

      |

      | Logic App workflow

      v

Action

      |

      v

Email

```



Understanding these boundaries makes troubleshooting much easier.



\---



\# What Is a Playbook?



A Sentinel playbook is an Azure Logic App designed to automate security operations.



Conceptually:



```text

Trigger

   ↓

Actions

   ↓

Result

```



Example:



```text

Sentinel Incident Trigger

        ↓

Get Incident Information

        ↓

Construct Notification

        ↓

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

          ↓

Incident Details

          ↓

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

      |

      +--> Title

      |

      +--> Severity

      |

      +--> Description

      |

      +--> Incident Number

      |

      +--> Incident URL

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

    ↓

Managed Identity

    ↓

Microsoft Entra ID

    ↓

RBAC

    ↓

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

        ↓

Analytics Rule Matches

        ↓

Alert Generated

        ↓

Incident Created

        ↓

Automation Rule Runs

        ↓

Playbook Starts

        ↓

Logic App Executes

        ↓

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

        ↓

Get Incident            ✓

        ↓

Send Email              ✓

```



If an action fails:



```text

Sentinel Trigger        ✓

        ↓

Get Incident            ✓

        ↓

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

      ↓

Open Failed Run

      ↓

Locate Failed Step

      ↓

Open Inputs / Outputs

      ↓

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

   ↓

Automation

   ↓

Logic App

   ↓

Email Action

   ↓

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

      ≠

Authorisation

```



An identity may successfully authenticate but still lack permission to perform an action.



\---



\# Safe Automation



Notification is a good starting point for security automation.



Example:



```text

High Severity Incident

       ↓

Send Notification

       ↓

Analyst Investigates

       ↓

Human Decision

       ↓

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

       |

       v

Was Incident Created?

       |

      YES

       v

Did Automation Rule Run?

       |

      YES

       v

Did Logic App Run?

       |

      YES

       v

Did Email Action Succeed?

       |

    +--+--+

    |     |

   YES    NO

    |     |

    v     v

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

