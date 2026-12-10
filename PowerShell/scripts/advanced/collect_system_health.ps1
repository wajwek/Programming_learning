[CmdletBinding()]
param (
    [string]$DriveLetter = 'C',
    [string]$CsvPath = (Join-Path -Path $PSScriptRoot -ChildPath '../../outputs/reports/system_health.csv'),
    [string]$JsonPath = (Join-Path -Path $PSScriptRoot -ChildPath '../../outputs/reports/system_health.json')
)

<#
.SYNOPSIS
Collects current Windows system-health metrics.

.DESCRIPTION
The function collects CPU load, RAM usage, disk status, the number of running
services, and the effective script execution policy.

.PARAMETER DriveLetter
Drive letter to inspect. The default is drive C.

.EXAMPLE
Get-SystemHealth
Displays the current system-health metrics.

.EXAMPLE
Get-SystemHealth -DriveLetter 'D' | Format-List
Displays metrics for drive D.
#>
function Get-SystemHealth {
    param (
        [string]$DriveLetter = 'C'
    )

    # Collect and average CPU load across all processors.
    $processorInfo = Get-CimInstance -ClassName Win32_Processor -ErrorAction Stop
    $cpuUsage = [math]::Round(
        (($processorInfo | Measure-Object -Property LoadPercentage -Average).Average),
        2
    )

    # Collect memory values and convert KB to GB.
    $memoryInfo = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
    $totalMemoryGB = [math]::Round(($memoryInfo.TotalVisibleMemorySize / 1MB), 2)
    $freeMemoryGB = [math]::Round(($memoryInfo.FreePhysicalMemory / 1MB), 2)
    $usedMemoryGB = [math]::Round((($memoryInfo.TotalVisibleMemorySize - $memoryInfo.FreePhysicalMemory) / 1MB), 2)
    $memoryUsagePercent = [math]::Round((($memoryInfo.TotalVisibleMemorySize - $memoryInfo.FreePhysicalMemory) * 100 / $memoryInfo.TotalVisibleMemorySize), 2)

    # Collect capacity and free space for the selected drive.
    $normalizedDrive = $DriveLetter.TrimEnd(':')
    $drive = Get-PSDrive -Name $normalizedDrive -ErrorAction Stop
    $usedDiskGB = [math]::Round((($drive.Used) / 1GB), 2)
    $freeDiskGB = [math]::Round((($drive.Free) / 1GB), 2)
    $totalDiskGB = $usedDiskGB + $freeDiskGB
    $freeDiskPercent = if ($totalDiskGB -gt 0) {
        [math]::Round(($freeDiskGB * 100 / $totalDiskGB), 2)
    }
    else {
        0
    }

    # Count services currently running.
    $runningServicesCount = (
        Get-Service -ErrorAction Stop |
            Where-Object { $_.Status -eq 'Running' }
    ).Count

    # Read the effective script execution policy.
    $executionPolicy = Get-ExecutionPolicy
    if ($executionPolicy -in @([Microsoft.PowerShell.ExecutionPolicy]::Bypass,
                               [Microsoft.PowerShell.ExecutionPolicy]::Unrestricted)) {
        Write-Warning "Execution policy $executionPolicy lowers protection against unsigned scripts."
    }

    # Return one object containing all metrics.
    [pscustomobject]@{
        Timestamp            = Get-Date
        CPU_LoadPercent      = $cpuUsage
        TotalRAM_GB          = $totalMemoryGB
        FreeRAM_GB           = $freeMemoryGB
        UsedRAM_GB           = $usedMemoryGB
        RAM_UsagePercent     = $memoryUsagePercent
        DriveLetter          = $normalizedDrive
        UsedDisk_GB          = $usedDiskGB
        FreeDisk_GB          = $freeDiskGB
        FreeDiskPercent      = $freeDiskPercent
        RunningServicesCount = $runningServicesCount
        ExecutionPolicy      = $executionPolicy.ToString()
    }
}

Write-Host "=== Current system-health metrics ==="
$health = Get-SystemHealth -DriveLetter $DriveLetter
$health | Format-List

# Append the current measurement to CSV using a resolved path.
if ([System.IO.Path]::IsPathRooted($CsvPath)) {
    $resolvedCsvPath = $CsvPath
}
else {
    $resolvedCsvPath = Join-Path -Path $PSScriptRoot -ChildPath $CsvPath
}
New-Item -Path (Split-Path -Parent $resolvedCsvPath) -ItemType Directory -Force | Out-Null
$health | Export-Csv -LiteralPath $resolvedCsvPath -Append -NoTypeInformation -Encoding UTF8
Write-Host "Measurement appended to: $resolvedCsvPath"

# Save the current system state to JSON.
if ([System.IO.Path]::IsPathRooted($JsonPath)) {
    $resolvedJsonPath = $JsonPath
}
else {
    $resolvedJsonPath = Join-Path -Path $PSScriptRoot -ChildPath $JsonPath
}
New-Item -Path (Split-Path -Parent $resolvedJsonPath) -ItemType Directory -Force | Out-Null
$health | ConvertTo-Json | Set-Content -LiteralPath $resolvedJsonPath -Encoding UTF8
Write-Host "System state saved to: $resolvedJsonPath"
