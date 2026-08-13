\# Microsoft Defender PowerShell



\## Overview



Microsoft Defender Antivirus includes PowerShell cmdlets that can be used to inspect security configuration, verify protection status, run scans, update security intelligence, review detections, and troubleshoot endpoint protection.



Common Defender PowerShell cmdlets include:



```powershell

Get-MpComputerStatus

Get-MpPreference

Get-MpThreat

Get-MpThreatDetection

Update-MpSignature

Start-MpScan

```



These commands are particularly useful when troubleshooting an endpoint locally before correlating the findings with Microsoft Defender XDR.



\---



\# Check Defender Status



A primary health-check command is:



```powershell

Get-MpComputerStatus

```



This returns information about Microsoft Defender Antivirus and its protection components.



\---



\# Display Important Defender Status



```powershell

Get-MpComputerStatus |

Select-Object AntivirusEnabled,

&#x20;             AntispywareEnabled,

&#x20;             RealTimeProtectionEnabled,

&#x20;             BehaviorMonitorEnabled,

&#x20;             IoavProtectionEnabled,

&#x20;             NISEnabled,

&#x20;             AntivirusSignatureVersion,

&#x20;             AntivirusSignatureLastUpdated

```



This provides a concise overview of Defender health.



\---



\# Check Real-Time Protection



```powershell

(Get-MpComputerStatus).RealTimeProtectionEnabled

```



Expected on a normally protected endpoint:



```text

True

```



A value of `False` requires investigation but should be interpreted alongside device policy and security-product configuration.



\---



\# Check Antivirus Status



```powershell

(Get-MpComputerStatus).AntivirusEnabled

```



\---



\# Check Behavior Monitoring



```powershell

(Get-MpComputerStatus).BehaviorMonitorEnabled

```



Behavior monitoring helps Defender identify suspicious activity based on process and system behaviour.



\---



\# Check Network Inspection



```powershell

(Get-MpComputerStatus).NISEnabled

```



NIS refers to the Network Inspection System component.



\---



\# Defender Service



Check the Microsoft Defender Antivirus service:



```powershell

Get-Service WinDefend

```



Example information:



```text

Status

Name

DisplayName

```



\---



\# Defender Services



Search for Defender-related services:



```powershell

Get-Service |

Where-Object {

&#x20;   $\_.DisplayName -like "\*Defender\*"

}

```



\---



\# Security Intelligence Version



```powershell

Get-MpComputerStatus |

Select-Object AntivirusSignatureVersion,

&#x20;             AntivirusSignatureLastUpdated

```



This helps determine whether security intelligence is current.



\---



\# Update Security Intelligence



```powershell

Update-MpSignature

```



This instructs Microsoft Defender Antivirus to check for updated security intelligence.



\---



\# Verify After Update



```powershell

Get-MpComputerStatus |

Select-Object AntivirusSignatureVersion,

&#x20;             AntivirusSignatureLastUpdated

```



Compare the timestamp and version after the update.



\---



\# Quick Scan



Run a quick scan:



```powershell

Start-MpScan -ScanType QuickScan

```



A quick scan examines common locations where malware is likely to be found.



\---



\# Full Scan



```powershell

Start-MpScan -ScanType FullScan

```



A full scan can take considerably longer and consume more system resources.



Use it according to the operational requirements of the environment.



\---



\# Custom Scan



Scan a particular location:



```powershell

Start-MpScan `

&#x20;   -ScanType CustomScan `

&#x20;   -ScanPath "C:\\Temp"

```



Another example:



```powershell

Start-MpScan `

&#x20;   -ScanType CustomScan `

&#x20;   -ScanPath "C:\\Users\\<USERNAME>\\Downloads"

```



\---



\# Check Scan Information



```powershell

Get-MpComputerStatus |

Select-Object QuickScanStartTime,

&#x20;             QuickScanEndTime,

&#x20;             FullScanStartTime,

&#x20;             FullScanEndTime

```



\---



\# Last Quick Scan



```powershell

Get-MpComputerStatus |

Select-Object QuickScanStartTime,

&#x20;             QuickScanEndTime,

&#x20;             QuickScanAge

```



\---



\# Last Full Scan



```powershell

