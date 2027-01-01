#Requires -Version 5.1
<#
.SYNOPSIS
    Runs every Pester test in this repo, then lints the PowerShell files.

.DESCRIPTION
    Works the same on GitHub and on your own PC. It changes nothing in the repo.
    The powershell-standards template tests expect their files under other names, so they run from a temporary copy.
    Exit codes: 0 all passed, 1 a test failed or the linter found an error, 2 could not run.
    Linter warnings are listed but do not fail the run. Explain them in the pull request.

.PARAMETER SkipLint
    Runs the tests only.

.EXAMPLE
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tests\Invoke-RepoTest.ps1
#>
[CmdletBinding()]
param(
    [switch]$SkipLint
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Path $PSScriptRoot -Parent
$standards = Join-Path -Path $repoRoot -ChildPath 'skills/powershell-standards'
$stage = Join-Path -Path ([System.IO.Path]::GetTempPath()) -ChildPath ([guid]::NewGuid().ToString())
$exitCode = 0

try {
    "PowerShell $($PSVersionTable.PSVersion) ($($PSVersionTable.PSEdition))"
    Import-Module -Name Pester -MinimumVersion 5.0.0 -MaximumVersion 5.99.99
    "Pester $((Get-Module -Name Pester).Version)"

    $stageTests = Join-Path -Path $stage -ChildPath 'tests'
    New-Item -Path $stageTests -ItemType Directory -Force | Out-Null
    $template = Join-Path -Path $standards -ChildPath 'template.ps1'
    $templateTests = Join-Path -Path $standards -ChildPath 'template.Tests.ps1'
    Copy-Item -Path $template -Destination (Join-Path -Path $stage -ChildPath 'Copy-ReportFile.ps1')
    Copy-Item -Path $templateTests -Destination (Join-Path -Path $stageTests -ChildPath 'Copy-ReportFile.Tests.ps1')

    $testFiles = Get-ChildItem -Path (Join-Path -Path $repoRoot -ChildPath 'skills') -Filter '*.Tests.ps1' -Recurse |
        Where-Object { $_.FullName -notlike "$standards*" } |
        Select-Object -ExpandProperty FullName
    $result = Invoke-Pester -Path (@($testFiles) + $stageTests) -Output Detailed -PassThru
    if ($result.Result -ne 'Passed') { $exitCode = 1 }

    if (-not $SkipLint) {
        $settings = Join-Path -Path $standards -ChildPath 'PSScriptAnalyzerSettings.psd1'
        # Test files are left out: the 5.1 profile knows only Pester 3.4, so it flags every Pester 5 command.
        $findings = Get-ChildItem -Path $repoRoot -Filter '*.ps1' -Recurse |
            Where-Object { $_.Name -notlike '*.Tests.ps1' } |
            ForEach-Object { Invoke-ScriptAnalyzer -Path $_.FullName -Settings $settings }
        "Linter findings: $(@($findings).Count)"
        foreach ($finding in $findings) {
            "$($finding.Severity) $($finding.ScriptName):$($finding.Line) $($finding.RuleName): $($finding.Message)"
        }
        $lintErrors = @($findings | Where-Object { $_.Severity -in 'Error', 'ParseError' })
        if ($lintErrors.Count -gt 0) { $exitCode = 1 }
    }
} catch {
    Write-Error -Message $_.Exception.Message -ErrorAction Continue
    $exitCode = 2
} finally {
    if (Test-Path -Path $stage) { Remove-Item -Path $stage -Recurse -Force }
}

exit $exitCode
