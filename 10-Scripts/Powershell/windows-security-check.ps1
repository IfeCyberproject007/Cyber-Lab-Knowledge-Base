<#
.SYNOPSIS
    Performs a basic Windows security posture check.

.DESCRIPTION
    Reviews several local Windows security controls and indicators including:
    - Microsoft Defender status
    - Windows Firewall profiles
    - Defender exclusions
    - Local administrator membership
    - Recent failed logons
    - Recent account lockouts
    - Recent process creation events
    - Basic system information

.NOTES
    This script is intended for defensive security administration,
    troubleshooting, and lab use.

    It is not a complete security audit.
#>

Write-Host "========================================"
Write-Host " Windows Security Check"
Write-Host "========================================"
Write-Host ""

# ------------------------------------------------------------
# System Information
# ------------------------------------------------------------

Write-Host "---- System Information ----"

$OS = Get-CimInstance Win32_OperatingSystem
$Computer = Get-CimInstance Win32_ComputerSystem

[PSCustomObject]@{
    ComputerName = $env:COMPUTERNAME
    CurrentUser  = $env:USERNAME
    Domain       = $Computer.Domain
    OS           = $OS.Caption
    Version      = $OS.Version
    Build        = $OS.BuildNumber
    LastBoot     = $OS.LastBootUpTime
} | Format-List

# ------------------------------------------------------------
# Microsoft Defender
# ------------------------------------------------------------

Write-Host ""
Write-Host "---- Microsoft Defender ----"

if (Get-Command Get-MpComputerStatus -ErrorAction SilentlyContinue) {

    $Defender = Get-MpComputerStatus

    [PSCustomObject]@{
        AntivirusEnabled          = $Defender.AntivirusEnabled
        RealTimeProtectionEnabled = $Defender.RealTimeProtectionEnabled
        BehaviorMonitorEnabled    = $Defender.BehaviorMonitorEnabled
        NISEnabled                = $Defender.NISEnabled
        TamperProtected           = $Defender.IsTamperProtected
        SignatureVersion          = $Defender.AntivirusSignatureVersion
        SignatureLastUpdated      = $Defender.AntivirusSignatureLastUpdated
    } | Format-List

}
else {

    Write-Host "Microsoft Defender PowerShell cmdlets are unavailable."

}

# ------------------------------------------------------------
# Defender Exclusions
# ------------------------------------------------------------

Write-Host ""
Write-Host "---- Defender Exclusions ----"

if (Get-Command Get-MpPreference -ErrorAction SilentlyContinue) {

    $Preference = Get-MpPreference

    [PSCustomObject]@{
        ExclusionPath      = $Preference.ExclusionPath
        ExclusionProcess   = $Preference.ExclusionProcess
        ExclusionExtension = $Preference.ExclusionExtension
        ExclusionIPAddress = $Preference.ExclusionIpAddress
    } | Format-List

}
else {

    Write-Host "Unable to retrieve Defender preferences."

}

# ------------------------------------------------------------
# Windows Firewall
# ------------------------------------------------------------

Write-Host ""
Write-Host "---- Windows Firewall Profiles ----"

Get-NetFirewallProfile |
Select-Object Name,
              Enabled,
              DefaultInboundAction,
              DefaultOutboundAction |
Format-Table -AutoSize

# ------------------------------------------------------------
# Local Administrators
# ------------------------------------------------------------

Write-Host ""
Write-Host "---- Local Administrators ----"

try {

    Get-LocalGroupMember `
        -Group "Administrators" `
        -ErrorAction Stop |
    Select-Object Name,
                  ObjectClass,
                  PrincipalSource |
    Format-Table -AutoSize

}
catch {

    Write-Host "Unable to retrieve local Administrators group membership."

}

# ------------------------------------------------------------
# Local Users
# ------------------------------------------------------------

Write-Host ""
Write-Host "---- Local User Accounts ----"

try {

    Get-LocalUser |
    Select-Object Name,
                  Enabled,
                  LastLogon,
                  PasswordRequired,
                  PasswordExpires |
    Format-Table -AutoSize

}
catch {

    Write-Host "Unable to retrieve local users."

}

# ------------------------------------------------------------
# Failed Logons
# ------------------------------------------------------------

