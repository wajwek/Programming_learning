param (
    [Parameter(Mandatory = $true)]
    [string]$WorkingDirectory
)

if (-not (Test-Path -LiteralPath $WorkingDirectory)) {
    New-Item -Path $WorkingDirectory -ItemType Directory | Out-Null
}

if (-not (Test-Path -LiteralPath $WorkingDirectory -PathType Container)) {
    Write-Error "Path '$WorkingDirectory' is not a directory."
    exit 1
}

$fileNames = 1..5 | ForEach-Object { "file-$_.txt" }
$fileNames | ForEach-Object {
    $filePath = Join-Path -Path $WorkingDirectory -ChildPath $_
    Set-Content -Path $filePath -Value "Contents of file $_." -Encoding UTF8
}

$files = $fileNames |
    ForEach-Object { Join-Path -Path $WorkingDirectory -ChildPath $_ } |
    Get-Item -Force

$reportPath = Join-Path -Path $WorkingDirectory -ChildPath "file_attributes.csv"
$files |
    Select-Object (
        @{Name = "Name"; Expression = { $_.Name } },
        @{Name = "FullPath"; Expression = { $_.FullName } },
        @{Name = "SizeKB"; Expression = { [math]::Round($_.Length / 1KB, 2) } },
        @{Name = "CreationTime"; Expression = { $_.CreationTime } },
        @{Name = "LastWriteTime"; Expression = { $_.LastWriteTime } }) |
    Export-Csv -Path $reportPath -NoTypeInformation -Encoding UTF8

$timestompDate = [datetime]::new(2000, 1, 1, 12, 0, 0)
$files | ForEach-Object {
    $_.CreationTime = $timestompDate
    $_.LastWriteTime = $timestompDate
}

$files |
    Select-Object -First 2 |
    ForEach-Object {
        $_.Attributes = $_.Attributes -bor [System.IO.FileAttributes]::Hidden
    }

$hiddenReportPath = Join-Path -Path $WorkingDirectory -ChildPath "hidden_files.txt"
$files |
    Where-Object { $_.Attributes -band [System.IO.FileAttributes]::Hidden } |
    Select-Object Name, FullName, Attributes |
    Format-Table -AutoSize |
    Out-File -FilePath $hiddenReportPath -Encoding UTF8

Write-Host "Files created: $($files.Count)"
Write-Host "CSV report saved to: $reportPath"
Write-Host "Hidden-file report saved to: $hiddenReportPath"
