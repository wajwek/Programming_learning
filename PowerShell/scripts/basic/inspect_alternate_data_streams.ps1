param (
    [Parameter(Mandatory = $true)]
    [string]$FilePath
)

if (-not (Test-Path -LiteralPath $FilePath -PathType Leaf)) {
    Write-Error "File '$FilePath' does not exist."
    exit 1
}

function Get-AlternateDataStreams {
    param (
        [string]$File
    )
    # List the file streams and exclude the default :$DATA stream.
    Get-Item -LiteralPath $File -Stream * |
        Where-Object { $_.Stream -ne ':$DATA' }
}

Write-Host "Alternate data streams before the change:"
$streamsBefore = @(Get-AlternateDataStreams -File $FilePath)
if ($streamsBefore.Count -eq 0) {
    Write-Host "No alternate data streams found."
}
else {
    $streamsBefore | Select-Object Stream, Length | Format-Table -AutoSize
}

$streamsToAdd = @(
    [pscustomobject]@{
        Name = "Zone.Identifier"
        Content = "[ZoneTransfer]`r`nZoneId=3" # The backtick is PowerShell's escape character.
    }
    [pscustomobject]@{
        Name = "Investigation"
        Content = "Case 32/2026"
    }
    [pscustomobject]@{
        Name = "Department"
        Content = "Security / SOC"
    }
)

$streamsToAdd | ForEach-Object {
    Set-Content `
        -LiteralPath "${FilePath}:$($_.Name)" `
        -Value $_.Content `
        -Encoding UTF8
}

Write-Host "`nAlternate data streams after the change:"
$streamsAfter = @(Get-AlternateDataStreams -File $FilePath)
$streamsAfter | Select-Object Stream, Length | Format-Table -AutoSize

Write-Host "Stream contents:"
$streamsAfter | ForEach-Object {
    Write-Host "`n[$($_.Stream)]"
    Get-Content -LiteralPath "${FilePath}:$($_.Stream)"
}
