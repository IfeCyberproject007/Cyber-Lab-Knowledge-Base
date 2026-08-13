\# Active Directory Users and Groups



\## Overview



Active Directory users and groups provide centralised identity and access management within a Windows domain.



User accounts represent individuals or service identities, while security groups allow permissions and access to resources to be managed efficiently.



\---



\## Purpose



Active Directory users and groups are used to:



\- Manage user identities

\- Control access to resources

\- Assign permissions

\- Apply least privilege

\- Manage administrative access

\- Simplify access management

\- Support role-based access control

\- Audit account and group changes



\---



\## List Active Directory Users



```powershell

Get-ADUser -Filter \*

```



Display selected properties:



```powershell

Get-ADUser -Filter \* |

Select-Object Name, SamAccountName, Enabled

```



\---



\## Find a Specific User



```powershell

Get-ADUser -Identity username

```



Display detailed information:



```powershell

Get-ADUser -Identity username -Properties \*

```



\---



\## Search for a User



```powershell

Get-ADUser -Filter "Name -like '\*John\*'"

```



\---



\## Create a User



Example:



```powershell

New-ADUser `

\-Name "Test User" `

\-GivenName "Test" `

\-Surname "User" `

\-SamAccountName "test.user" `

\-UserPrincipalName "test.user@yourdomain.local" `

\-Enabled $true

```



In production, follow the organisation's approved account creation and password-management process.



\---



\## Check Whether an Account Is Enabled



```powershell

Get-ADUser -Identity username |

Select-Object Name, Enabled

```



\---



\## Disable an Account



```powershell

Disable-ADAccount -Identity username

```



\---



\## Enable an Account



```powershell

Enable-ADAccount -Identity username

```



\---



\## Check Locked Accounts



```powershell

Search-ADAccount -LockedOut

```



\---



\## Unlock an Account



```powershell

Unlock-ADAccount -Identity username

```



\---



\## Check Password Information



```powershell

Get-ADUser -Identity username -Properties PasswordLastSet |

Select-Object Name, PasswordLastSet

```



Check password expiry information:



```powershell

Get-ADUser -Identity username -Properties PasswordExpired, PasswordNeverExpires |

Select-Object Name, PasswordExpired, PasswordNeverExpires

```



\---



\## List Active Directory Groups



```powershell

Get-ADGroup -Filter \*

```



\---



\## Find a Specific Group



```powershell

Get-ADGroup -Identity "Security Group Name"

```



\---



\## Check Group Membership



```powershell

Get-ADGroupMember -Identity "Security Group Name"

```



Example:



```powershell

Get-ADGroupMember -Identity "Domain Admins"

```



\---



\## Check Which Groups a User Belongs To



```powershell

Get-ADPrincipalGroupMembership username |

Select-Object Name

```



\---



\## Add User to a Group



```powershell

Add-ADGroupMember `

\-Identity "Security Group Name" `

\-Members username

```



\---



\## Remove User from a Group



```powershell

Remove-ADGroupMember `

\-Identity "Security Group Name" `

\-Members username

```



PowerShell asks for confirmation before removing the member.



\---



\## Create a Security Group



```powershell

New-ADGroup `

\-Name "Security-Team" `

\-GroupScope Global `

\-GroupCategory Security

```



\---



\## Check Privileged Groups



Some important groups to monitor include:



```text

Domain Admins

Enterprise Admins

Schema Admins

Administrators

Account Operators

Server Operators

Backup Operators

```



Membership of privileged groups should be tightly controlled.



\---



\## Useful Security Event IDs



| Event ID | Description |

|---|---|

| 4720 | User account created |

| 4722 | User account enabled |

| 4723 | Password change attempted |

| 4724 | Password reset attempted |

| 4725 | User account disabled |

| 4726 | User account deleted |

| 4728 | Member added to global security group |

| 4729 | Member removed from global security group |

| 4732 | Member added to local security group |

| 4733 | Member removed from local security group |

| 4740 | User account locked out |

| 4756 | Member added to universal security group |



These events can be forwarded to a SIEM such as Microsoft Sentinel for monitoring and investigation.



\---



\## Investigating Account Lockouts



Check locked accounts:



```powershell

Search-ADAccount -LockedOut

```



Check the Domain Controller Security log for:



```text

Event ID 4740

```



This event can help identify:



\- The affected account

\- The Domain Controller

\- The computer associated with the lockout



Repeated lockouts may be caused by:



\- Incorrect saved credentials

\- Scheduled tasks

\- Services using old passwords

\- Mapped drives

\- Mobile devices

\- Repeated authentication attempts

\- Potential malicious activity



\---



\## Security Best Practices



\- Apply least privilege.

\- Avoid using Domain Admin accounts for normal daily activity.

\- Use separate administrative accounts where appropriate.

\- Regularly review privileged group membership.

\- Disable unused accounts.

\- Investigate unexpected account lockouts.

\- Monitor account creation and deletion.

\- Monitor changes to privileged groups.

\- Review stale accounts.

\- Protect service accounts.

\- Never store passwords in scripts or GitHub repositories.



\---



\## Validation



Check a user:



```powershell

Get-ADUser -Identity username

```



Check account status:



```powershell

Get-ADUser -Identity username |

Select-Object Name, Enabled

```



Check group membership:



```powershell

Get-ADPrincipalGroupMembership username |

Select-Object Name

```



Check locked accounts:



```powershell

Search-ADAccount -LockedOut

```



\---



\## Troubleshooting



\### User Cannot Log In



Check whether the account is enabled:



```powershell

Get-ADUser -Identity username |

Select-Object Enabled

```



Check whether it is locked:



```powershell

Search-ADAccount -LockedOut

```



Check Domain Controller connectivity:



```cmd

nltest /dsgetdc:yourdomain.local

```



Check DNS:



```cmd

nslookup yourdomain.local

```



\---



\### User Cannot Access a Resource



Check group membership:



```powershell

Get-ADPrincipalGroupMembership username |

Select-Object Name

```



Then verify the permissions assigned to the relevant security groups.



Remember that:



```text

Authentication ≠ Authorisation

```



A user may successfully authenticate to the domain but still not have permission to access a particular resource.



\---



\## Lessons Learned



\- Security groups are preferable to assigning permissions directly to individual users wherever practical.

\- Privileged group membership should be regularly reviewed and monitored.

\- Account lockouts are not automatically evidence of an attack; the underlying authentication source should be investigated.

\- Event ID 4740 is particularly useful when investigating account lockouts.

\- Account and group changes provide valuable security telemetry for Microsoft Sentinel.

\- Least privilege reduces the potential impact of compromised accounts.

