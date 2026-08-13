\# PowerShell Basics



\## Overview



PowerShell is a command-line shell and scripting language widely used for Windows administration, automation, troubleshooting, and security operations.



Unlike traditional command-line tools that primarily return text, PowerShell works with \*\*objects\*\*.



This makes it particularly useful for:



\- Windows administration

\- Microsoft 365 administration

\- Microsoft security operations

\- Endpoint troubleshooting

\- Active Directory administration

\- Process and service investigation

\- Event log analysis

\- Network troubleshooting

\- Automation and scripting



\---



\# Check PowerShell Version



```powershell

$PSVersionTable

```



To display only the PowerShell version:



```powershell

$PSVersionTable.PSVersion

```



\---



\# PowerShell Cmdlets



PowerShell commands are commonly called:



```text

Cmdlets

```



They generally follow the structure:



```text

Verb-Noun

```



Examples:



```powershell

Get-Process

Get-Service

Get-ChildItem

Get-Content

Set-Location

Restart-Service

Stop-Process

```



The verb describes the action and the noun identifies the resource.



\---



\# Discover Commands



Search for commands:



```powershell

Get-Command

```



Search for commands containing a particular word:



```powershell

Get-Command \*Service\*

```



Example:



```powershell

Get-Command \*Network\*

```



This is useful when you know what you want to accomplish but do not remember the exact cmdlet.



\---



\# PowerShell Help



Display help:



```powershell

Get-Help Get-Service

```



Detailed help:



```powershell

Get-Help Get-Service -Detailed

```



Examples:



```powershell

Get-Help Get-Service -Examples

```



Full documentation:



```powershell

Get-Help Get-Service -Full

```



\---



\# Update PowerShell Help



Where permitted:



```powershell

Update-Help

```



Administrative privileges or Internet access may be required depending on the environment.



\---



\# Get-Member



One of the most useful PowerShell commands is:



```powershell

Get-Member

```



Example:



```powershell

Get-Process | Get-Member

```



This shows the:



```text

Properties

Methods

Object type

```



available from the command output.



\---



\# The PowerShell Pipeline



The pipeline uses:



```text

|

```



to pass objects from one command to another.



Example:



```powershell

Get-Service | Where-Object Status -eq "Running"

```



Conceptually:



```text

Get Services

&#x20;    ↓

Pipeline

&#x20;    ↓

Filter Objects

&#x20;    ↓

Running Services

```



\---



\# Where-Object



`Where-Object` filters results.



Example:



```powershell

Get-Service | Where-Object {$\_.Status -eq "Running"}

```



Here:



```text

$\_

```



represents the current object passing through the pipeline.



\---



\# Select-Object



Select particular properties:



```powershell

Get-Process | Select-Object Name, Id, CPU

```



This makes large command output easier to analyse.



\---



\# Sort-Object



Sort results:



```powershell

Get-Process | Sort-Object CPU -Descending

```



This can help identify processes consuming the most CPU.



\---



\# First Results



```powershell

Get-Process |

Sort-Object CPU -Descending |

Select-Object -First 10

```



This displays the top ten processes by CPU usage.



\---



\# Format-Table



Display results as a table:



```powershell

Get-Service | Format-Table

```



Specify columns:



```powershell

Get-Service |

Format-Table Name, Status, StartType

```



Formatting commands are generally best used at the end of an interactive pipeline.



\---



\# Variables



Variables begin with:



```text

$

```



Example:



```powershell

$Server = "DC01"

```



Display:



```powershell

$Server

```



\---



\# Store Command Results



```powershell

$Processes = Get-Process

```



Then:



```powershell

$Processes

```



You can filter the stored objects:



```powershell

$Processes | Where-Object CPU -gt 10

```



\---



\# Arrays



Multiple values can be stored in an array.



```powershell

$Servers = @(

&#x20;   "DC01",

&#x20;   "SERVER01",

&#x20;   "SERVER02"

)

```



Display:



```powershell

$Servers

```



\---



\# ForEach



Process multiple objects:



```powershell

foreach ($Server in $Servers) {

&#x20;   Write-Host $Server

}

```



Conceptually:



```text

DC01

SERVER01

SERVER02

&#x20;  ↓

Process each object

```



\---



\# PowerShell Pipeline ForEach-Object



Another method is:



```powershell

$Servers | ForEach-Object {

&#x20;   Write-Host $\_

}

```



\---



\# Conditional Statements



Example:



```powershell

$Service = Get-Service WinDefend



if ($Service.Status -eq "Running") {

&#x20;   Write-Host "Microsoft Defender service is running"

}

else {

&#x20;   Write-Host "Microsoft Defender service is not running"

}

```



\---



\# Comparison Operators



Common PowerShell comparison operators include:



