[CmdletBinding()]
param (
    [string]$LogPath = (Join-Path -Path $PSScriptRoot -ChildPath '../../data/security/app_security_sample.log')
)

# Check that the input file exists.
if (-not (Test-Path -LiteralPath $LogPath -PathType Leaf)) {
    throw "Log file does not exist: $LogPath"
}

Write-Host "=== Incident lines ==="
# Find all lines containing one of the selected keywords.
$incidents = Select-String -LiteralPath $LogPath -Pattern 'ERROR|FAILED|UNAUTHORIZED'
if ($incidents) {
    $incidents |
        Select-Object -Property Filename, LineNumber, Line |
        Format-Table -AutoSize
}
else {
    Write-Host "No incident lines found."
}

Write-Host "`n=== Unique IPv4 addresses ==="
# Read the full file and extract all IPv4 addresses.
$logContent = Get-Content -LiteralPath $LogPath -Raw
$ipMatches = [regex]::Matches(
    $logContent,
    '(?<!\d)(?:\d{1,3}\.){3}\d{1,3}(?!\d)'
        #(?<!\d) - no digit may appear immediately before the match.
        #(?:\d{1,3}\.){3} - three groups of one to three digits followed by a dot.
        #\d{1,3} - the final group of one to three digits.
        #(?!\d) - no digit may appear immediately after the match.
)

$ipReport = $ipMatches |
    ForEach-Object { $_.Value } | # Value extracts the address itself.
    Group-Object |
    Sort-Object -Property Count -Descending

if ($ipReport) {
    $ipReport |
        Select-Object @{Name = 'IPAddress'; Expression = { $_.Name }},
                      @{Name = 'Count'; Expression = { $_.Count }} |
        Format-Table -AutoSize
}
else {
    Write-Host "No IPv4 addresses found."
}

# Save an anonymized copy by replacing IP addresses and then email addresses.
$anonymousContent = $logContent -replace '(?<!\d)(?:\d{1,3}\.){3}\d{1,3}(?!\d)', '[REDACTED_IP]'
$anonymousContent = $anonymousContent -replace '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}', '[REDACTED_EMAIL]'
$outputDirectory = Join-Path -Path $PSScriptRoot -ChildPath '../../outputs/reports'
New-Item -Path $outputDirectory -ItemType Directory -Force | Out-Null
$anonymousPath = Join-Path -Path $outputDirectory -ChildPath 'app_security_anonymized.log'
[System.IO.File]::WriteAllText(
    $anonymousPath,
    $anonymousContent,
    [System.Text.UTF8Encoding]::new($true)
)

Write-Host "`nAnonymized log saved to: $anonymousPath"
