[CmdletBinding()]
param (
    [string]$ScriptsPath = $PSScriptRoot
)

if (-not (Test-Path -LiteralPath $ScriptsPath -PathType Container)) {
    throw "Script directory does not exist: $ScriptsPath"
}

Write-Host "=== Current-session PATH audit ==="
$pathEntries = @(
    $env:PATH -split ';' |
        ForEach-Object { $_.Trim() } |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
)
$missingPaths = @(
    $pathEntries |
        Where-Object { -not (Test-Path -LiteralPath $_ -PathType Container) }
)

if ($missingPaths.Count -gt 0) {
    Write-Host "Directories missing from PATH:"
    $missingPaths
}
else {
    Write-Host "All directories in PATH exist."
}

$machinePath = [Environment]::GetEnvironmentVariable(
    'PATH',
    [EnvironmentVariableTarget]::Machine
)
$userPath = [Environment]::GetEnvironmentVariable(
    'PATH',
    [EnvironmentVariableTarget]::User
)
$machinePathCount = @(
    $machinePath -split ';' |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
).Count
$userPathCount = @(
    $userPath -split ';' |
        Where-Object { -not [string]::IsNullOrWhiteSpace($_) }
).Count

@(
    [pscustomobject]@{
        Scope          = 'Machine'
        'Path count'   = $machinePathCount
    }
    [pscustomobject]@{
        Scope          = 'User'
        'Path count'   = $userPathCount
    }
) | Format-Table -AutoSize

Write-Host "`n=== Potentially sensitive environment variables ==="
$sensitiveVariableNames = Get-ChildItem -Path Env: |
    Where-Object { $_.Name -match 'KEY|TOKEN|SECRET|PASS' } |
    Select-Object -ExpandProperty Name # Print names only, never variable values.

if ($sensitiveVariableNames) {
    $sensitiveVariableNames | ForEach-Object { Write-Output $_ }
}
else {
    Write-Host "No matching variable names found."
}

Write-Host "`n=== PowerShell script signatures ==="
$scriptFiles = Get-ChildItem -LiteralPath $ScriptsPath -Filter '*.ps1' -File

if (-not $scriptFiles) {
    Write-Host "No .ps1 files found in: $ScriptsPath"
}
else {
    $signatureResults = foreach ($scriptFile in $scriptFiles) {
        $signature = Get-AuthenticodeSignature -FilePath $scriptFile.FullName
        $signerSubject = if ($signature.SignerCertificate) {
            $signature.SignerCertificate.Subject
        }
        else {
            '(not signed)'
        }

        [pscustomobject]@{
            Filename = $scriptFile.Name
            Status   = $signature.Status
            Signer   = $signerSubject
        }
    }

    $signatureResults | Format-Table -Property Filename, Status, Signer -AutoSize
}
