<#
.SYNOPSIS
    Collects selected Windows security events for investigation.

.DESCRIPTION
    Retrieves important Windows Security log events including:
    - Successful logons
    - Failed logons
    - Privileged logons
    - Process creation
    - User account creation
    - Group membership changes
    - Account lockouts

    Results are displayed and can also be exported to CSV.

.NOTES
    Intended for defensive security administration and incident investigation.
    Some events depend on Windows audit policy configuration.
#>

Write-Host "========================================"
Write-Host " Windows Security Event Collection"
Write-Host "========================================"
Write-Host ""

$StartTime = (Get-Date).AddDays(-1)

Write-Host "Collection window:"
Write-Host "$StartTime  -->  $(Get-Date)"
Write-Host ""

# Event IDs to collect
$EventIDs = @{
    4624 = "Successful Logon"
    4625 = "Failed Logon"
    4672 = "Special Privileges Assigned"
    4688 = "Process Creation"
    4720 = "User Account Created"
    4732 = "Member Added to Local Group"
    4733 = "Member Removed from Local Group"
    4740 = "Account Locked Out"
}

$Results = @()

foreach ($EventID in $EventIDs.Keys) {

    Write-Host "Collecting Event ID $EventID - $($EventIDs[$EventID])"

    try {

        $Events = Get-WinEvent `
            -FilterHashtable @{
                LogName   = "Security"
                Id        = $EventID
                StartTime = $StartTime
            } `
            -ErrorAction Stop

        foreach ($Event in $Events) {

            $Results += [PSCustomObject]@{
                TimeCreated    = $Event.TimeCreated
                EventID        = $Event.Id
                EventType      = $EventIDs[$EventID]
                MachineName    = $Event.MachineName
                ProviderName   = $Event.ProviderName
                RecordId       = $Event.RecordId
                Message        = $Event.Message
            }

        }

    }
    catch {

        Write-Host "No events returned for Event ID $EventID or access was denied."

    }

}

Write-Host ""
Write-Host "---- Security Events Collected ----"

if ($Results.Count -gt 0) {

    $Results |
    Sort-Object TimeCreated -Descending |
    Select-Object TimeCreated,
                  EventID,
                  EventType,
                  MachineName |
    Format-Table -AutoSize

}
else {

    Write-Host "No matching Security events were collected."

}

Write-Host ""
Write-Host "---- Event Count by Type ----"

if ($Results.Count -gt 0) {

    $Results |
    Group-Object EventID, EventType |
    Sort-Object Count -Descending |
    Select-Object Count, Name |
    Format-Table -AutoSize

}

Write-Host ""
Write-Host "---- Recent Failed Logons ----"

$FailedLogons = $Results |
Where-Object EventID -eq 4625 |
Sort-Object TimeCreated -Descending |
Select-Object -First 20

if ($FailedLogons) {

    $FailedLogons |
    Select-Object TimeCreated,
                  EventID,
                  MachineName |
    Format-Table -AutoSize

}
else {

    Write-Host "No failed logons identified in the collection window."

}

Write-Host ""
Write-Host "---- Recent Successful Logons ----"

$SuccessfulLogons = $Results |
Where-Object EventID -eq 4624 |
Sort-Object TimeCreated -Descending |
Select-Object -First 20

if ($SuccessfulLogons) {

    $SuccessfulLogons |
    Select-Object TimeCreated,
                  EventID,
                  MachineName |
    Format-Table -AutoSize

}
else {

    Write-Host "No successful logons identified in the collection window."

}

Write-Host ""
Write-Host "---- Recent Account Changes ----"

$AccountChanges = $Results |
Where-Object {
    $_.EventID -in @(4720,4732,4733,4740)
} |
Sort-Object TimeCreated -Descending

if ($AccountChanges) {

    $AccountChanges |
    Select-Object TimeCreated,
                  EventID,
                  EventType,
                  MachineName |
    Format-Table -AutoSize

}
else {

    Write-Host "No matching account-management events identified."

}

Write-Host ""
Write-Host "---- Export Option ----"

$ExportDirectory = "C:\Temp\SecurityEvents"

if (-not (Test-Path $ExportDirectory)) {

    New-Item `
        -ItemType Directory `
        -Path $ExportDirectory `
        -Force |
    Out-Null

}

$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"

$CsvPath = Join-Path `
    $ExportDirectory `
    "SecurityEvents_$Timestamp.csv"

if ($Results.Count -gt 0) {

    $Results |
    Sort-Object TimeCreated |
    Export-Csv `
        -Path $CsvPath `
        -NoTypeInformation `
        -Encoding UTF8

    Write-Host "Security events exported to:"
    Write-Host $CsvPath

}
else {

    Write-Host "Nothing was exported because no events were collected."

}

Write-Host ""
Write-Host "Security event collection completed."