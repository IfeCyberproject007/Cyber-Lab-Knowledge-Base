# Suspicious PowerShell Execution Investigation

## Google Chrome Remote Desktop – SOC Investigation

| Incident Details | Description |
|---|---|
| Investigation ID | SOC-001 |
| Incident Date | 11 December 2026 |
| Environment | Enterprise-Style Cybersecurity Home Lab |
| Operating System | Windows 11 |
| Detection Source | Microsoft Defender XDR |
| Detection Type | Custom Detection Rule |
| Classification | Benign Positive |
| Analytical Confidence | High |

## 1. Executive Summary

A custom detection rule configured in Microsoft Defender XDR
generated an alert following potentially suspicious PowerShell
execution on a Windows 11 endpoint.

The alert was triggered by the use of the ExecutionPolicy Bypass
parameter, which can be associated with malicious PowerShell
activity.

An investigation was conducted using Microsoft Defender Advanced
Hunting, Kusto Query Language (KQL), process ancestry analysis,
digital signature verification, file hash comparison and Windows
Installer event logs.

The findings provided strong corroborating evidence that the
activity was associated with a legitimate Google Chrome Remote
Desktop software update.

## 2. Investigation Objectives

- Identify the source of the suspicious PowerShell execution.
- Analyse the PowerShell command and its intended behaviour.
- Investigate parent and grandparent processes.
- Establish the legitimacy of the associated application.
- Verify executable authenticity and integrity.
- Correlate endpoint telemetry with Windows event logs.
- Determine the appropriate incident classification.

## 3. Tools and Technologies

- Microsoft Defender XDR
- Microsoft Defender for Endpoint
- Microsoft Advanced Hunting
- Kusto Query Language (KQL)
- Windows PowerShell
- Windows Event Logs
- Authenticode Digital Signature Verification
- SHA1 File Hash Analysis
- MITRE ATT&CK Framework

## 4. Initial Alert Analysis

The following PowerShell command was identified:

```powershell
"powershell.exe" -NoLogo -NonInteractive -NoProfile -ExecutionPolicy Bypass -Force Stop-Process -Name remote_webauthn
```

### Indicators Identified

| Indicator | Value |
|---|---|
| Executed Process | powershell.exe |
| Parent Process | msiexec.exe |
| Grandparent Process | msiexec.exe |
| Execution Account | SYSTEM |
| Target Process | remote_webauthn |
| Detection Indicator | ExecutionPolicy Bypass |

The apparent intention of the command was to terminate the
remote_webauthn process.

The positioning of the Force parameter was unusual.
Successful process termination was not independently verified.

### Supporting Evidence – Microsoft Defender XDR Alert

![Initial Defender XDR Alert](Screenshots/01-initial-alert.png)

*Figure 1: Suspicious PowerShell execution detected by a Microsoft Defender XDR custom detection rule on 11 December 2026.*

## 5. Process Ancestry Investigation

The following KQL query was used to investigate the process
execution chain.

```kusto
DeviceProcessEvents
| where Timestamp > ago(7d)
| where FileName =~ "powershell.exe"
| where ProcessCommandLine contains "remote_webauthn"
| project
    Timestamp,
    DeviceName,
    AccountName,
    ProcessCommandLine,
    InitiatingProcessFileName,
    InitiatingProcessFolderPath,
    InitiatingProcessCommandLine,
    InitiatingProcessParentFileName,
    InitiatingProcessSHA1
| order by Timestamp desc
```

### Findings

The initiating process was identified as Windows Installer:

```text
C:\Windows\SysWOW64\msiexec.exe
```

The process was running under the SYSTEM account with the
Embedding parameter.

The process ancestry was consistent with Windows Installer
activity, although this alone was insufficient to establish
legitimacy.

## 6. Application Identification

The remote_webauthn executable was identified as a component
associated with Google Chrome Remote Desktop.

Chrome Remote Desktop was confirmed to be an authorised
application installed within the lab environment.

Further investigation was conducted to determine whether
a software update had recently occurred.

## 7. Application Version Comparison

The following KQL query was used to identify different versions
of the Chrome Remote Desktop host executable.

```kusto
DeviceProcessEvents
| where Timestamp > ago(30d)
| where FileName =~ "remoting_host.exe"
| summarize
    FirstSeen = min(Timestamp),
    LastSeen = max(Timestamp),
    ExecutionCount = count()
    by DeviceName, FolderPath, SHA1
| order by FirstSeen desc
```

### Results

| Indicator | Previous Version | New Version |
|---|---|---|
| Version | 157.0.8103.41 | 159.0.8154.7 |
| First Seen | 16 November 2026 | 11 December 2026 |
| Last Seen | 9 December 2026 | 14 December 2026 |
| Execution Count | 137 | 10 |

The results established that a newer version of Chrome Remote
Desktop was first observed on the same date as the suspicious
PowerShell execution.

This strengthened the software update hypothesis.

## 8. Digital Signature Verification

The DeviceFileCertificateInfo table did not return the required
certificate telemetry.

Therefore, the executable's digital signature was verified
directly on the endpoint using PowerShell.

```powershell
Get-AuthenticodeSignature "C:\Program Files (x86)\Google\Chrome Remote Desktop\159.0.8154.7\remoting_host.exe" |
Format-List Status, StatusMessage, SignerCertificate
```

