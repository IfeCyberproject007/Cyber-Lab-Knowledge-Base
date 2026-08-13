\# PowerShell System Administration



\## Overview



PowerShell provides administrators with extensive control over Windows systems from the command line.



It can be used to manage and investigate:



\- Services

\- Processes

\- Scheduled tasks

\- Local users and groups

\- Windows features

\- Disks and volumes

\- Registry settings

\- Installed software

\- Environment information

\- Windows updates

\- Remote systems



These capabilities are useful for both day-to-day administration and security investigations.



\---



\# Computer Information



Display detailed information about the computer:



```powershell

Get-ComputerInfo

```



Useful properties include:



```powershell

Get-ComputerInfo |

Select-Object CsName,

&#x20;             WindowsProductName,

&#x20;             WindowsVersion,

&#x20;             OsArchitecture,

&#x20;             CsDomain

```



This provides a quick system overview.



\---



\# Computer Name



```powershell

$env:COMPUTERNAME

```



Alternative:



```powershell

hostname

```



\---



\# Current User



```powershell

whoami

```



PowerShell environment variable:



```powershell

$env:USERNAME

```



\---



\# Domain Information



Check the computer's domain:



```powershell

(Get-CimInstance Win32\_ComputerSystem).Domain

```



Check whether the computer is domain joined:



```powershell

(Get-CimInstance Win32\_ComputerSystem).PartOfDomain

```



\---



\# System Uptime



```powershell

(Get-Date) - (Get-CimInstance Win32\_OperatingSystem).LastBootUpTime

```



Last boot time:



```powershell

(Get-CimInstance Win32\_OperatingSystem).LastBootUpTime

```



This can help determine whether a system recently restarted.



\---



\# Processes



Display running processes:



```powershell

Get-Process

```



\---



\# Find a Process



Example:



```powershell

Get-Process powershell -ErrorAction SilentlyContinue

```



For PowerShell 7:



```powershell

Get-Process pwsh -ErrorAction SilentlyContinue

```



\---



\# Process Details



```powershell

Get-Process |

Select-Object Name, Id, CPU, Path

```



Some process properties may require elevated privileges.



\---



\# Highest CPU Processes



```powershell

Get-Process |

Sort-Object CPU -Descending |

Select-Object -First 10 Name, Id, CPU

```



This is useful during performance troubleshooting.



\---



\# Stop a Process



By name:



```powershell

Stop-Process -Name notepad

```



By process ID:



```powershell

Stop-Process -Id <PID>

```



Force termination:



```powershell

Stop-Process -Id <PID> -Force

```



Use `-Force` carefully.



\---



\# Start a Process



```powershell

Start-Process notepad.exe

```



Run an executable with arguments:



```powershell

Start-Process powershell.exe -ArgumentList "-NoProfile"

```



\---



\# Process Command Lines



`Get-Process` does not always expose the complete command line.



CIM can be used:



```powershell

Get-CimInstance Win32\_Process |

Select-Object ProcessId, ParentProcessId, Name, CommandLine

```



This is particularly useful during security investigations.



\---



\# Parent Processes



Display process IDs and parent process IDs:



```powershell

Get-CimInstance Win32\_Process |

Select-Object Name,

&#x20;             ProcessId,

&#x20;             ParentProcessId,

&#x20;             CommandLine

```



Understanding parent-child relationships can help identify unusual process execution.



\---



\# Services



List services:



```powershell

Get-Service

```



\---



\# Running Services



```powershell

Get-Service |

Where-Object Status -eq "Running"

```



\---



\# Stopped Services



```powershell

Get-Service |

Where-Object Status -eq "Stopped"

```



\---



\# Find a Service



Example:



```powershell

Get-Service WinDefend

```



Search by name:



```powershell

Get-Service \*Defender\*

```



\---



\# Start a Service



```powershell

Start-Service <SERVICE-NAME>

```



\---



\# Stop a Service



```powershell

Stop-Service <SERVICE-NAME>

```



\---



\# Restart a Service



```powershell

Restart-Service <SERVICE-NAME>

```



Example:



```powershell

Restart-Service Spooler

```



Service restarts should be performed carefully on production systems.



\---



\# Service Startup Configuration



Service configuration can be inspected using CIM:



```powershell

Get-CimInstance Win32\_Service |

Select-Object Name, State, StartMode

```



\---



\# Change Service Startup Type



Example:



```powershell

Set-Service -Name <SERVICE-NAME> -StartupType Automatic

```



Other options include:



```text

Automatic

Manual

Disabled

```



Do not disable services without understanding their purpose and dependencies.



\---



\# Scheduled Tasks



Display scheduled tasks:



```powershell

Get-ScheduledTask

```



\---



\# Running Scheduled Tasks