```text

\-eq    Equal

\-ne    Not equal

\-gt    Greater than

\-lt    Less than

\-ge    Greater than or equal

\-le    Less than or equal

\-like  Wildcard comparison

\-match Regular expression comparison

```



Example:



```powershell

Get-Process |

Where-Object {$\_.Name -like "\*power\*"}

```



\---



\# Logical Operators



Common logical operators include:



```text

\-and

\-or

\-not

```



Example:



```powershell

Get-Service |

Where-Object {

&#x20;   $\_.Status -eq "Running" -and

&#x20;   $\_.Name -like "\*Win\*"

}

```



\---



\# Working with Files



List files:



```powershell

Get-ChildItem

```



Equivalent aliases include:



```powershell

dir

ls

```



However, using full cmdlet names in scripts and documentation usually makes their purpose clearer.



\---



\# Change Directory



```powershell

Set-Location C:\\Windows

```



Common alias:



```powershell

cd C:\\Windows

```



\---



\# Current Directory



```powershell

Get-Location

```



\---



\# Read a File



```powershell

Get-Content C:\\Temp\\log.txt

```



\---



\# Follow a Log File



```powershell

Get-Content C:\\Temp\\log.txt -Wait

```



This behaves similarly to:



```text

tail -f

```



on Linux.



\---



\# Create a Directory



```powershell

New-Item -ItemType Directory -Path C:\\Temp\\Security

```



\---



\# Create a File



```powershell

New-Item -ItemType File -Path C:\\Temp\\test.txt

```



\---



\# Copy a File



```powershell

Copy-Item C:\\Temp\\test.txt C:\\Temp\\Security\\

```



\---



\# Move a File



```powershell

Move-Item C:\\Temp\\test.txt C:\\Temp\\Security\\

```



\---



\# Remove a File



```powershell

Remove-Item C:\\Temp\\test.txt

```



Use removal commands carefully, particularly when using:



```powershell

\-Recurse

```



or:



```powershell

\-Force

```



\---



\# Test Whether a Path Exists



```powershell

Test-Path C:\\Temp

```



Returns:



```text

True

```



or:



```text

False

```



\---



\# Environment Variables



Display environment variables:



```powershell

Get-ChildItem Env:

```



Access one directly:



```powershell

$env:COMPUTERNAME

```



Current username:



```powershell

$env:USERNAME

```



\---



\# Computer Information



```powershell

Get-ComputerInfo

```



This provides detailed Windows system information.



\---



\# Current User



```powershell

whoami

```



PowerShell can execute traditional Windows command-line utilities alongside cmdlets.



\---



\# Processes



Display processes:



```powershell

Get-Process

```



Find PowerShell processes:



```powershell

Get-Process powershell -ErrorAction SilentlyContinue

```



Modern PowerShell may appear as:



```powershell

Get-Process pwsh -ErrorAction SilentlyContinue

```



\---



\# Services



Display services:



```powershell

Get-Service

```



Check Microsoft Defender:



```powershell

Get-Service WinDefend

```



\---



\# Export Results to CSV



PowerShell objects can be exported for further analysis.



```powershell

Get-Process |

Select-Object Name, Id, CPU |

Export-Csv C:\\Temp\\processes.csv -NoTypeInformation

```



This is useful for:



```text

Investigation evidence

Reporting

Inventory

Troubleshooting

Data analysis

```



\---



\# Import CSV



```powershell

Import-Csv C:\\Temp\\processes.csv

```



The imported data can then be filtered using PowerShell.



\---



\# Measure Results



Count objects:



```powershell

Get-Process | Measure-Object

```



Count only:



```powershell

(Get-Process).Count

```



\---



\# Date and Time



```powershell

Get-Date

```



Store:



```powershell

$Time = Get-Date

```



This is useful when creating investigation timelines or log files.



\---



\# PowerShell History



Display commands from the current session:



```powershell

Get-History

```



This can be useful during administration and troubleshooting.



PowerShell history should not be treated as complete forensic evidence because history behaviour depends on the host and configuration.



\---



\# Execution Policy



Check:



```powershell

Get-ExecutionPolicy

```



View all scopes:



```powershell

Get-ExecutionPolicy -List

```



Execution policy helps control script execution behaviour.



However:



```text

Execution Policy != Security Boundary

```



It should not be treated as a replacement for application control or other security controls.



\---



\# PowerShell Scripts



PowerShell scripts normally use:



```text

.ps1

```



Example:



```text

security-check.ps1

```



Run:



```powershell

.\\security-check.ps1

```



\---



\# Comments



Single-line comment:



```powershell

\# This is a comment

```



Multi-line comment:



```powershell

<#

This is a

multi-line comment

\#>

```



Comments are useful for explaining:



```text

Purpose

Requirements

Expected output

Security considerations

```



\---



\# Functions



Functions allow reusable blocks of PowerShell code.



