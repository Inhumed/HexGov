#Requires -Version 5.1
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0'; MaximumVersion = '5.99.99' }
<#
.SYNOPSIS
    Pester 5 tests for Copy-ReportFile.ps1. Save as tests\Copy-ReportFile.Tests.ps1.
#>

BeforeAll {
    # Dot-source so the functions load without running the script.
    . (Join-Path -Path $PSScriptRoot -ChildPath '..\Copy-ReportFile.ps1') -SourcePath 'unused' -DestinationPath 'unused'
}

Describe 'Copy-ReportFile' {
    BeforeEach {
        # Mock every external call so tests never touch real files. TestDrive: is a Pester sandbox drive.
        Mock Test-Path { $true }
        Mock Get-ChildItem {
            [PSCustomObject]@{ Name = 'a.csv'; PSIsContainer = $false; FullName = 'TestDrive:\In\a.csv' }
            [PSCustomObject]@{ Name = 'b.csv'; PSIsContainer = $false; FullName = 'TestDrive:\In\b.csv' }
            [PSCustomObject]@{ Name = 'Archive'; PSIsContainer = $true; FullName = 'TestDrive:\In\Archive' }
        }
        Mock Copy-Item { }
    }

    Context 'Normal input' {
        It 'copies each file and reports it as Copied' {
            $result = Copy-ReportFile -SourcePath 'TestDrive:\In' -DestinationPath 'TestDrive:\Out'

            $result.Count | Should -Be 2
            $result.Status | Should -Not -Contain 'Failed'
            Should -Invoke Copy-Item -Times 2 -Exactly
        }

        It 'copies each file to the destination folder' {
            $expectedTarget = Join-Path -Path 'TestDrive:\Out' -ChildPath 'a.csv'

            Copy-ReportFile -SourcePath 'TestDrive:\In' -DestinationPath 'TestDrive:\Out'

            Should -Invoke Copy-Item -Times 1 -Exactly -ParameterFilter {
                $Path -eq 'TestDrive:\In\a.csv' -and $Destination -eq $expectedTarget
            }
        }

        It 'skips subfolders' {
            $result = Copy-ReportFile -SourcePath 'TestDrive:\In' -DestinationPath 'TestDrive:\Out'

            $result.Name | Should -Not -Contain 'Archive'
        }

        It 'copies nothing with -WhatIf' {
            $result = Copy-ReportFile -SourcePath 'TestDrive:\In' -DestinationPath 'TestDrive:\Out' -WhatIf

            $result.Status | Should -Not -Contain 'Copied'
            Should -Invoke Copy-Item -Times 0 -Exactly
        }
    }

    Context 'Bad input' {
        It 'throws when the source folder is missing' {
            Mock Test-Path { $false }

            { Copy-ReportFile -SourcePath 'TestDrive:\Missing' -DestinationPath 'TestDrive:\Out' } |
                Should -Throw '*not found*'
        }

        It 'rejects an empty path' {
            { Copy-ReportFile -SourcePath '' -DestinationPath 'TestDrive:\Out' } | Should -Throw
        }
    }

    Context 'Failure path' {
        It 'marks a file Failed and continues when a copy fails' {
            Mock Copy-Item { throw 'File is locked' } -ParameterFilter { $Path -eq 'TestDrive:\In\a.csv' }
            Mock Write-Warning { }

            $result = Copy-ReportFile -SourcePath 'TestDrive:\In' -DestinationPath 'TestDrive:\Out'

            ($result | Where-Object Name -eq 'a.csv').Status | Should -Be 'Failed'
            ($result | Where-Object Name -eq 'b.csv').Status | Should -Be 'Copied'
            Should -Invoke Write-Warning -Times 1 -Exactly
        }
    }
}

Describe 'Copy-ReportFile.ps1 exit codes' {
    BeforeAll {
        # The script ends with exit, so run it in its own process.
        # Mocks don't reach that process: use real files in $TestDrive.
        function Get-ScriptExitCode {
            param([string]$SourcePath, [string]$DestinationPath)

            # Windows PowerShell 5.1 would treat the script's error text as a failure of this test.
            $ErrorActionPreference = 'Continue'
            $scriptPath = Join-Path -Path $PSScriptRoot -ChildPath '..\Copy-ReportFile.ps1'
            $shellPath = (Get-Process -Id $PID).Path
            & $shellPath -NoProfile -File $scriptPath -SourcePath $SourcePath -DestinationPath $DestinationPath *> $null
            $LASTEXITCODE
        }

        $sourcePath = Join-Path -Path $TestDrive -ChildPath 'In'
        $destinationPath = Join-Path -Path $TestDrive -ChildPath 'Out'
        New-Item -Path $sourcePath, $destinationPath -ItemType Directory | Out-Null
        Set-Content -Path (Join-Path -Path $sourcePath -ChildPath 'a.csv') -Value 'fake'
    }

    It 'ends with 0 when every file is copied' {
        Get-ScriptExitCode -SourcePath $sourcePath -DestinationPath $destinationPath | Should -Be 0
        Join-Path -Path $destinationPath -ChildPath 'a.csv' | Should -Exist
    }

    It 'ends with 1 when a copy fails' {
        # The destination folder doesn't exist, so the copy itself fails.
        $missingPath = Join-Path -Path $TestDrive -ChildPath 'Missing'

        Get-ScriptExitCode -SourcePath $sourcePath -DestinationPath $missingPath | Should -Be 1
    }

    It 'ends with 2 when the source folder is missing' {
        $missingPath = Join-Path -Path $TestDrive -ChildPath 'Missing'

        Get-ScriptExitCode -SourcePath $missingPath -DestinationPath $destinationPath | Should -Be 2
    }
}
