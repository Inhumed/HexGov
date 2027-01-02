#Requires -Version 5.1
<#
.SYNOPSIS
    One sentence on what this script does.

.DESCRIPTION
    A short paragraph on what the script does, what it changes and what it returns.

.PARAMETER SourcePath
    Folder to read files from.

.PARAMETER DestinationPath
    Folder to copy files to.

.EXAMPLE
    .\Copy-ReportFile.ps1 -SourcePath 'D:\In' -DestinationPath 'D:\Out' -WhatIf
    Shows what would be copied without copying anything.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$SourcePath,

    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$DestinationPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Copy-ReportFile {
    <#
    .SYNOPSIS
        Copies every file in a folder to another folder and returns one result per file.

    .PARAMETER SourcePath
        Folder to read files from.

    .PARAMETER DestinationPath
        Folder to copy files to.

    .EXAMPLE
        Copy-ReportFile -SourcePath 'D:\In' -DestinationPath 'D:\Out'
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$SourcePath,

        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$DestinationPath
    )

    if (-not (Test-Path -Path $SourcePath -PathType Container)) {
        throw "Source folder not found: $SourcePath"
    }

    # Filter with Where-Object instead of -File: -File is a provider parameter that Pester mocks can't see.
    $files = Get-ChildItem -Path $SourcePath | Where-Object { -not $_.PSIsContainer }

    foreach ($file in $files) {
        $target = Join-Path -Path $DestinationPath -ChildPath $file.Name
        # Copy under a temporary name first, so the final name never holds half a file.
        $partialTarget = "$target.partial"
        $status = 'Skipped'

        if ($PSCmdlet.ShouldProcess($target, 'Copy file')) {
            try {
                Copy-Item -LiteralPath $file.FullName -Destination $partialTarget
                Move-Item -LiteralPath $partialTarget -Destination $target -Force
                $status = 'Copied'
            } catch {
                # Keep going so one locked file doesn't stop the whole batch.
                Write-Warning "Could not copy $($file.Name): $($_.Exception.Message)"
                # There may be no partial file, for example when the source was locked.
                Remove-Item -LiteralPath $partialTarget -Force -ErrorAction SilentlyContinue
                $status = 'Failed'
            }
        }

        Write-Verbose "$($file.Name): $status"
        [PSCustomObject]@{
            Name = $file.Name
            Target = $target
            Status = $status
        }
    }
}

# Run only when executed, not when dot-sourced by tests.
# Exit codes follow logging-standards rule 8: 0 done, 1 finished with problems, 2 could not run.
if ($MyInvocation.InvocationName -ne '.') {
    try {
        $results = @(Copy-ReportFile -SourcePath $SourcePath -DestinationPath $DestinationPath)
        $results
        if (@($results | Where-Object { $_.Status -eq 'Failed' }).Count -gt 0) { exit 1 }
        exit 0
    } catch {
        Write-Error -Message $_.Exception.Message -ErrorAction Continue
        exit 2
    }
}
