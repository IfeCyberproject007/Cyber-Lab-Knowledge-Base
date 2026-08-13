\# Azure Resource Groups



\## Overview



An Azure Resource Group is a logical container used to organise and manage related Azure resources.



Resources that belong to the same solution, project, environment, or lifecycle can be grouped together to simplify administration, RBAC, monitoring, automation, and cost management.



\---



\## Azure Resource Hierarchy



A simplified Azure hierarchy is:



```text

Microsoft Entra Tenant

&#x20;       |

&#x20;       v

Management Groups

&#x20;       |

&#x20;       v

Subscriptions

&#x20;       |

&#x20;       v

Resource Groups

&#x20;       |

&#x20;       v

Resources

```



Examples of resources include:



```text

Virtual Machines

Azure Arc-enabled Servers

Log Analytics Workspaces

Data Collection Rules

Logic Apps

Storage Accounts

Network Resources

```



\---



\## Purpose of Resource Groups



Resource Groups help with:



\- Resource organisation

\- Access control

\- Cost management

\- Automation

\- Deployment

\- Monitoring

\- Governance

\- Lifecycle management



\---



\## Example Lab Structure



A security lab might contain:



```text

Azure Subscription

&#x20;       |

&#x20;       v

Cyber-Lab Resource Group

&#x20;       |

&#x20;       +── Log Analytics Workspace

&#x20;       |

&#x20;       +── Data Collection Rules

&#x20;       |

&#x20;       +── Azure Arc Resources

&#x20;       |

&#x20;       +── Logic Apps

&#x20;       |

&#x20;       +── Monitoring Resources

```



Not every resource involved in a solution must be located in the same Resource Group.



\---



\# View Resource Groups



Azure Portal:



```text

Azure Portal

→ Resource groups

```



\---



\# Create a Resource Group



Azure Portal:



```text

Resource groups

→ Create

```



Provide:



```text

Subscription

Resource Group Name

Region

```



Use descriptive naming.



Example:



```text

rg-cyber-lab

```



\---



\# Azure CLI



List Resource Groups:



```bash

az group list

```



Display as a table:



```bash

az group list --output table

```



\---



\## Create a Resource Group



```bash

az group create \\

\--name rg-cyber-lab \\

\--location uksouth

```



\---



\## Show a Resource Group



```bash

az group show \\

\--name rg-cyber-lab

```



\---



\## List Resources in a Resource Group



```bash

az resource list \\

\--resource-group rg-cyber-lab \\

\--output table

```



\---



\# Azure PowerShell



List Resource Groups:



```powershell

Get-AzResourceGroup

```



\---



\## Find a Specific Resource Group



```powershell

Get-AzResourceGroup -Name "rg-cyber-lab"

```



\---



\## Create a Resource Group



```powershell

New-AzResourceGroup `

\-Name "rg-cyber-lab" `

\-Location "UK South"

```



\---



\## List Resources



```powershell

Get-AzResource `

\-ResourceGroupName "rg-cyber-lab"

```



\---



\# Resource Group and RBAC



Azure Role-Based Access Control can be assigned at Resource Group level.



Example:



```text

Subscription

&#x20;    |

&#x20;    v

Resource Group

&#x20;    |

&#x20;    +── User A = Reader

&#x20;    |

&#x20;    +── User B = Contributor

```



The assigned permissions can apply to resources within that Resource Group.



\---



\## Check IAM



Navigate to:



```text

Resource Group

→ Access control (IAM)

```



From here you can:



```text

View role assignments

Add role assignments

Check access

Review inherited permissions

```



\---



\# Common Azure Roles



Examples include:



| Role | Purpose |

|---|---|

| Reader | View resources |

| Contributor | Manage resources but not RBAC |

| Owner | Full management including access control |

| User Access Administrator | Manage user access |

| Log Analytics Reader | View Log Analytics data |

| Log Analytics Contributor | Manage Log Analytics resources |



Security-specific Azure services can have additional roles.



\---



\# Understanding RBAC Scope



Azure permissions can be assigned at:



```text