Write-Host ""
Write-Host "---- Recent Failed Logons (4625) ----"

try {

    Get-WinEvent `
        -FilterHashtable @{
            LogName   = "Security"
            Id        = 4625
            StartTime = (Get-Date).AddDays(-1)
        } `
        -ErrorAction Stop |
    Select-Object -First 20 `
        TimeCreated,
        Id,
        MachineName |
    Format-Table -AutoSize

}
catch {

    Write-Host "No failed logon events returned or Security log access denied."

}

# ------------------------------------------------------------
# Account Lockouts
# ------------------------------------------------------------

Write-Host ""
Write-Host "---- Recent Account Lockouts (4740) ----"

try {

    Get-WinEvent `
        -FilterHashtable @{
            LogName   = "Security"
            Id        = 4740
            StartTime = (Get-Date).AddDays(-7)
        } `
        -ErrorAction Stop |
    Select-Object -First 20 `
        TimeCreated,
        Id,
        MachineName |
    Format-Table -AutoSize

}
catch {

    Write-Host "No account lockout events returned or Security log access denied."

}

# ------------------------------------------------------------
# Process Creation
# ------------------------------------------------------------

Write-Host ""
Write-Host "---- Recent Process Creation Events (4688) ----"

try {

    Get-WinEvent `
        -FilterHashtable @{
            LogName   = "Security"
            Id        = 4688
            StartTime = (Get-Date).AddHours(-6)
        } `
        -ErrorAction Stop |
    Select-Object -First 20 `
        TimeCreated,
        Id,
        MachineName |
    Format-Table -AutoSize

}
catch {

    Write-Host "No 4688 events returned or process creation auditing is unavailable."

}

# ------------------------------------------------------------
# PowerShell Operational Events
# ------------------------------------------------------------

Write-Host ""
Write-Host "---- Recent PowerShell Script Block Events (4104) ----"

try {

    Get-WinEvent `
        -FilterHashtable @{
            LogName   = "Microsoft-Windows-PowerShell/Operational"
            Id        = 4104
            StartTime = (Get-Date).AddHours(-24)
        } `
        -ErrorAction Stop |
    Select-Object -First 20 `
        TimeCreated,
        Id,
        LevelDisplayName |
    Format-Table -AutoSize

}
catch {

    Write-Host "No Script Block Logging events returned."

}

# ------------------------------------------------------------
# Defender Threat Detections
# ------------------------------------------------------------

Write-Host ""
Write-Host "---- Recent Defender Threat Detections ----"

if (Get-Command Get-MpThreatDetection -ErrorAction SilentlyContinue) {

    $Detections = Get-MpThreatDetection `
        -ErrorAction SilentlyContinue |
    Sort-Object InitialDetectionTime -Descending |
    Select-Object -First 10

    if ($Detections) {

        $Detections |
        Select-Object ThreatID,
                      InitialDetectionTime,
                      ActionSuccess,
                      Resources |
        Format-List

    }
    else {

        Write-Host "No recent Defender detections returned."

    }

}

# ------------------------------------------------------------
# Security Summary
# ------------------------------------------------------------

Write-Host ""
Write-Host "---- Security Summary ----"

$Issues = @()

if ($Defender) {

    if (-not $Defender.AntivirusEnabled) {
        $Issues += "Microsoft Defender Antivirus is disabled"
    }

    if (-not $Defender.RealTimeProtectionEnabled) {
        $Issues += "Defender real-time protection is disabled"
    }

    if (-not $Defender.BehaviorMonitorEnabled) {
        $Issues += "Defender behaviour monitoring is disabled"
    }

}

$FirewallProfiles = Get-NetFirewallProfile

foreach ($Profile in $FirewallProfiles) {

    if (-not $Profile.Enabled) {
        $Issues += "Windows Firewall profile disabled: $($Profile.Name)"
    }

}

if ($Issues.Count -eq 0) {

    Write-Host "No obvious high-level security configuration issues detected."

}
else {

    Write-Host "Potential issues identified:"

    foreach ($Issue in $Issues) {
        Write-Host "- $Issue"
    }

}

Write-Host ""
Write-Host "Windows security check completed."