Example:



```powershell

function Get-SystemSummary {



&#x20;   Get-ComputerInfo |

&#x20;   Select-Object WindowsProductName,

&#x20;                 WindowsVersion,

&#x20;                 CsName

}

```



Run:



```powershell

Get-SystemSummary

```



\---



\# Error Handling



A basic `try/catch` structure:



```powershell

try {



&#x20;   Get-Content C:\\Temp\\security.log -ErrorAction Stop



}

catch {



&#x20;   Write-Host "Unable to read the file."

}

```



This is useful when creating more reliable administrative scripts.



\---



\# ErrorAction



A common parameter is:



```powershell

\-ErrorAction

```



Example:



```powershell

Get-Service FakeService -ErrorAction SilentlyContinue

```



Common values include:



```text

Continue

Stop

SilentlyContinue

Inquire

```



\---



\# Running as Administrator



Some PowerShell commands require elevated privileges.



Check whether the current session is elevated:



```powershell

(\[Security.Principal.WindowsPrincipal]

\[Security.Principal.WindowsIdentity]::GetCurrent()

).IsInRole(

\[Security.Principal.WindowsBuiltInRole]::Administrator

)

```



Returns:



```text

True

```



or:



```text

False

```



\---



\# PowerShell in Security Operations



PowerShell is valuable to defenders because it can quickly retrieve system information.



Examples:



```powershell

Get-Process

Get-Service

Get-NetTCPConnection

Get-WinEvent

Get-FileHash

Get-MpComputerStatus

```



These can help investigate:



```text

Suspicious processes

Network connections

Services

Windows events

File integrity

Microsoft Defender status

```



\---



\# PowerShell as an Attack Surface



PowerShell can also be abused by attackers because it provides extensive access to Windows functionality.



Potentially suspicious behaviours may include:



```text

Encoded commands

Hidden PowerShell windows

Execution-policy bypass

Downloaded scripts

Obfuscated commands

Unexpected network connections

PowerShell launched by unusual parent processes

```



These behaviours require context and are not automatically malicious.



\---



\# Example Suspicious Command Indicators



Security monitoring may investigate command lines containing strings such as:



```text

\-EncodedCommand

\-ExecutionPolicy Bypass

\-WindowStyle Hidden

DownloadString

Invoke-WebRequest

FromBase64String

```



The presence of one of these does not by itself prove malicious activity.



\---



\# Defender XDR Investigation



PowerShell execution can be investigated in Microsoft Defender XDR using Advanced Hunting.



Example:



```kusto

DeviceProcessEvents

| where FileName in\~ ("powershell.exe", "pwsh.exe")

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   InitiatingProcessFileName,

&#x20;   ProcessCommandLine

| order by Timestamp desc

```



This provides endpoint telemetry beyond the local PowerShell session.



\---



\# Security Principle



When using PowerShell administratively:



```text

Understand command

&#x20;     ↓

Test safely

&#x20;     ↓

Use least privilege

&#x20;     ↓

Validate result

&#x20;     ↓

Document change

```



Avoid copying administrative commands from untrusted sources without understanding what they do.



\---



\# Useful Commands Quick Reference



```powershell

Get-Help

Get-Command

Get-Member

Get-Process

Get-Service

Get-ChildItem

Get-Content

Get-ComputerInfo

Get-History

Get-Date

Get-ExecutionPolicy

Test-Path

Select-Object

Where-Object

Sort-Object

Export-Csv

Import-Csv

```



\---



\# Security Checklist



```text

\[ ] Understand commands before execution

\[ ] Use least privilege

\[ ] Review scripts before running

\[ ] Avoid exposing credentials in scripts

\[ ] Protect sensitive output

\[ ] Use trusted script sources

\[ ] Monitor suspicious PowerShell activity

\[ ] Document administrative scripts

\[ ] Use error handling where appropriate

```



\---



\# GitHub Security



Never place the following directly in public PowerShell scripts or documentation:



```text

Passwords

API keys

Client secrets

Access tokens

Private keys

Production credentials

Sensitive internal information

```



Use variables and placeholders such as:



```powershell

$TenantId = "<TENANT-ID>"

$Server = "<SERVER-NAME>"

```



\---



\# Lessons Learned



\- PowerShell works primarily with objects rather than plain text.

\- The pipeline makes it possible to retrieve, filter, sort, and process system information efficiently.

\- `Get-Help`, `Get-Command`, and `Get-Member` are fundamental PowerShell discovery tools.

\- PowerShell is useful for both system administration and security investigation.

\- Administrative scripts should include validation and error handling.

\- PowerShell activity should be monitored because legitimate administrative capabilities can also be abused.

\- Execution policy should not be treated as a security boundary.

\- Sensitive credentials should never be hard-coded into scripts stored in GitHub.