### Results

| Indicator | Result |
|---|---|
| Signature Status | Valid |
| Status Message | Signature Verified |
| Publisher | Google LLC |
| Certificate Authority | DigiCert Trusted G4 |

The digital signature verification established the authenticity
of the installed host executable.

## 9. File Hash Verification

The SHA1 hash was calculated locally and compared against
the hash recorded in Microsoft Defender XDR.

```powershell
Get-FileHash "C:\Program Files (x86)\Google\Chrome Remote Desktop\159.0.8154.7\remoting_host.exe" -Algorithm SHA1
```

### SHA1 Comparison

```text
Defender XDR:
81fc7f4ee5b5a3a301c232d411538b85405afe8f

Locally Calculated:
81FC7F4EE5B5A3A301C232D411538B85405AFE8F
```

**Result: Hash Match Confirmed**

The matching hashes established that the executable observed
by Defender corresponded to the locally verified executable.

## 10. Windows Installer Event Log Correlation

Windows Application event logs were examined to establish
whether the software installation coincided with the suspicious
PowerShell execution.

```powershell
Get-WinEvent -FilterHashtable @{
    LogName = 'Application'
    ProviderName = 'MsiInstaller'
    StartTime = (Get-Date '2026-12-10')
    EndTime = (Get-Date '2026-12-15')
} | Where-Object {
    $_.Message -match 'Chrome Remote Desktop|Chromoting'
} | Format-List TimeCreated, Id, Message
```

### Findings

| Indicator | Result |
|---|---|
| Product | Chrome Remote Desktop Host |
| Manufacturer | Google LLC |
| Product Version | 159.0.8154.7 |
| Event ID 1033 | Product Installed |
| Event ID 11707 | Installation Successful |
| Installation Status | 0 - Success |
| Installation Time | 11 December 2026, 00:01:20 |

The successful installation occurred approximately 14 seconds
after the suspicious PowerShell execution.

This provided strong corroborating evidence linking the alert
to legitimate software installation activity.

## 11. Incident Timeline

| Date and Time | Event |
|---|---|
| 9 Dec 2026 - 18:48:15 | Previous application version last observed |
| 11 Dec 2026 - 00:01:06 | Suspicious PowerShell execution |
| 11 Dec 2026 - 00:01:20 | Chrome Remote Desktop installation completed |
| 11 Dec 2026 - 14:40:25 | New application version first observed |
| 14 Dec 2026 | Digital signature verified |
| 14 Dec 2026 | SHA1 hash comparison completed |
| 14 Dec 2026 | Windows Installer events correlated |

## 12. MITRE ATT&CK Mapping

| Technique | Technique ID |
|---|---|
| PowerShell | T1059.001 |
| Msiexec | T1218.007 |

These mappings represent behaviours relevant to the detection
and investigation. They do not establish malicious use of
the identified techniques.

## 13. Final Incident Assessment

| Assessment | Conclusion |
|---|---|
| Likely Root Cause | Chrome Remote Desktop Software Update |
| Classification | Benign Positive |
| Analytical Confidence | High |
| Executable Authenticity | Verified |
| File Hash Comparison | Matched |
| Evidence of Compromise | None Identified During Investigation |
| Remediation | Not Required for the Investigated Event |
| Detection Rule | Retained |

The custom detection rule successfully identified potentially
suspicious PowerShell behaviour.

Multiple independent sources of evidence supported the
conclusion that the activity was associated with legitimate
software installation rather than malicious execution.

The exact MSI custom action was not independently inspected.
Therefore, the causal relationship was assessed with high
confidence rather than absolute certainty.

This classification applies specifically to the 11 December
PowerShell execution. A separately reported alert on 14 December
requires independent verification.

## 14. Detection Tuning Recommendations

The existing custom detection rule should remain enabled.

Broad exclusions for the following indicators are not recommended:

- msiexec.exe
- SYSTEM account
- PowerShell
- ExecutionPolicy Bypass

These indicators may also be associated with malicious activity.

Any future detection tuning should be narrowly scoped and
supported by verified evidence of recurring legitimate behaviour.

## 15. Lessons Learned

- Suspicious PowerShell execution does not automatically
  indicate malicious activity.
- Process ancestry provides important investigative context.
- Digital signatures should be independently verified.
- File hashes can correlate endpoint telemetry with local files.
- Application version changes can support an update hypothesis.
- Windows event logs provide valuable corroborating evidence.
- Missing telemetry does not necessarily indicate an absence
  of activity.
- Security assessments should distinguish facts, assumptions
  and analytical judgements.
- Detection tuning should avoid unnecessary security blind spots.

## 16. Skills Demonstrated

- Security Incident Triage
- Threat Hunting
- Security Operations
- KQL Query Development
- Endpoint Investigation
- PowerShell Analysis
- Process Ancestry Analysis
- Digital Signature Verification
- File Hash Analysis
- Event Log Correlation
- Incident Timeline Reconstruction
- Evidence-Based Security Assessment
- Detection Engineering

---

*This investigation was conducted within an authorised
cybersecurity home lab environment. Internal hostnames,
domain names and sensitive infrastructure information
have been omitted for security and privacy purposes.*