```powershell

Get-ScheduledTask |

Where-Object State -eq "Running"

```



\---



\# Search Scheduled Tasks



```powershell

Get-ScheduledTask |

Where-Object TaskName -like "\*Update\*"

```



\---



\# Scheduled Task Details



```powershell

Get-ScheduledTask -TaskName "<TASK-NAME>"

```



Inspect actions:



```powershell

(Get-ScheduledTask -TaskName "<TASK-NAME>").Actions

```



This can reveal the program or script executed by the task.



\---



\# Scheduled Task Security Investigation



Scheduled tasks are commonly used for legitimate automation but can also be abused for persistence.



Useful properties include:



```text

Task Name

Task Path

Executable

Arguments

Trigger

User Account

```



Example:



```powershell

Get-ScheduledTask |

Select-Object TaskName, TaskPath, State

```



\---



\# Local Users



Display local accounts:



```powershell

Get-LocalUser

```



Useful properties:



```powershell

Get-LocalUser |

Select-Object Name, Enabled, LastLogon

```



\---



\# Check a Specific User



```powershell

Get-LocalUser -Name "<USERNAME>"

```



\---



\# Create a Local User



For authorised administration:



```powershell

$Password = Read-Host "Enter password" -AsSecureString



New-LocalUser `

&#x20;   -Name "<USERNAME>" `

&#x20;   -Password $Password

```



Avoid storing plaintext passwords directly inside scripts.



\---



\# Disable a Local User



```powershell

Disable-LocalUser -Name "<USERNAME>"

```



\---



\# Enable a Local User



```powershell

Enable-LocalUser -Name "<USERNAME>"

```



\---



\# Remove a Local User



```powershell

Remove-LocalUser -Name "<USERNAME>"

```



Verify the account is no longer required before deleting it.



\---



\# Local Groups



Display local groups:



```powershell

Get-LocalGroup

```



\---



\# Local Administrators



```powershell

Get-LocalGroupMember -Group "Administrators"

```



This is an important security check.



Unexpected administrator accounts should be investigated.



\---



\# Add User to Group



```powershell

Add-LocalGroupMember `

&#x20;   -Group "Administrators" `

&#x20;   -Member "<USERNAME>"

```



Administrative membership should follow least privilege.



\---



\# Remove User from Group



```powershell

Remove-LocalGroupMember `

&#x20;   -Group "Administrators" `

&#x20;   -Member "<USERNAME>"

```



\---



\# Disk Information



Display physical disks:



```powershell

Get-Disk

```



\---



\# Volumes



```powershell

Get-Volume

```



Useful information includes:



```text

Drive Letter

File System

Health Status

Size

Remaining Space

```



\---



\# Disk Space



```powershell

Get-Volume |

Select-Object DriveLetter,

&#x20;             FileSystemLabel,

&#x20;             Size,

&#x20;             SizeRemaining

```



\---



\# Disk Space in GB



```powershell

Get-Volume |

Where-Object DriveLetter |

Select-Object DriveLetter,

&#x20;   @{Name="SizeGB";Expression={\[math]::Round($\_.Size / 1GB,2)}},

&#x20;   @{Name="FreeGB";Expression={\[math]::Round($\_.SizeRemaining / 1GB,2)}}

```



This makes disk-space information easier to read.



\---



\# File System Investigation



List a directory:



```powershell

Get-ChildItem C:\\Temp

```



Include hidden files:



```powershell

Get-ChildItem C:\\Temp -Force

```



\---



\# Recursive Search



```powershell

Get-ChildItem C:\\Temp -Recurse

```



Use recursive searches carefully on large directories.



\---



\# Search for a File



```powershell

Get-ChildItem C:\\ -Filter "\*.ps1" -Recurse -ErrorAction SilentlyContinue

```



Large searches can take considerable time.



Narrow the search path whenever possible.



\---



\# Recently Modified Files



Example:



```powershell

Get-ChildItem C:\\Temp -File |

Where-Object LastWriteTime -gt (Get-Date).AddDays(-1) |

Sort-Object LastWriteTime -Descending

```



This can be useful during troubleshooting and incident investigation.



\---



\# File Hashes



Calculate a SHA256 hash:



```powershell

Get-FileHash C:\\Temp\\file.exe -Algorithm SHA256

```



Example output includes:



```text

Algorithm

Hash

Path

```



Hashes can be used to correlate files with security telemetry or threat intelligence.



\---



\# Registry



PowerShell exposes the Windows Registry through providers.



Common registry drives include:



```text

HKLM:

HKCU:

```



Where:



```text

HKLM = HKEY\_LOCAL\_MACHINE

HKCU = HKEY\_CURRENT\_USER

```



\---



\# Browse Registry



```powershell

Get-ChildItem HKLM:\\

