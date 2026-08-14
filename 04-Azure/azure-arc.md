\# Azure Arc-Enabled Servers



\## Overview



Azure Arc extends Azure management and security capabilities to servers running outside Azure.



It allows physical servers, virtual machines, and servers hosted on platforms such as VMware to be represented and managed as Azure resources.



In my lab, Azure Arc is used to connect Windows Server and Red Hat Enterprise Linux systems running in my on-premises VMware environment to Azure.



\---



\## Purpose



Azure Arc can be used to:



\- Connect on-premises servers to Azure

\- Manage hybrid infrastructure from Azure

\- Deploy Azure extensions

\- Apply Azure policies

\- Support Azure Monitor Agent deployment

\- Integrate hybrid servers with Log Analytics

\- Support security monitoring

\- Provide inventory and resource visibility

\- Enable hybrid security and governance capabilities



\---



\## Lab Architecture



```text

VMware ESXi / vSphere

        |

        +-----------------------+

        |                       |

 Windows Servers          RHEL Server

        |                       |

        +------- Azure Arc -----+

                    |

                    v

               Microsoft Azure

                    |

          +---------+---------+

          |                   |

   Azure Monitor Agent    Azure Services

          |

          v

   Log Analytics Workspace

          |

          v

    Microsoft Sentinel

```



\---



\## Azure Arc Components



The main components involved include:



```text

Azure Connected Machine Agent

Azure Arc-enabled Servers

Azure Resource Manager

Azure Monitor Agent

Data Collection Rules

Log Analytics Workspace

Microsoft Sentinel

```



\---



\## Azure Connected Machine Agent



The Azure Connected Machine Agent is installed on the server that will be connected to Azure Arc.



The agent allows Azure to recognise and manage the server as an Azure resource.



\---



\## Check Azure Arc Services on Windows



PowerShell:



```powershell

Get-Service himds

```



Check Guest Configuration:



```powershell

Get-Service GCArcService

```



Search for Azure-related services:



```powershell

Get-Service |

Where-Object {$\_.DisplayName -like "\*Azure\*"}

```



\---



\## Check Agent Status on Windows



```cmd

azcmagent show

```



This displays information such as:



```text

Connection status

Azure subscription

Resource group

Tenant

Azure region

Agent version

Resource name

```



\---



\## Check Connectivity



```cmd

azcmagent check

```



This performs connectivity checks against the Azure endpoints required by the Connected Machine Agent.



\---



\## Check Agent Version



```cmd

azcmagent version

```



\---



\## Azure Arc on Linux



Check the Connected Machine Agent:



```bash

azcmagent show

```



Check connectivity:



```bash

azcmagent check

```



Check version:



```bash

azcmagent version

```



\---



\## Check Linux Agent Service



```bash

systemctl status himdsd

```



Check Guest Configuration:



```bash

systemctl status gcad

```



Service names can vary depending on agent version and installed components.



\---



\## View Azure Arc Resource



In the Azure portal:



```text

Azure Arc

    ↓

Machines

```



The onboarded server should appear as an Azure Arc-enabled machine.



\---



\## Important Information to Verify



Check:



```text

Status

Resource Group

Subscription

Location

Operating System

Agent Version

Last Connected Time

```



A healthy Arc-enabled server should normally show:



```text

Connected

```



\---



\## Extensions



Azure Arc can deploy extensions to connected machines.



Examples include:



```text

Azure Monitor Agent

Microsoft Defender extensions

Guest Configuration

Dependency agents

```



View extensions in:



```text

Azure Arc

→ Machines

→ <Server>

→ Extensions

```



\---



\## Azure Monitor Agent



Azure Arc can be used to deploy the Azure Monitor Agent to hybrid servers.



The architecture becomes:



```text

On-Premises Server

        ↓

Azure Arc

        ↓

Azure Monitor Agent

        ↓

Data Collection Rule

        ↓

Log Analytics Workspace

```



This allows logs from hybrid systems to be collected and analysed in Azure.



\---



\## Azure Arc and Syslog



For Linux Syslog collection:



```text

Network Device

      ↓

   Syslog

      ↓

RHEL Syslog Collector

      ↓

Azure Arc

      ↓

Azure Monitor Agent

      ↓

Data Collection Rule

      ↓

Log Analytics Workspace

      ↓

Microsoft Sentinel

```



Azure Arc provides the Azure management connection for the RHEL server, while Azure Monitor Agent performs the actual telemetry collection.



\---



\## Important Distinction



Azure Arc itself does not automatically send all server logs to Microsoft Sentinel.



Think of the components separately:



```text

Azure Arc

    =

Connects and manages the hybrid server



Azure Monitor Agent

    =

Collects configured telemetry



Data Collection Rule

    =

Defines what telemetry should be collected and where it should go



Log Analytics

    =

Stores and makes the data queryable



Microsoft Sentinel

    =

Provides SIEM detection, investigation and response

```



\---



\## Troubleshooting



\### Server Shows Disconnected



Check:



```cmd

azcmagent show

```



Then:



```cmd

azcmagent check

```



On Linux:



```bash

systemctl status himdsd

```



On Windows:



```powershell

Get-Service himds

```



Also check:



\- Internet connectivity

\- DNS resolution

\- Proxy configuration

\- Firewall rules

\- Required Azure endpoints



\---



\## Check DNS



Windows:



```powershell

Resolve-DnsName management.azure.com

```



Linux:



```bash

nslookup management.azure.com

```



or:



```bash

dig management.azure.com

```



\---



\## Check HTTPS Connectivity



Azure Arc primarily requires outbound HTTPS connectivity.



Windows:



```powershell

Test-NetConnection management.azure.com -Port 443

```



Linux:



```bash

curl -I https://management.azure.com

```



\---



\## Agent Logs



When troubleshooting, review Azure Connected Machine Agent logs.



\### Windows



Common location:



```text

C:\\ProgramData\\AzureConnectedMachineAgent\\Log\\

```



\### Linux



Common location:



```text

/var/opt/azcmagent/log/

```



\---



\## Security Considerations



\- Use least privilege when assigning Azure roles.

\- Protect Azure onboarding credentials and scripts.

\- Never upload secrets, tokens, tenant secrets or credentials to GitHub.

\- Regularly update the Connected Machine Agent.

\- Monitor disconnected Arc machines.

\- Review installed extensions.

\- Apply appropriate Azure RBAC.

\- Monitor configuration changes.

\- Remove obsolete Arc resources when systems are decommissioned.



\---



\## Validation



A basic validation sequence:



\### Windows



```cmd

azcmagent show

```



```cmd

azcmagent check

```



```powershell

Get-Service himds

```



\### Linux



```bash

azcmagent show

```



```bash

azcmagent check

```



```bash

systemctl status himdsd

```



Then confirm in Azure:



```text

Azure Arc

→ Machines

→ Status: Connected

```



\---



\## Useful Troubleshooting Workflow



```text

Server

  ↓

Network Connectivity

  ↓

DNS

  ↓

HTTPS 443

  ↓

Connected Machine Agent

  ↓

Azure Arc Status

  ↓

Extensions

  ↓

Azure Monitor Agent

  ↓

Data Collection Rule

  ↓

Log Analytics

```



This helps isolate where a hybrid monitoring problem is occurring.



\---



\## Lessons Learned



\- Azure Arc and Azure Monitor Agent perform different functions.

\- A server showing as Connected in Azure Arc does not automatically mean its logs are being collected.

\- `azcmagent show` is one of the first commands to use when checking Arc status.

\- `azcmagent check` is useful for diagnosing Azure connectivity problems.

\- Azure Monitor Agent and a correctly associated Data Collection Rule are required for configured telemetry collection.

\- DNS and outbound HTTPS connectivity should be checked when an Arc server becomes disconnected.

\- Agent health should be verified before troubleshooting Microsoft Sentinel.

\- Troubleshooting should follow the telemetry path from the source system through Arc, AMA, DCR and Log Analytics rather than starting at Sentinel.