Get-MpComputerStatus |

Select-Object FullScanStartTime,

&#x20;             FullScanEndTime,

&#x20;             FullScanAge

```



\---



\# Defender Threats



Display threats known to Microsoft Defender Antivirus:



```powershell

Get-MpThreat

```



\---



\# Threat Detections



```powershell

Get-MpThreatDetection

```



This can provide information about locally recorded Defender detections.



Useful information may include:



```text

Threat ID

Detection time

Resources

Action status

```



\---



\# Sort Threat Detections



```powershell

Get-MpThreatDetection |

Sort-Object InitialDetectionTime -Descending

```



\---



\# Review Detection Information



```powershell

Get-MpThreatDetection |

Select-Object ThreatID,

&#x20;             InitialDetectionTime,

&#x20;             LastThreatStatusChangeTime,

&#x20;             ActionSuccess,

&#x20;             Resources

```



The exact properties available can vary by Windows and Defender platform version.



\---



\# Defender Preferences



Display Defender Antivirus configuration:



```powershell

Get-MpPreference

```



This returns a large amount of information.



It is usually easier to select specific properties.



\---



\# Review Defender Exclusions



```powershell

Get-MpPreference |

Select-Object ExclusionPath,

&#x20;             ExclusionProcess,

&#x20;             ExclusionExtension,

&#x20;             ExclusionIpAddress

```



\---



\# Why Exclusions Matter



Defender exclusions can reduce inspection of particular:



```text

Files

Folders

Processes

Extensions

```



Conceptually:



```text

Defender

&#x20;  |

&#x20;  +---- Inspected Location

&#x20;  |

&#x20;  +---- Excluded Location

&#x20;            ↓

&#x20;      Reduced Inspection

```



Unexpected exclusions should be investigated.



\---



\# Important Exclusion Principle



An exclusion is not automatically malicious.



Legitimate applications sometimes require documented exclusions.



Before determining whether an exclusion is suspicious, investigate:



```text

Who created it?

Why was it created?

Which application requires it?

Is it documented?

When was it added?

Is the path expected?

```



\---



\# Add an Exclusion



Example for an authorised administrative requirement:



```powershell

Add-MpPreference `

&#x20;   -ExclusionPath "C:\\ApprovedApplication"

```



Use exclusions sparingly.



\---



\# Remove an Exclusion



```powershell

Remove-MpPreference `

&#x20;   -ExclusionPath "C:\\ApprovedApplication"

```



Validate that the exclusion is no longer required before removing it.



\---



\# Process Exclusion



Example:



```powershell

Add-MpPreference `

&#x20;   -ExclusionProcess "<PROCESS>.exe"

```



Again, this should only be done when there is a validated operational requirement.



\---



\# Review Cloud Protection



Useful Defender preference properties can include:



```powershell

Get-MpPreference |

Select-Object MAPSReporting,

&#x20;             SubmitSamplesConsent

```



Cloud-delivered protection and sample submission behaviour may be centrally managed.



\---



\# Potentially Unwanted Applications



Check PUA configuration:



```powershell

Get-MpPreference |

Select-Object PUAProtection

```



PUA stands for:



```text

Potentially Unwanted Application

```



\---



\# Controlled Folder Access



Check:



```powershell

Get-MpPreference |

Select-Object EnableControlledFolderAccess

```



Controlled Folder Access is designed to help protect important directories against unauthorised modification, including ransomware-like behaviour.



\---



\# Controlled Folder Access Protected Folders



```powershell

Get-MpPreference |

Select-Object ControlledFolderAccessProtectedFolders

```



\---



\# Controlled Folder Access Allowed Applications



```powershell

Get-MpPreference |

Select-Object ControlledFolderAccessAllowedApplications

```



\---



\# Attack Surface Reduction



Attack Surface Reduction rules help reduce behaviours commonly associated with malicious activity.



Display ASR rule IDs:



```powershell

(Get-MpPreference).AttackSurfaceReductionRules\_Ids

```



Display configured actions:



```powershell

(Get-MpPreference).AttackSurfaceReductionRules\_Actions

```



\---



\# Display ASR Configuration Together



