[CmdletBinding()]
param (
    [ValidateRange(1, 3650)]
    [int]$Days = 7,
    [string]$OutputPath = (Join-Path -Path $PSScriptRoot -ChildPath '../../outputs/reports/application_events.csv')
)

# Set the time boundary and retrieve errors and warnings.
$startTime = (Get-Date).AddDays(-$Days)
$filter = @{
    LogName   = 'Application'
    StartTime = $startTime
    Level     = 2, 3
}

try {
    $events = Get-WinEvent -FilterHashtable $filter -ErrorAction Stop
}
catch {
    Write-Host "Could not read the Application log: $($_.Exception.Message)"
    return
}

if (-not $events) {
    Write-Host "No errors or warnings found in the last $Days days."
    return
}

# Build a report from standard event fields and clean the message text.
$report = foreach ($logEvent in $events) {
    $levelName = if ($logEvent.Level -eq 2) { 'Error' } else { 'Warning' }
    $message = $logEvent.Message

    $relatedFile = '-'
    # $Matches stores the -match result and provides the first related filename.
    if ($message -match '(?i)[\w.-]+\.(?:exe|dll)(?![\w.])') {
        $relatedFile = $Matches[0]
    }
    #(?i) - match without case sensitivity.
    #[\w.-]+ - match one or more valid filename characters.
    #\. - match a literal dot.
    #(?:exe|dll) - match either exe or dll without creating a capture group.
    #(?![\w.]) - ensure the filename does not continue with another word character or dot.
    [pscustomobject]@{
        TimeCreated  = $logEvent.TimeCreated
        ProviderName = $logEvent.ProviderName
        EventID      = $logEvent.Id
        Level        = $levelName
        RelatedFile  = $relatedFile
        Message      = ($message -replace "`r?`n", ' ') # Keep the message on one line.
    }
}

Write-Host "=== Application event report ==="
$report | Format-Table -AutoSize

# Resolve the output path and save the CSV report.
if ([System.IO.Path]::IsPathRooted($OutputPath)) {
    $resolvedOutputPath = $OutputPath
}
else {
    $resolvedOutputPath = Join-Path -Path $PSScriptRoot -ChildPath $OutputPath
}
New-Item -Path (Split-Path -Parent $resolvedOutputPath) -ItemType Directory -Force | Out-Null

try {
    $report |
        Export-Csv -LiteralPath $resolvedOutputPath -NoTypeInformation -Encoding UTF8 -ErrorAction Stop
    Write-Host "Report saved to: $resolvedOutputPath"
}
catch {
    Write-Host "Could not save the CSV report: $($_.Exception.Message)"
}

Write-Host "`n=== Event count by provider ==="
$report |
    Group-Object -Property ProviderName |
    Sort-Object -Property Count -Descending |
    Format-Table @{Name = 'ProviderName'; Expression = { $_.Name }},
                 @{Name = 'Count'; Expression = { $_.Count }} -AutoSize

Write-Host "`n=== Event count by level ==="
$report |
    Group-Object -Property Level |
    Sort-Object -Property Count -Descending |
    Format-Table @{Name = 'Level'; Expression = { $_.Name }},
                 @{Name = 'Count'; Expression = { $_.Count }} -AutoSize
