param (
    [Parameter(Mandatory = $true)]
    [string]$Source
)

if (-not (Test-Path -Path $Source -PathType Container)) {
    Write-Error "Source directory '$Source' does not exist."
    exit 1
}

$files = Get-ChildItem -Path $Source -Recurse -File -Include "*.txt", "*.log" |
    Sort-Object -Property FullName

# $_ refers to the current file passed through the pipeline.
$report = $files | Select-Object (
    @{Name = "Name"; Expression = { $_.Name } },
    @{Name = "FullPath"; Expression = { $_.FullName } },
    @{Name = "SizeKB"; Expression = { [math]::Round($_.Length / 1KB, 2) } },
    @{Name = "CreationTime"; Expression = { $_.CreationTime } },
    @{Name = "LastWriteTime"; Expression = { $_.LastWriteTime } },
    @{Name = "Attributes"; Expression = { $_.Attributes } })

$outputDirectory = Join-Path -Path $PSScriptRoot -ChildPath "../../outputs/reports"
New-Item -Path $outputDirectory -ItemType Directory -Force | Out-Null
$reportPath = Join-Path -Path $outputDirectory -ChildPath "file_inventory.csv"
$report | Export-Csv -Path $reportPath -NoTypeInformation -Encoding UTF8

$textCount = ($files | Where-Object { $_.Extension -eq ".txt" } | Measure-Object).Count
$logCount = ($files | Where-Object { $_.Extension -eq ".log" } | Measure-Object).Count
$fileCount = $files.Count

$entry = "{0} - files found: {1} (TXT: {2}, LOG: {3})" -f
    (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $fileCount, $textCount, $logCount
$logPath = Join-Path -Path $outputDirectory -ChildPath "file_inventory.log"
Add-Content -Path $logPath -Value $entry -Encoding UTF8

Write-Host "Found .txt files: $textCount"
Write-Host "Found .log files: $logCount"
Write-Host "Report saved to: $reportPath"
