\# Windows Defender Firewall



\## Overview



Windows Defender Firewall is the built-in host-based firewall in Windows Server and Windows client operating systems.



It controls inbound and outbound network traffic using firewall rules and profiles, helping reduce unauthorised network access and limit the attack surface of Windows systems.



\---



\## Firewall Profiles



Windows Defender Firewall uses three main profiles:



| Profile | Purpose |

|---|---|

| Domain | Used when connected to an Active Directory domain |

| Private | Used for trusted private networks |

| Public | Used for untrusted/public networks |



\---



\## Open Windows Defender Firewall



From Run:



```cmd

wf.msc

```



This opens:



```text

Windows Defender Firewall with Advanced Security

```



\---



\## Check Firewall Status



PowerShell:



```powershell

Get-NetFirewallProfile

```



Display only profile and status:



```powershell

Get-NetFirewallProfile |

Select-Object Name, Enabled

```



\---



\## Check Current Network Profile



```powershell

Get-NetConnectionProfile

```



This helps determine whether Windows currently considers the network:



```text

DomainAuthenticated

Private

Public

```



\---



\## Enable Windows Firewall



Enable all profiles:



```powershell

Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True

```



\---



\## Check Firewall Rules



```powershell

Get-NetFirewallRule

```



Display enabled rules:



```powershell

Get-NetFirewallRule |

Where-Object {$\_.Enabled -eq "True"}

```



\---



\## Search for a Firewall Rule



Example:



```powershell

Get-NetFirewallRule |

Where-Object {$\_.DisplayName -like "\*Remote Desktop\*"}

```



\---



\## Check Inbound Rules



```powershell

Get-NetFirewallRule -Direction Inbound

```



\---



\## Check Outbound Rules



```powershell

Get-NetFirewallRule -Direction Outbound

```



\---



\## Create an Inbound Rule



Example allowing TCP port 443:



```powershell

New-NetFirewallRule `

\-DisplayName "Allow HTTPS" `

\-Direction Inbound `

\-Protocol TCP `

\-LocalPort 443 `

\-Action Allow

```



\---



\## Allow Traffic from a Specific IP



```powershell

New-NetFirewallRule `

\-DisplayName "Allow Management Server" `

\-Direction Inbound `

\-Protocol TCP `

\-LocalPort 443 `

\-RemoteAddress 10.1.30.50 `

\-Action Allow

```



Restricting the source is generally safer than allowing access from any address.



\---



\## Create a Blocking Rule



Example:



```powershell

New-NetFirewallRule `

\-DisplayName "Block Test IP" `

\-Direction Inbound `

\-RemoteAddress 192.0.2.10 `

\-Action Block

```



\---



\## Disable a Firewall Rule



```powershell

Disable-NetFirewallRule -DisplayName "Rule Name"

```



\---



\## Enable a Firewall Rule



```powershell

Enable-NetFirewallRule -DisplayName "Rule Name"

```



\---



\## Remove a Firewall Rule



```powershell

Remove-NetFirewallRule -DisplayName "Rule Name"

```



Always verify the rule before deleting it.



\---



\## Test Network Connectivity



Test whether a remote TCP port is reachable:



```powershell

Test-NetConnection server01 -Port 443

```



Example:



```powershell

Test-NetConnection 10.1.30.10 -Port 443

```



Look for:



```text

TcpTestSucceeded : True

```



\---



\## Check Listening Ports



```powershell

Get-NetTCPConnection -State Listen

```



Traditional command:



```cmd

netstat -ano

```



\---



\## Identify the Process Using a Port



First obtain the PID:



```cmd

netstat -ano

```



Then:



```powershell

Get-Process -Id <PID>

```



\---



\## Firewall Logging



Firewall logging can record:



\- Dropped packets

\- Successful connections



Check configuration:



```powershell

Get-NetFirewallProfile |

Select-Object Name,

&#x20;             LogAllowed,

&#x20;             LogBlocked,

&#x20;             LogFileName,

&#x20;             LogMaxSizeKilobytes

```



\---



\## Enable Logging of Blocked Traffic



Example for the Domain profile:



```powershell

Set-NetFirewallProfile `

\-Profile Domain `

\-LogBlocked True

```



\---



\## Default Firewall Log Location



Common location:



```text

C:\\Windows\\System32\\LogFiles\\Firewall\\pfirewall.log

```



\---



\## Remote Desktop Firewall Rules



Search for Remote Desktop rules:



```powershell

Get-NetFirewallRule |

Where-Object {$\_.DisplayGroup -like "\*Remote Desktop\*"}

```



Enable the Remote Desktop rule group:



```powershell

Enable-NetFirewallRule -DisplayGroup "Remote Desktop"

```



Only enable remote access when required and restrict it appropriately.



\---



\## Active Directory Considerations



Domain Controllers require several services and ports for Active Directory functionality.



Examples include:



```text

DNS          TCP/UDP 53

Kerberos     TCP/UDP 88

LDAP         TCP/UDP 389

LDAPS        TCP 636

SMB          TCP 445

Global Catalog TCP 3268/3269

```



Active Directory also uses RPC and dynamic ports.



Avoid manually opening broad port ranges without understanding the requirement.



\---



\## Troubleshooting



\### Application Cannot Connect



Check connectivity:



```powershell

Test-NetConnection <server> -Port <port>

```



Check whether the server is listening:



```powershell

Get-NetTCPConnection -State Listen

```



Then inspect firewall rules:



```powershell

Get-NetFirewallRule

```



\---



\### Ping Works but Application Does Not



Successful ICMP connectivity does not prove that the required application port is accessible.



For example:



```cmd

ping server01

```



may work while:



```powershell

Test-NetConnection server01 -Port 443

```



fails.



Check:



\- Service status

\- Listening port

\- Windows Firewall

\- Network firewall

\- Routing

\- Application configuration



\---



\### Domain Profile Is Not Applied



Check:



```powershell

Get-NetConnectionProfile

```



If the system does not identify the domain correctly, investigate:



\- DNS

\- Domain Controller connectivity

\- Network Location Awareness

\- Domain authentication



\---



\## Security Investigation



Unexpected firewall changes can be security-relevant.



Look for:



\- Firewall being disabled

\- Unexpected allow rules

\- Rules exposing administrative ports

\- Broad remote-address ranges

\- Unexpected applications receiving network access

\- Changes made shortly before suspicious network activity



Firewall activity should be correlated with endpoint and network telemetry.



\---



\## Validation



Check profiles:



```powershell

Get-NetFirewallProfile

```



Check network profile:



```powershell

Get-NetConnectionProfile

```



Check rules:



```powershell

Get-NetFirewallRule

```



Test required ports:



```powershell

Test-NetConnection <server> -Port <port>

```



\---



\## Security Considerations



\- Keep Windows Defender Firewall enabled.

\- Follow least privilege for network access.

\- Allow only required ports and services.

\- Restrict source addresses where practical.

\- Regularly review firewall rules.

\- Remove obsolete rules.

\- Monitor unexpected firewall configuration changes.

\- Avoid disabling the firewall simply to troubleshoot connectivity.

\- Forward relevant security telemetry to the SIEM.



\---



\## Lessons Learned



\- A successful ping does not prove that an application port is accessible.

\- `Test-NetConnection` is extremely useful for troubleshooting TCP connectivity.

\- Windows Firewall should not be disabled as the first troubleshooting step.

\- Firewall rules should be as specific as practical.

\- Host-based and network firewalls provide complementary layers of protection.

\- Firewall configuration should be investigated alongside service status, routing and application configuration.

