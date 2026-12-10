param (
    [Parameter(Mandatory = $true)]
    [string]$Source,

    [Parameter(Mandatory = $true)]
    [string]$Destination
)

# (2) Check that the source directory exists
if (-not (Test-Path -Path $Source -PathType Container)) {
    Write-Host "Error: source directory '$Source' does not exist." -ForegroundColor Red
    exit 1
}

# (3) Create Text and Logs subdirectories in the destination directory
$textDirectory = Join-Path -Path $Destination -ChildPath "Text"
$logsDirectory = Join-Path -Path $Destination -ChildPath "Logs"

if (-not (Test-Path -Path $textDirectory)) {
    New-Item -Path $textDirectory -ItemType Directory | Out-Null
}
if (-not (Test-Path -Path $logsDirectory)) {
    New-Item -Path $logsDirectory -ItemType Directory | Out-Null
}

# (4) Find and copy .txt and .log files with a "copy-" prefix
$textFiles = Get-ChildItem -Path $Source -Filter "*.txt" -File
$logFiles = Get-ChildItem -Path $Source -Filter "*.log" -File

$textCount = 0
$logCount = 0

foreach ($file in $textFiles) {
    $newName = "copy-" + $file.Name
    Copy-Item -Path $file.FullName -Destination (Join-Path -Path $textDirectory -ChildPath $newName) -Force
    $textCount++
}

foreach ($file in $logFiles) {
    $newName = "copy-" + $file.Name
    Copy-Item -Path $file.FullName -Destination (Join-Path -Path $logsDirectory -ChildPath $newName) -Force
    $logCount++
}

# (5) Print the number of copied files
Write-Host "Copied .txt files: $textCount"
Write-Host "Copied .log files: $logCount"