Management Group

&#x20;       ↓

Subscription

&#x20;       ↓

Resource Group

&#x20;       ↓

Individual Resource

```



Permissions can be inherited downward.



For example:



```text

Contributor at Subscription

```



can provide Contributor permissions across Resource Groups underneath that subscription, subject to Azure RBAC rules and any applicable conditions.



\---



\# Check Your Access



Navigate to:



```text

Resource Group

→ Access control (IAM)

→ Check access

```



This can help determine which roles you have and where they were inherited from.



\---



\# Resource Locks



Azure Resource Locks can help prevent accidental modification or deletion.



Two common lock types are:



```text

ReadOnly

CanNotDelete

```



\---



\## Create a Lock



Navigate to:



```text

Resource Group

→ Locks

→ Add

```



A `CanNotDelete` lock can be useful for important lab resources that should not be accidentally removed.



\---



\# Tags



Tags can help organise Azure resources.



Example:



```text

Environment = Lab

Purpose     = Security

Owner       = CyberLab

```



Tags can help with:



\- Organisation

\- Reporting

\- Cost analysis

\- Automation

\- Governance



Avoid putting sensitive information in tags.



\---



\# Cost Management



Resource Groups can also help with cost analysis.



Navigate to:



```text

Cost Management

→ Cost analysis

```



Filter or group costs by:



```text

Resource Group

Resource

Service

```



This can help identify which parts of a lab are generating Azure charges.



\---



\# Resource Group Design



Useful naming conventions can include:



```text

rg-<project>-<environment>

```



Examples:



```text

rg-cyber-lab

rg-sentinel-lab

rg-monitoring-lab

```



Consistency is more important than using one particular naming standard.



\---



\# Important Consideration



A Resource Group is primarily a management boundary.



It is not automatically a:



```text

Network boundary

Security boundary

Identity boundary

```



Network segmentation and access control require their own appropriate Azure controls.



\---



\# Deleting a Resource Group



Deleting a Resource Group can delete the resources contained within it.



Therefore:



```text

Delete Resource Group

&#x20;       ↓

Potential deletion of all contained resources

```



Always verify its contents before deletion.



List resources first:



```bash

az resource list \\

\--resource-group rg-cyber-lab \\

\--output table

```



\---



\# Security Considerations



\- Apply least privilege.

\- Avoid excessive Owner assignments.

\- Review inherited permissions.

\- Use descriptive Resource Group names.

\- Consider locks for important resources.

\- Review unused resources.

\- Monitor RBAC changes.

\- Use tags where useful.

\- Review costs regularly.

\- Never store credentials in resource names or tags.



\---



\# Troubleshooting Access



If you cannot modify a resource:



```text

1\. Check the Resource Group

2\. Open Access control (IAM)

3\. Check your access

4\. Review role assignments

5\. Check assignment scope

6\. Check inherited roles

7\. Check whether a resource lock exists

8\. Check whether PIM activation is required

```



Having access to the Azure portal does not automatically mean you have permission to modify every resource.



\---



\# Validation Checklist



```text

\[ ] Correct subscription selected

\[ ] Correct Resource Group identified

\[ ] Resources organised appropriately

\[ ] RBAC reviewed

\[ ] Unnecessary privileged roles removed

\[ ] Resource locks reviewed

\[ ] Tags reviewed

\[ ] Costs reviewed

\[ ] Unused resources identified

```



\---



\## Lessons Learned



\- Resource Groups make Azure environments easier to organise and administer.

\- RBAC assigned at Resource Group level can be inherited by resources underneath it.

\- Resource Groups are management containers, not network security boundaries.

\- `Access control (IAM)` is important when troubleshooting Azure permissions.

\- Resource locks can help protect important resources from accidental deletion.

\- Deleting a Resource Group can remove multiple resources at once.

\- Organising lab resources logically makes troubleshooting, security management and cost analysis considerably easier.

