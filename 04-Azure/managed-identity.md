\# Azure Managed Identities



\## Overview



Managed identities allow Azure resources to authenticate to services that support Microsoft Entra ID authentication without storing usernames, passwords, client secrets, or other credentials in application code.



Azure manages the identity and its credentials.



\---



\## Why Managed Identity?



Without managed identity, an application may require credentials such as:



```text

Application

    |

    | Client ID

    | Client Secret

    v

Azure Resource

```



This introduces the problem of securely storing and rotating secrets.



With managed identity:



```text

Azure Resource

      |

      | Microsoft Entra ID

      | Authentication

      v

Target Azure Resource

```



No password or client secret needs to be embedded in the application.



\---



\# Types of Managed Identity



Azure provides two main types:



```text

System-assigned managed identity

User-assigned managed identity

```



\---



\## System-Assigned Managed Identity



A system-assigned identity is tied directly to a particular Azure resource.



```text

Azure Resource

      |

      +── System-Assigned Identity

```



If the Azure resource is deleted, the associated managed identity is also deleted.



Typical characteristics:



\- Created for one Azure resource

\- Lifecycle tied to that resource

\- Automatically managed by Azure

\- Useful when only one resource needs the identity



\---



\## User-Assigned Managed Identity



A user-assigned identity is created as a separate Azure resource.



```text

User-Assigned Identity

        |

        +------ Resource A

        |

        +------ Resource B

        |

        +------ Resource C

```



The same identity can therefore be assigned to multiple supported resources.



Deleting one of those resources does not automatically delete the user-assigned identity.



\---



\# Managed Identity vs Service Principal



A service principal can require credentials such as:



```text

Client Secret

Certificate

```



These credentials must be securely managed.



Managed identities remove much of this credential-management requirement because Azure manages the credentials automatically.



\---



\# Enable a System-Assigned Managed Identity



For supported Azure resources:



```text

Azure Portal

→ Resource

→ Identity

→ System assigned

→ Status: On

→ Save

```



Azure then creates an identity for that resource in Microsoft Entra ID.



\---



\# Assign Permissions



Creating an identity does \*\*not\*\* automatically give it access to other Azure resources.



Permissions still need to be assigned.



Example:



```text

Managed Identity

       |

       | RBAC Role

       v

Azure Resource

```



\---



\# Azure RBAC Example



Suppose an application needs read access to an Azure resource.



Navigate to:



```text

Target Resource

→ Access control (IAM)

→ Add role assignment

```



Select the appropriate role.



Example:



```text

Reader

```



Then select:



```text

Managed Identity

```



and choose the required identity.



\---



\# Least Privilege



Do not automatically assign:



```text

Owner

```



or:



```text

Contributor

```



when a more limited role is sufficient.



Example:



```text

Requirement:

Read resource information



Better:

Reader



Instead of:

Owner

```



\---



\# Managed Identity and Automation



Managed identities are particularly useful for automation.



Example:



```text

Logic App

    |

    | Managed Identity

    v

Azure Resource

```



The Logic App can authenticate using its identity rather than storing credentials.



This can improve security for Sentinel automation and other Azure workflows.



\---



\# Managed Identity and Microsoft Sentinel



Security automation may require access to resources such as:



```text

Microsoft Sentinel

Log Analytics

Azure Resources

Microsoft Graph

Key Vault

```



Where supported, managed identities can provide secure authentication for automation components.



The required Azure or API permissions must still be assigned.



\---



\# Managed Identity and Logic Apps



A Logic App can have a system-assigned identity.



Navigate to:



```text

Logic App

→ Identity

→ System assigned

→ On

```



After enabling it, appropriate permissions can be assigned to the identity.



Architecture:



```text

Sentinel Incident

      |

      v

Automation Rule

      |

      v

Logic App

      |

      | Managed Identity

      v

Azure Resource

```



\---



\# Check Managed Identity in Azure



Navigate to:



```text

Azure Resource

→ Identity

```



Check:



```text

Status

Object (Principal) ID

```



Do not confuse:



```text

Object / Principal ID

```



with:



```text

Subscription ID

Tenant ID

Application ID

```



They represent different Azure/Entra concepts.



\---



\# Troubleshooting



\## Identity Exists but Access Fails



Check:



```text

1\. Is the managed identity enabled?

2\. Is the correct identity being used?

3\. Does the identity have the required role?

4\. Is the role assigned at the correct scope?

5\. Does the target service support managed identity?

6\. Has enough time passed for the permission change to propagate?

```



\---



\## Check RBAC



Navigate to:



```text

Target Resource

→ Access control (IAM)

→ Role assignments

```



Search for the managed identity.



Verify:



```text

Role

Scope

Identity

```



\---



\# Understanding Scope



RBAC can be assigned at different levels:



```text

Management Group

       ↓

Subscription

       ↓

Resource Group

       ↓

Resource

```



Permissions assigned higher in the hierarchy can be inherited by resources underneath that scope.



Use the smallest practical scope.



\---



\# Security Considerations



\- Prefer managed identities over stored credentials where supported.

\- Apply least privilege.

\- Avoid unnecessary Owner or Contributor assignments.

\- Regularly review role assignments.

\- Remove unused user-assigned identities.

\- Monitor privileged role changes.

\- Do not expose identity information unnecessarily.

\- Never store Azure secrets in GitHub.

\- Document automation permissions.



\---



\# Example Security Design



Instead of:



```text

Logic App

   |

Username + Password

   |

   v

Azure Resource

```



Prefer:



```text

Logic App

   |

Managed Identity

   |

Microsoft Entra ID

   |

RBAC

   |

   v

Azure Resource

```



This reduces dependency on manually managed credentials.



\---



\# Validation Checklist



```text

\[ ] Managed identity enabled

\[ ] Correct identity selected

\[ ] Required RBAC role assigned

\[ ] Correct scope selected

\[ ] Target service supports managed identity

\[ ] Authentication tested

\[ ] Unnecessary permissions removed

```



\---



\## Lessons Learned



\- Managed identity provides authentication; RBAC provides authorisation.

\- Enabling a managed identity does not automatically grant it access to other resources.

\- System-assigned identities are tied to the lifecycle of their resource.

\- User-assigned identities can be shared by multiple supported resources.

\- Least privilege should be applied when assigning roles.

\- Managed identities are preferable to storing secrets in scripts or automation workflows where supported.

\- Logic Apps and security automation can benefit from managed identities by reducing credential-management risk.

