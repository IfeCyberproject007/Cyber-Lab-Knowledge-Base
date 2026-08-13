\# Windows Server Services



\## Overview



Windows Services are background processes that provide operating system and application functionality without requiring a user to be logged on.



Understanding how to view, start, stop, restart and troubleshoot services is essential when administering Windows Servers and investigating security or operational incidents.



\---



\## Purpose



Windows Services are used to run components such as:



\- Active Directory Domain Services

\- DNS

\- DHCP

\- Windows Event Log

\- Windows Defender

\- Windows Update

\- Remote Desktop Services

\- Monitoring agents

\- Security agents

\- Azure Arc services



\---



\## Open Services Console



From Run:



```cmd

services.msc

```



This opens the graphical Windows Services management console.



\---



\## List Services with PowerShell



```powershell

Get-Service

```



\---



\## Find a Specific Service



Example:



```powershell

Get-Service -Name WinDefend

```



Search using the display name:



```powershell

Get-Service -DisplayName "\*Defender\*"

```



\---



\## Check Running Services



```powershell

Get-Service |

Where-Object {$\_.Status -eq "Running"}

```



\---



\## Check Stopped Services



```powershell

Get-Service |

Where-Object {$\_.Status -eq "Stopped"}

```



\---



\## Start a Service



```powershell

Start-Service -Name ServiceName

```



Example:



```powershell

Start-Service -Name WinDefend

```



\---



\## Stop a Service



```powershell

Stop-Service -Name ServiceName

```



> Some protected security services cannot be manually stopped.



\---



\## Restart a Service



```powershell

Restart-Service -Name ServiceName

```



Example:



```powershell

Restart-Service -Name DNS

```



\---



\## Check Service Startup Type



```powershell

Get-CimInstance Win32\_Service |

Select-Object Name, State, StartMode

```



Find a specific service:



```powershell

Get-CimInstance Win32\_Service |

Where-Object {$\_.Name -eq "DNS"}

```



\---



\## Change Startup Type



Set a service to start automatically:



```powershell

Set-Service -Name ServiceName -StartupType Automatic

```



Manual:



```powershell

Set-Service -Name ServiceName -StartupType Manual

```



Disabled:



```powershell

Set-Service -Name ServiceName -StartupType Disabled

```



> Disabling critical Windows or security services can cause system or security failures. Always understand the service before changing its startup configuration.



\---



\## Service Control Command



Windows also provides the `sc` utility.



Check a service:



```cmd

sc query ServiceName

```



Example:



```cmd

sc query WinDefend

```



\---



\## Useful Security-Related Services



\### Microsoft Defender Antivirus



```powershell

Get-Service WinDefend

```



\### Windows Firewall



```powershell

Get-Service MpsSvc

```



\### Windows Event Log



```powershell

Get-Service EventLog

```



\### Windows Update



```powershell

Get-Service wuauserv

```



\### DNS Server



```powershell

Get-Service DNS

```



\### Active Directory Domain Services



```powershell

Get-Service NTDS

```



\---



\## Azure Arc



Azure Arc-enabled servers install the Azure Connected Machine Agent.



Check related services:



```powershell

Get-Service |

Where-Object {$\_.DisplayName -like "\*Azure\*"}

```



The Azure Connected Machine Agent commonly includes services associated with the Hybrid Instance Metadata Service and Guest Configuration.



\---



\## Check a Service Process



```powershell

Get-CimInstance Win32\_Service |

Where-Object {$\_.Name -eq "ServiceName"} |

Select-Object Name, State, ProcessId, PathName

```



This is useful during security investigations because it shows the executable associated with the service.



\---



\## Find the Process from PID



```powershell

Get-Process -Id <PID>

```



Example:



```powershell

Get-Process -Id 1234

```



\---



\## Check Service Account



```powershell

Get-CimInstance Win32\_Service |

Select-Object Name, StartName

```



This identifies the account under which each service runs.



Common examples include:



```text

LocalSystem

LocalService

NetworkService

Domain Service Accounts

```



\---



\## Event Viewer



Service-related events can be investigated through:



```text

Event Viewer

→ Windows Logs

→ System

```



A particularly useful source is:



```text

Service Control Manager

```



\---



\## Useful Service Event IDs



| Event ID | Description |

|---|---|

| 7031 | Service terminated unexpectedly |

| 7034 | Service terminated unexpectedly |

| 7035 | Service control request sent |

| 7036 | Service entered running/stopped state |

| 7040 | Service startup type changed |

| 7045 | New service installed |



Event ID \*\*7045\*\* can be particularly important during security investigations because attackers may create services for persistence or remote execution.



\---



\## Troubleshooting



\### Service Is Not Running



Check:



```powershell

Get-Service ServiceName

```



Try starting it:



```powershell

Start-Service ServiceName

```



Then review:



```text

Event Viewer

→ Windows Logs

→ System

```



\---



\### Service Keeps Stopping



Check the System Event Log for:



```text

Service Control Manager

```



Also check the application's own logs where applicable.



\---



\### Identify Service Executable



```powershell

Get-CimInstance Win32\_Service |

Where-Object {$\_.Name -eq "ServiceName"} |

Select-Object Name, PathName

```



This is useful when validating whether the executable path is legitimate.



\---



\## Security Investigation



Unexpected services should be investigated.



Check:



```powershell

Get-CimInstance Win32\_Service |

Select-Object Name, State, StartMode, StartName, PathName

```



Look for:



\- Unusual service names

\- Executables running from temporary directories

\- Unexpected user accounts

\- Recently created services

\- Suspicious executable paths

\- Services configured for automatic startup



\---



\## Validation



Check important services:



```powershell

Get-Service NTDS

```



```powershell

Get-Service DNS

```



```powershell

Get-Service EventLog

```



```powershell

Get-Service WinDefend

```



Check failed/stopped services where appropriate:



```powershell

Get-Service |

Where-Object {$\_.Status -eq "Stopped"}

```



Remember that many legitimate Windows services are designed to remain stopped until required.



\---



\## Security Considerations



\- Do not disable services without understanding their purpose.

\- Monitor unexpected service creation.

\- Monitor changes to service startup configuration.

\- Review the account used to run sensitive services.

\- Apply least privilege to service accounts.

\- Investigate unusual executable paths.

\- Monitor Event ID 7045 where appropriate.

\- Forward relevant service events to the SIEM.



\---



\## Lessons Learned



\- A stopped service does not automatically indicate a problem because some Windows services start only when required.

\- `Get-Service` provides a quick view of service status.

\- `Get-CimInstance Win32\_Service` provides additional information such as executable path, service account and Process ID.

\- Service Control Manager events are useful when troubleshooting service failures.

\- Unexpected service creation can indicate persistence or malicious activity.

\- Service events combined with endpoint telemetry can provide valuable context during Microsoft Sentinel and Defender XDR investigations.

