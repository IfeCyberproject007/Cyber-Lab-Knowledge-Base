\# Windows Server Group Policy



\## Overview



Group Policy is used in Active Directory environments to centrally configure and enforce settings for users and computers.



Group Policy Objects (GPOs) can be used to apply security controls, password policies, firewall settings, Windows Defender configurations, software settings, auditing policies, and other administrative controls.



\---



\## Purpose



Group Policy can be used to:



\- Enforce security configurations

\- Configure password and account policies

\- Control Windows Defender settings

\- Configure Windows Firewall

\- Deploy registry settings

\- Configure audit policies

\- Restrict user access

\- Apply settings to computers and users

\- Standardise configurations across the domain



\---



\## Open Group Policy Management



From Run:



```cmd

gpmc.msc

```



This opens the Group Policy Management Console.



\---



\## Open Local Group Policy



```cmd

gpedit.msc

```



Local Group Policy applies to the individual computer rather than being centrally managed through Active Directory.



\---



\## Force Group Policy Update



```cmd

gpupdate /force

```



This forces both computer and user policies to refresh.



\---



\## Update Computer Policy Only



```cmd

gpupdate /target:computer /force

```



\---



\## Update User Policy Only



```cmd

gpupdate /target:user /force

```



\---



\## Check Applied Group Policies



Basic information:



```cmd

gpresult /r

```



This displays the Resultant Set of Policy information for the computer and user.



\---



\## Check Computer Policy



Run Command Prompt as Administrator:



```cmd

gpresult /scope computer /r

```



\---



\## Check User Policy



```cmd

gpresult /scope user /r

```



\---



\## Generate Group Policy Report



Create an HTML report:



```cmd

gpresult /h C:\\Temp\\gpresult.html

```



Open the report:



```cmd

start C:\\Temp\\gpresult.html

```



The HTML report provides much more detail than `gpresult /r`.



\---



\## Resultant Set of Policy



Open:



```cmd

rsop.msc

```



This provides a graphical view of policies currently being applied.



\---



\## Create a Group Policy Object



Using Group Policy Management:



1\. Open:



```cmd

gpmc.msc

```



2\. Expand:



```text

Forest

└── Domains

&#x20;   └── yourdomain.local

```



3\. Right-click:



```text

Group Policy Objects

```



4\. Select:



```text

New

```



5\. Give the GPO a descriptive name.



Example:



```text

Windows Defender Security Policy

```



\---



\## Link a GPO



A GPO must normally be linked to a domain, site, or Organisational Unit (OU) before it affects targeted objects.



Example:



```text

Domain

│

├── Servers OU

│     └── Server Security Policy

│

└── Workstations OU

&#x20;     └── Workstation Security Policy

```



\---



\## Computer vs User Configuration



A GPO contains two main sections:



```text

Computer Configuration

```



and:



```text

User Configuration

```



\### Computer Configuration



Applies settings to computers regardless of which user logs in.



Examples:



\- Firewall

\- Defender

\- Security settings

\- Windows Update

\- Audit policy



\### User Configuration



Applies settings to user accounts.



Examples:



\- Desktop restrictions

\- Control Panel restrictions

\- User-specific settings

\- Logon scripts



\---



\## Check Group Policy Event Logs



Group Policy events can be viewed in:



```text

Event Viewer

→ Applications and Services Logs

→ Microsoft

→ Windows

→ GroupPolicy

→ Operational

```



\---



\## Useful PowerShell Commands



List all GPOs:



```powershell

Get-GPO -All

```



Find a specific GPO:



```powershell

Get-GPO -Name "Default Domain Policy"

```



Generate a GPO report:



```powershell

Get-GPOReport -Name "Default Domain Policy" -ReportType HTML -Path C:\\Temp\\GPOReport.html

```



\---



\## Troubleshooting



\### Policy Is Not Applying



Force an update:



```cmd

gpupdate /force

```



Then check:



```cmd

gpresult /r

```



\---



\### Check Whether the Correct GPO Is Applied



Generate a report:



```cmd

gpresult /h C:\\Temp\\gpresult.html

```



Review:



```text

Applied Group Policy Objects

```



\---



\### Check Domain Controller Connectivity



```cmd

nltest /dsgetdc:yourdomain.local

```



\---



\### Check DNS



```cmd

nslookup yourdomain.local

```



Active Directory Group Policy depends heavily on working DNS and Domain Controller connectivity.



\---



\### Check Time Synchronisation



```cmd

w32tm /query /status

```



Authentication problems can also prevent Group Policy from processing correctly.



\---



\## Security Applications



Group Policy can be particularly useful for security controls such as:



\### Microsoft Defender



```text

Computer Configuration

→ Administrative Templates

→ Windows Components

→ Microsoft Defender Antivirus

```



\### Windows Defender Firewall



```text

Computer Configuration

→ Windows Settings

→ Security Settings

→ Windows Defender Firewall with Advanced Security

```



\### Advanced Audit Policy



```text

Computer Configuration

→ Windows Settings

→ Security Settings

→ Advanced Audit Policy Configuration

```



\### Account Policies



```text

Computer Configuration

→ Windows Settings

→ Security Settings

→ Account Policies

```



\---



\## Validation



After creating or modifying a GPO:



```cmd

gpupdate /force

```



Then:



```cmd

gpresult /r

```



For detailed validation:



```cmd

gpresult /h C:\\Temp\\gpresult.html

```



If required, check:



```text

Event Viewer

→ Microsoft

→ Windows

→ GroupPolicy

→ Operational

```



\---



\## Security Considerations



\- Follow least privilege when allowing administrators to modify GPOs.

\- Use descriptive GPO names.

\- Avoid unnecessary changes to Default Domain Policy.

\- Test major security changes before widespread deployment.

\- Document GPO changes.

\- Use change control for significant production changes.

\- Review GPO delegation permissions.

\- Regularly review old or unused GPOs.

\- Back up important GPOs before major changes.



\---



\## Lessons Learned



\- `gpresult` is one of the first tools to use when troubleshooting Group Policy.

\- `gpupdate /force` requests an immediate policy refresh but does not prove that every setting applied successfully.

\- The HTML `gpresult` report provides considerably more detail than the basic command-line output.

\- DNS and Domain Controller connectivity should be checked when Group Policy processing fails.

\- Security policies should be tested on a limited OU or test group before being deployed widely.

\- Group Policy provides an effective way to enforce consistent security configurations across Windows endpoints and servers.