```powershell

$Preference = Get-MpPreference



for ($i = 0; $i -lt $Preference.AttackSurfaceReductionRules\_Ids.Count; $i++) {



&#x20;   \[PSCustomObject]@{

&#x20;       RuleID = $Preference.AttackSurfaceReductionRules\_Ids\[$i]

&#x20;       Action = $Preference.AttackSurfaceReductionRules\_Actions\[$i]

&#x20;   }

}

```



This can make ASR configuration easier to inspect.



\---



\# Important ASR Consideration



Do not change ASR rules simply because an application is being blocked.



Investigate:



```text

Which ASR rule triggered?

Which application triggered it?

Is the application legitimate?

Is there a safer configuration?

Would an exclusion introduce unnecessary risk?

```



ASR policies may also be centrally controlled by:



```text

Microsoft Intune

Group Policy

Microsoft Defender

Security baselines

```



\---



\# Defender Configuration Sources



Endpoint security settings may come from several management layers:



```text

Local PowerShell

&#x20;       |

Group Policy

&#x20;       |

Microsoft Intune

&#x20;       |

Microsoft Defender

&#x20;       |

Security Baseline

```



A local setting may therefore be overridden by centrally managed policy.



\---



\# Check Tamper Protection



Tamper Protection helps prevent unauthorised changes to important Microsoft Defender security settings.



Status may be visible through:



```powershell

Get-MpComputerStatus |

Select-Object IsTamperProtected

```



Where supported, this helps determine whether Tamper Protection is active.



\---



\# Tamper Protection and PowerShell



When Tamper Protection is enabled, attempts to modify protected Defender settings locally may be blocked or ignored.



This is expected security behaviour.



Do not disable Tamper Protection simply to make a local configuration command succeed.



\---



\# Defender Platform Information



```powershell

Get-MpComputerStatus |

Select-Object AMProductVersion,

&#x20;             AMServiceVersion,

&#x20;             AntispywareSignatureVersion,

&#x20;             AntivirusSignatureVersion

```



This is useful when troubleshooting Defender version differences.



\---



\# Defender Engine Version



```powershell

Get-MpComputerStatus |

Select-Object AMEngineVersion

```



\---



\# Defender Health Summary



A useful health check:



```powershell

Get-MpComputerStatus |

Select-Object `

&#x20;   AntivirusEnabled,

&#x20;   RealTimeProtectionEnabled,

&#x20;   BehaviorMonitorEnabled,

&#x20;   NISEnabled,

&#x20;   IsTamperProtected,

&#x20;   AntivirusSignatureVersion,

&#x20;   AntivirusSignatureLastUpdated

```



\---



\# Export Defender Status



```powershell

Get-MpComputerStatus |

Export-Csv `

&#x20;   C:\\Temp\\DefenderStatus.csv `

&#x20;   -NoTypeInformation

```



This can be useful for troubleshooting or documenting a test system.



\---



\# Export Defender Preferences



```powershell

Get-MpPreference |

Export-Clixml C:\\Temp\\DefenderPreferences.xml

```



`Export-Clixml` can preserve PowerShell object structure better than CSV for complex objects.



Protect exported security configuration appropriately.



\---



\# Troubleshooting Defender



A structured workflow:



```text

Defender Problem

&#x20;     ↓

Service Running?

&#x20;     ↓

Antivirus Enabled?

&#x20;     ↓

Real-Time Protection?

&#x20;     ↓

Security Intelligence Current?

&#x20;     ↓

Policy Applied?

&#x20;     ↓

Tamper Protection?

&#x20;     ↓

Exclusions?

&#x20;     ↓

Recent Detections?

&#x20;     ↓

Defender XDR Device Health

```



\---



\# Step 1 – Service



```powershell

Get-Service WinDefend

```



\---



\# Step 2 – Protection Status



```powershell

Get-MpComputerStatus

```



\---



\# Step 3 – Preferences



```powershell

Get-MpPreference

```



\---



\# Step 4 – Security Intelligence



```powershell

Get-MpComputerStatus |

Select-Object AntivirusSignatureVersion,

&#x20;             AntivirusSignatureLastUpdated

```



\---



\# Step 5 – Update



```powershell

Update-MpSignature

