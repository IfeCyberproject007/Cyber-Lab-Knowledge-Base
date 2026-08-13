<#
.SYNOPSIS
    Performs a basic Microsoft Defender Antivirus health check.

.DESCRIPTION
    Collects key Microsoft Defender Antivirus status information including:
    - Antivirus status
    - Real-time protection
    - Behaviour monitoring
    - Network Inspection System
    - Tamper Protection
    - Security intelligence version
    - Security intelligence update time
    - Defender exclusions

.NOTES
    Intended for defensive security administration and troubleshooting.
    Review before use in production environments.
#>

Write-Host "========================================"
Write-Host " Microsoft Defender Health Check"
Write-Host "========================================"
Write-Host ""

# Check whether the Defender cmdlets are available
if (-not (Get-Command Get-MpComputerStatus -ErrorAction SilentlyContinue)) {
    Write-Host "Microsoft Defender PowerShell cmdlets are not available on this system."
    exit 1
}

# Collect Defender status
$DefenderStatus = Get-MpComputerStatus

Write-Host "---- Defender Protection Status ----"

[PSCustomObject]@{
    ComputerName                = $env:COMPUTERNAME
    AntivirusEnabled            = $DefenderStatus.AntivirusEnabled
    RealTimeProtectionEnabled   = $DefenderStatus.RealTimeProtectionEnabled
    BehaviorMonitorEnabled      = $DefenderStatus.BehaviorMonitorEnabled
    NetworkInspectionEnabled    = $DefenderStatus.NISEnabled
    TamperProtected             = $DefenderStatus.IsTamperProtected
    AntivirusSignatureVersion   = $DefenderStatus.AntivirusSignatureVersion
    SignatureLastUpdated        = $DefenderStatus.AntivirusSignatureLastUpdated
    QuickScanAge                = $DefenderStatus.QuickScanAge
    FullScanAge                 = $DefenderStatus.FullScanAge
} | Format-List

Write-Host ""
Write-Host "---- Defender Service ----"

Get-Service WinDefend -ErrorAction SilentlyContinue |
Select-Object Name, DisplayName, Status, StartType |
Format-Table -AutoSize

Write-Host ""
Write-Host "---- Defender Exclusions ----"

$DefenderPreferences = Get-MpPreference

[PSCustomObject]@{
    ExclusionPath      = $DefenderPreferences.ExclusionPath
    ExclusionProcess   = $DefenderPreferences.ExclusionProcess
    ExclusionExtension = $DefenderPreferences.ExclusionExtension
    ExclusionIPAddress = $DefenderPreferences.ExclusionIpAddress
} | Format-List

Write-Host ""
Write-Host "---- Recent Defender Detections ----"

$Detections = Get-MpThreatDetection -ErrorAction SilentlyContinue |
Sort-Object InitialDetectionTime -Descending |
Select-Object -First 10

if ($Detections) {

    $Detections |
    Select-Object ThreatID,
                  InitialDetectionTime,
                  LastThreatStatusChangeTime,
                  ActionSuccess,
                  Resources |
    Format-List

}
else {

    Write-Host "No recent Defender threat detections were returned."

}

Write-Host ""
Write-Host "---- Health Summary ----"

$Issues = @()

if (-not $DefenderStatus.AntivirusEnabled) {
    $Issues += "Antivirus is disabled"
}

if (-not $DefenderStatus.RealTimeProtectionEnabled) {
    $Issues += "Real-time protection is disabled"
}

if (-not $DefenderStatus.BehaviorMonitorEnabled) {
    $Issues += "Behaviour monitoring is disabled"
}

if (-not $DefenderStatus.NISEnabled) {
    $Issues += "Network Inspection System is disabled"
}

if ($Issues.Count -eq 0) {

    Write-Host "No obvious Defender protection issues detected."

}
else {

    Write-Host "Potential issues identified:"

    foreach ($Issue in $Issues) {
        Write-Host "- $Issue"
    }

}

Write-Host ""
Write-Host "Defender health check completed."