```



Example:



```powershell

Get-ChildItem HKLM:\\SOFTWARE

```



\---



\# Read Registry Values



```powershell

Get-ItemProperty `

&#x20;   "HKLM:\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion"

```



\---



\# Read a Specific Registry Value



```powershell

Get-ItemPropertyValue `

&#x20;   -Path "HKLM:\\SOFTWARE\\Microsoft\\Windows NT\\CurrentVersion" `

&#x20;   -Name ProductName

```



\---



\# Create a Registry Key



Example:



```powershell

New-Item `

&#x20;   -Path "HKLM:\\SOFTWARE" `

&#x20;   -Name "LabTest"

```



Administrative privileges may be required.



\---



\# Create a Registry Value



```powershell

New-ItemProperty `

&#x20;   -Path "HKLM:\\SOFTWARE\\LabTest" `

&#x20;   -Name "Enabled" `

&#x20;   -Value 1 `

&#x20;   -PropertyType DWord

```



\---



\# Modify a Registry Value



```powershell

Set-ItemProperty `

&#x20;   -Path "HKLM:\\SOFTWARE\\LabTest" `

&#x20;   -Name "Enabled" `

&#x20;   -Value 0

```



\---



\# Remove a Registry Value



```powershell

Remove-ItemProperty `

&#x20;   -Path "HKLM:\\SOFTWARE\\LabTest" `

&#x20;   -Name "Enabled"

```



Registry changes can affect operating-system behaviour and should be tested before deployment.



\---



\# Registry Security Investigation



Persistence mechanisms may use locations such as:



```text

Run

RunOnce

Services

```



Example inspection:



```powershell

Get-ItemProperty `

"HKCU:\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"

```



and:



```powershell

Get-ItemProperty `

"HKLM:\\Software\\Microsoft\\Windows\\CurrentVersion\\Run"

```



Unexpected entries should be investigated in context.



\---



\# Windows Features



On Windows Server:



```powershell

Get-WindowsFeature

```



Installed features:



```powershell

Get-WindowsFeature |

Where-Object Installed

```



\---



\# Install Windows Feature



Example:



```powershell

Install-WindowsFeature <FEATURE-NAME>

```



Only install required server roles and features.



\---



\# Remove Windows Feature



```powershell

Uninstall-WindowsFeature <FEATURE-NAME>

```



Review dependencies before removing server features.



\---



\# Windows Optional Features



On Windows client systems:



```powershell

Get-WindowsOptionalFeature -Online

```



\---



\# Installed Software



There is no single universal PowerShell cmdlet that perfectly represents every installed application.



One useful source is the uninstall registry.



64-bit applications:



```powershell

Get-ItemProperty `

"HKLM:\\Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\\*" `

\-ErrorAction SilentlyContinue |

Select-Object DisplayName, DisplayVersion, Publisher

```



32-bit applications on 64-bit Windows may appear under:



```powershell

Get-ItemProperty `

"HKLM:\\Software\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\\*" `

\-ErrorAction SilentlyContinue |

Select-Object DisplayName, DisplayVersion, Publisher

```



\---



\# Avoid Win32\_Product for Inventory



A commonly seen command is:



```text

Get-CimInstance Win32\_Product

```



However, `Win32\_Product` is generally not recommended for routine software inventory because querying it can be slow and may trigger Windows Installer consistency checks.



Registry-based inventory or management-platform inventory is usually preferable.



\---



\# Environment Variables



Display:



```powershell

Get-ChildItem Env:

```



Examples:



```powershell

$env:PATH

$env:TEMP

$env:USERPROFILE

$env:COMPUTERNAME

```



\---



\# Windows Update History



One useful source of update history is:



```powershell

Get-HotFix

```



Example:



```powershell

Get-HotFix |

Sort-Object InstalledOn -Descending

```



\---



\# Search for a KB



```powershell

Get-HotFix -Id KB<NUMBER>

```



Example format:



```text

KB1234567

```



\---



\# Operating System Information with CIM



```powershell

Get-CimInstance Win32\_OperatingSystem

```



Useful selection:



```powershell

Get-CimInstance Win32\_OperatingSystem |

Select-Object Caption,

&#x20;             Version,

&#x20;             BuildNumber,

&#x20;             LastBootUpTime

```



\---



\# Hardware Information



Computer system:



```powershell

Get-CimInstance Win32\_ComputerSystem

```



Processor:



```powershell

Get-CimInstance Win32\_Processor

```



BIOS:



```powershell

Get-CimInstance Win32\_BIOS

```



\---



\# Memory



```powershell

Get-CimInstance Win32\_OperatingSystem |