```



\---



\# Step 6 – Detections



```powershell

Get-MpThreatDetection

```



\---



\# Step 7 – Exclusions



```powershell

Get-MpPreference |

Select-Object ExclusionPath,

&#x20;             ExclusionProcess,

&#x20;             ExclusionExtension

```



\---



\# Step 8 – Central Management



If local configuration appears correct but Defender behaviour differs from expectations, check whether settings are being managed through:



```text

Microsoft Intune

Group Policy

Microsoft Defender portal

Endpoint Security policy

Security baselines

```



\---



\# Defender Antivirus vs Defender for Endpoint



It is important to distinguish between:



```text

Microsoft Defender Antivirus

```



and:



```text

Microsoft Defender for Endpoint

```



Microsoft Defender Antivirus provides endpoint antimalware protection.



Microsoft Defender for Endpoint adds capabilities such as:



```text

Endpoint detection and response

Advanced Hunting

Device timeline

Alert investigation

Automated investigation

Threat and vulnerability management

Live Response

Device isolation

```



PowerShell `Mp` cmdlets primarily expose Microsoft Defender Antivirus configuration and status.



\---



\# Local PowerShell vs Defender XDR



PowerShell provides useful local information:



```text

Current protection status

Current preferences

Local detections

Scan operations

Signature information

```



Defender XDR provides broader centralised visibility:



```text

Device timeline

Historical telemetry

Alerts

Incidents

Advanced Hunting

Cross-device investigation

```



Use both where appropriate.



\---



\# Advanced Hunting – Defender Processes



Example:



```kusto

DeviceProcessEvents

| where Timestamp > ago(24h)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   AccountName,

&#x20;   FileName,

&#x20;   ProcessCommandLine,

&#x20;   InitiatingProcessFileName

| order by Timestamp desc

```



\---



\# Advanced Hunting – Defender Configuration Changes



Security-sensitive registry changes can be investigated with:



```kusto

DeviceRegistryEvents

| where Timestamp > ago(24h)

| project

&#x20;   Timestamp,

&#x20;   DeviceName,

&#x20;   ActionType,

&#x20;   RegistryKey,

&#x20;   RegistryValueName,

&#x20;   RegistryValueData,

&#x20;   InitiatingProcessFileName,

&#x20;   InitiatingProcessCommandLine

| order by Timestamp desc

```



Then narrow the query based on the configuration being investigated.



\---



\# Investigating Suspicious Exclusions



A suspicious Defender exclusion should be correlated with:



```text

Process execution

Account activity

Registry changes

Device timeline

Alert timeline

Other endpoint activity

```



Do not investigate the exclusion in isolation.



\---



\# Example Investigation Workflow



Suppose an unexpected Defender exclusion is discovered.



First:



```powershell

Get-MpPreference |

Select-Object ExclusionPath,

&#x20;             ExclusionProcess,

&#x20;             ExclusionExtension

```



Then ask:



```text

Is the exclusion expected?

Who manages the endpoint?

Does policy require it?

When did it appear?

Which process created the change?

Are there related alerts?

```



Then use Defender XDR and other logs to reconstruct the activity.



\---



\# Defender Event Logs



Microsoft Defender Antivirus maintains operational event logs.



One useful log is:



```text

Microsoft-Windows-Windows Defender/Operational

```



Query recent events:



```powershell

Get-WinEvent `

&#x20;   -LogName "Microsoft-Windows-Windows Defender/Operational" `

&#x20;   -MaxEvents 50

```



\---



\# Search Defender Events



```powershell

Get-WinEvent `

&#x20;   -LogName "Microsoft-Windows-Windows Defender/Operational" `

&#x20;   -MaxEvents 200 |

Select-Object TimeCreated,

&#x20;             Id,

&#x20;             LevelDisplayName,

&#x20;             Message

```



This can help investigate:



```text

Detections

Configuration changes

Protection events

Scan activity

Operational errors

```



\---



\# Defender Event IDs



Microsoft Defender Antivirus generates different Event IDs for different activities.



Rather than memorising every ID, first inspect:



```powershell

Get-WinEvent `

&#x20;   -LogName "Microsoft-Windows-Windows Defender/Operational" `

