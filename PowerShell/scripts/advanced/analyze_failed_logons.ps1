[CmdletBinding()]
param (
    [ValidateRange(1, 3650)]
    [int]$Days = 14,
    [string]$OutputPath
)

$startTime = (Get-Date).AddDays(-$Days)
$filter = @{
    LogName   = 'Security'
    Id        = 4625
    StartTime = $startTime
}

try {
    # Use terminating errors so the catch block handles log access failures.
    $events = Get-WinEvent -FilterHashtable $filter -ErrorAction Stop
}
catch {
    if ($_.FullyQualifiedErrorId -like 'NoMatchingEventsFound,*') {
        Write-Host "No event 4625 records found in the last $Days days."
    }
    else {
        Write-Host "Could not read the Security log. Check your permissions. Details: $($_.Exception.Message)"
    }
    return
}

if (-not $events) {
    Write-Host "No event 4625 records found in the last $Days days."
    return
}

# Map LogonType codes to readable names.
$logonTypeDescriptions = @{
    '2'  = 'Interactive'
    '3'  = 'Network'
    '4'  = 'Batch'
    '5'  = 'Service'
    '7'  = 'Unlock'
    '8'  = 'Cleartext'
    '9'  = 'NewCredentials'
    '10' = 'RDP'
    '11' = 'CachedInteractive'
}

$report = foreach ($logEvent in $events) {
    # Convert the event XML into an object and read EventData fields by name.
    $xml = [xml]$logEvent.ToXml()
    $data = @{}
    foreach ($entry in $xml.Event.EventData.Data) {
        $data[$entry.Name] = $entry.InnerText
    }

    $rawLogonType = $data['LogonType']
    $logonDescription = if ($logonTypeDescriptions.ContainsKey($rawLogonType)) {
        $logonTypeDescriptions[$rawLogonType]
    }
    else {
        'Other'
    }

    [pscustomobject]@{
        TimeCreated      = $logEvent.TimeCreated
        TargetUserName   = $data['TargetUserName']
        TargetDomainName = $data['TargetDomainName']
        IpAddress        = $data['IpAddress']
        WorkstationName  = $data['WorkstationName']
        LogonType        = $rawLogonType
        LogonTypeDesc    = $logonDescription
        FailureReason    = $data['FailureReason']
        SubStatus        = $data['SubStatus']
    }
}

Write-Host "=== Failed logon attempts (4625) ==="
$report | Format-Table -AutoSize

# If no output path was supplied, create a timestamped filename.
if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $timestamp = Get-Date -Format 'yyyy-MM-dd-HH-mm'
    $fileName = "failed_logons_$timestamp.csv"
    $outputDirectory = Join-Path -Path $PSScriptRoot -ChildPath '../../outputs/reports'
    New-Item -Path $outputDirectory -ItemType Directory -Force | Out-Null
    $resolvedOutputPath = Join-Path -Path $outputDirectory -ChildPath $fileName
}
elseif ([System.IO.Path]::IsPathRooted($OutputPath)) {
    $resolvedOutputPath = $OutputPath
}
else {
    $resolvedOutputPath = Join-Path -Path $PSScriptRoot -ChildPath $OutputPath
}
New-Item -Path (Split-Path -Parent $resolvedOutputPath) -ItemType Directory -Force | Out-Null

try {
    # Protect CSV export with terminating-error behavior.
    $report |
        Export-Csv -LiteralPath $resolvedOutputPath -NoTypeInformation -Encoding UTF8 -ErrorAction Stop
    Write-Host "Report saved to: $resolvedOutputPath"
}
catch {
    Write-Host "Could not save the CSV report: $($_.Exception.Message)"
    return
}

# Exclude empty addresses and "-" before grouping attempt sources.
$ipReport = $report |
    Where-Object {
        -not [string]::IsNullOrWhiteSpace($_.IpAddress) -and
        $_.IpAddress -ne '-'
    } |
    Group-Object -Property IpAddress |
    Sort-Object -Property Count -Descending

Write-Host "`n=== Failed logon count by IP address ==="
if ($ipReport) {
    $ipReport |
        Format-Table @{Name = 'IpAddress'; Expression = { $_.Name }},
                     @{Name = 'Count'; Expression = { $_.Count }} -AutoSize

    # The largest group contains the address and all events from that address.
    $topIpGroup = $ipReport | Select-Object -First 1
    $topIpAddress = $topIpGroup.Name
    $lastAttempt = $report |
        Where-Object { $_.IpAddress -eq $topIpAddress } |
        Sort-Object -Property TimeCreated -Descending |
        Select-Object -First 1

    Write-Host "Most attempts: $topIpAddress ($($topIpGroup.Count))"
    Write-Host "Latest attempt from this address: $($lastAttempt.TimeCreated)"
}
else {
    Write-Host "No non-empty IP addresses found in the event records."
}