Select-Object `

&#x20;   @{Name="TotalMemoryGB";Expression={

&#x20;       \[math]::Round($\_.TotalVisibleMemorySize / 1MB,2)

&#x20;   }},

&#x20;   @{Name="FreeMemoryGB";Expression={

&#x20;       \[math]::Round($\_.FreePhysicalMemory / 1MB,2)

&#x20;   }}

```



\---



\# Remote PowerShell



PowerShell can administer remote systems where remoting has been securely configured.



Example:



```powershell

Invoke-Command `

&#x20;   -ComputerName <SERVER> `

&#x20;   -ScriptBlock {

&#x20;       Get-Service

&#x20;   }

```



\---



\# Interactive Remote Session



```powershell

Enter-PSSession -ComputerName <SERVER>

```



Exit:



```powershell

Exit-PSSession

```



Authentication, firewall rules, WinRM configuration, and organisational security policy all affect PowerShell remoting.



\---



\# Test PowerShell Remoting



```powershell

Test-WSMan <SERVER>

```



This can help determine whether WinRM is reachable.



\---



\# CIM Remote Query



Example:



```powershell

Get-CimInstance `

&#x20;   -ClassName Win32\_OperatingSystem `

&#x20;   -ComputerName <SERVER>

```



Availability depends on the environment and remote-management configuration.



\---



\# Export Administrative Information



Example:



```powershell

Get-Service |

Select-Object Name, Status, StartType |

Export-Csv C:\\Temp\\Services.csv -NoTypeInformation

```



This is useful for:



```text

Documentation

Auditing

Troubleshooting

Baseline comparison

Security investigations

```



\---



\# Create a Simple System Inventory



```powershell

$Computer = Get-ComputerInfo



$Computer |

Select-Object CsName,

&#x20;             WindowsProductName,

&#x20;             WindowsVersion,

&#x20;             OsArchitecture,

&#x20;             CsDomain

```



\---



\# Administrative Troubleshooting Workflow



A useful approach is:



```text

Identify Problem

&#x20;     ↓

Check System Information

&#x20;     ↓

Check Service

&#x20;     ↓

Check Process

&#x20;     ↓

Check Event Logs

&#x20;     ↓

Check Network

&#x20;     ↓

Check Configuration

&#x20;     ↓

Make Controlled Change

&#x20;     ↓

Validate

&#x20;     ↓

Document

```



\---



\# Security Investigation Workflow



PowerShell can quickly provide:



```text

Processes

Services

Scheduled Tasks

Local Administrators

Registry Persistence

Files

Hashes

Network Connections

Event Logs

```



Conceptually:



```text

Suspicious Activity

&#x20;      ↓

Process

&#x20;      ↓

Parent Process

&#x20;      ↓

Command Line

&#x20;      ↓

Network Connection

&#x20;      ↓

Persistence

&#x20;      ↓

File

&#x20;      ↓

Hash

&#x20;      ↓

Security Telemetry

```



\---



\# Useful Administration Commands



```powershell

Get-ComputerInfo

Get-CimInstance

Get-Process

Get-Service

Get-ScheduledTask

Get-LocalUser

Get-LocalGroup

Get-LocalGroupMember

Get-Disk

Get-Volume

Get-ChildItem

Get-FileHash

Get-ItemProperty

Get-HotFix

Get-WindowsFeature

Invoke-Command

Enter-PSSession

Test-WSMan

```



\---



\# Security Considerations



When using PowerShell for administration:



\- Follow least privilege.

\- Avoid hard-coded credentials.

\- Review scripts before execution.

\- Restrict administrative group membership.

\- Investigate unexpected scheduled tasks.

\- Investigate unknown services.

\- Review suspicious registry persistence.

\- Validate changes after implementation.

\- Protect exported system information.

\- Document significant administrative changes.



\---



\# GitHub Security



Do not publish:



```text

Passwords

Access tokens

API secrets

Private keys

Real credentials

Sensitive server information

Production configuration

```



Use placeholders such as:



```text

<SERVER>

<USERNAME>

<DOMAIN>

<PID>

<FILE-PATH>

```



where appropriate.



\---



\# Lessons Learned



\- PowerShell provides extensive Windows administration capabilities from a single interface.

\- CIM provides detailed information about processes, hardware, operating systems, and services.

\- Services and processes should be investigated separately because they represent different system objects.

\- Scheduled tasks and registry entries are important both for administration and security investigations.

\- Local administrator membership should be regularly reviewed.

\- `Get-FileHash` is useful for identifying and correlating suspicious files.

\- Registry-based software inventory is generally preferable to routinely querying `Win32\_Product`.

\- PowerShell remoting can simplify administration across multiple systems when securely configured.

\- Administrative changes should be followed by validation.

\- PowerShell system information becomes more valuable when correlated with Microsoft Defender XDR and Windows event telemetry.

