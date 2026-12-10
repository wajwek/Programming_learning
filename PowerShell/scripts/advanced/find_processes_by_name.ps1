function Find-ProcessByName {
    param (
        [string]$ProcessPattern
    )
    $processes = @(Get-Process -Name "*$ProcessPattern*" -ErrorAction SilentlyContinue)

    if ($processes.Count -eq 0) {
        Write-Host "No processes match '$ProcessPattern'."
        return
    }

    $details = foreach ($process in $processes) {
        [pscustomobject]@{
            Name       = $process.Name
            PID        = $process.Id
            "RAM (MB)" = [math]::Round($process.WorkingSet / 1MB, 2)
        }
    }

    Write-Host "Processes matching '$ProcessPattern':"
    $details | Format-Table -AutoSize

    $summary = $processes | Measure-Object -Property WorkingSet -Sum -Average
    Write-Host "Summary:"
    [pscustomobject]@{
        "Process count"       = $processes.Count
        "Total usage (MB)"    = [math]::Round($summary.Sum / 1MB, 2)
        "Average usage (MB)"  = [math]::Round($summary.Average / 1MB, 2)
    } | Format-List
}

Find-ProcessByName -ProcessPattern "powershell"
Find-ProcessByName -ProcessPattern "msedge"
Find-ProcessByName -ProcessPattern "svchost"
Find-ProcessByName -ProcessPattern "missing_process"