&#x20;   -MaxEvents 100 |

Group-Object Id |

Sort-Object Count -Descending

```



Then investigate the relevant event types.



\---



\# Group Defender Events



```powershell

Get-WinEvent `

&#x20;   -LogName "Microsoft-Windows-Windows Defender/Operational" `

&#x20;   -MaxEvents 500 |

Group-Object Id |

Sort-Object Count -Descending |

Select-Object Count, Name

```



This provides a quick overview of event activity.



\---



\# EICAR Testing



In an authorised lab, the industry-standard EICAR antivirus test file can be used to validate antimalware detection without using real malware.



Use only recognised safe testing methods and follow the security controls of the environment.



After a controlled test, check:



```powershell

Get-MpThreatDetection

```



and review the Defender portal.



\---



\# Validate Defender After Changes



After changing an authorised Defender policy or configuration, verify:



```powershell

Get-MpComputerStatus

```



and:



```powershell

Get-MpPreference

```



Then confirm the expected configuration centrally if the device is managed.



\---



\# Defender Troubleshooting Checklist



```text

\[ ] WinDefend service checked

\[ ] Antivirus enabled

\[ ] Real-time protection enabled

\[ ] Behavior monitoring checked

\[ ] Network inspection checked

\[ ] Security intelligence version checked

\[ ] Signature timestamp checked

\[ ] Update attempted if required

\[ ] Recent scans reviewed

\[ ] Threat detections reviewed

\[ ] Exclusions reviewed

\[ ] PUA protection checked

\[ ] Controlled Folder Access checked

\[ ] ASR configuration checked

\[ ] Tamper Protection checked

\[ ] Central policy source considered

\[ ] Defender XDR device status reviewed

\[ ] Relevant event logs reviewed

```



\---



\# Security Checklist



```text

\[ ] Real-time protection enabled

\[ ] Security intelligence current

\[ ] Tamper Protection enabled where required

\[ ] Exclusions justified

\[ ] ASR rules appropriately configured

\[ ] PUA protection reviewed

\[ ] Cloud protection configured

\[ ] Suspicious Defender changes investigated

\[ ] Defender events monitored

\[ ] Endpoint onboarded to central security tooling where required

```



\---



\# Useful Defender Commands



```powershell

Get-MpComputerStatus

Get-MpPreference

Get-MpThreat

Get-MpThreatDetection

Update-MpSignature

Start-MpScan

Get-Service WinDefend

```



Useful supporting commands:



```powershell

Get-WinEvent

Get-Process

Get-CimInstance

Get-FileHash

Get-NetTCPConnection

```



\---



\# Administrative Safety



Defender configuration changes can reduce endpoint protection.



Commands that modify:



```text

Exclusions

Real-time protection

Cloud protection

ASR rules

Controlled Folder Access

```



should only be used for authorised administrative purposes.



Prefer centralised security policy where the environment is centrally managed.



\---



\# GitHub Security



When documenting Defender configuration publicly, avoid publishing:



```text

Tenant identifiers

Real usernames

Sensitive device names

Security credentials

Tokens

Internal security exceptions

Sensitive exclusion paths

Production configuration details

```



Use sanitised examples and placeholders where appropriate.



\---



\# Lessons Learned



\- `Get-MpComputerStatus` is one of the most useful commands for checking local Microsoft Defender Antivirus health.

\- `Get-MpPreference` provides visibility into Defender configuration, including exclusions and attack-surface settings.

\- `Update-MpSignature` can manually request updated security intelligence.

\- `Start-MpScan` supports quick, full, and targeted scans.

\- Defender exclusions should be justified and investigated when unexpected.

\- Attack Surface Reduction configuration should normally be managed centrally rather than changed reactively on individual devices.

\- Tamper Protection can prevent local modification of protected Defender settings.

\- Local Defender PowerShell commands primarily represent Microsoft Defender Antivirus; Microsoft Defender for Endpoint provides additional EDR and central investigation capabilities.

\- Defender event logs can provide useful local evidence when troubleshooting protection or detection activity.

\- Local PowerShell findings become significantly more useful when correlated with Defender XDR device timelines, alerts, and Advanced Hunting telemetry.

