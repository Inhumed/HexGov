#Requires -Version 5.1
#Requires -Modules @{ ModuleName = 'Pester'; ModuleVersion = '5.0.0'; MaximumVersion = '5.99.99' }
<#
.SYNOPSIS
    Pester 5 tests for template-wizard.ps1. They cover everything except the window itself, which a person must open.
    Keep the files together, or change the paths below. Not using the C# version: delete its tests.
#>

BeforeAll {
    # Dot-source so the functions load without opening the window.
    . (Join-Path -Path $PSScriptRoot -ChildPath 'template-wizard.ps1')
    $script:XamlPath = Join-Path -Path $PSScriptRoot -ChildPath 'template-wizard.xaml'

    function Get-Luminance {
        param([string]$Color)
        # The WCAG formula: each channel is made linear, then weighted by how bright the eye sees it.
        $channels = foreach ($start in 1, 3, 5) {
            $value = [Convert]::ToInt32($Color.Substring($start, 2), 16) / 255
            if ($value -le 0.04045) { $value / 12.92 } else { [Math]::Pow(($value + 0.055) / 1.055, 2.4) }
        }
        0.2126 * $channels[0] + 0.7152 * $channels[1] + 0.0722 * $channels[2]
    }

    function Get-Contrast {
        param([string]$First, [string]$Second)
        $light, $dark = @((Get-Luminance $First), (Get-Luminance $Second)) | Sort-Object -Descending
        ($light + 0.05) / ($dark + 0.05)
    }

    function Get-TestChoice {
        param([string]$Location, [string[]]$Subfolders = @('Docs'), [bool]$AddReadme = $true)
        [PSCustomObject]@{
            Name = 'Sample'; Location = $Location; Subfolders = $Subfolders; AddReadme = $AddReadme; Description = ''
        }
    }
}

Describe 'Theme colors' {
    It 'keeps <Name> readable in <Theme>' -ForEach @(
        foreach ($theme in 'Light', 'Dark') {
            foreach ($name in 'Text', 'Muted', 'Success', 'Warning', 'Error', 'Info') {
                @{ Theme = $theme; Name = $name }
            }
        }
    ) {
        $colors = $script:ThemeColors[$Theme]
        Get-Contrast $colors[$Name] $colors.Window | Should -BeGreaterOrEqual 4.5
        Get-Contrast $colors[$Name] $colors.Surface | Should -BeGreaterOrEqual 4.5
    }

    It 'keeps controls, buttons and icons visible in <_>' -ForEach 'Light', 'Dark' {
        $colors = $script:ThemeColors[$_]
        Get-Contrast $colors.OnAccent $colors.Accent | Should -BeGreaterOrEqual 4.5
        Get-Contrast $colors.ControlBorder $colors.Window | Should -BeGreaterOrEqual 3
        Get-Contrast $colors.Accent $colors.Window | Should -BeGreaterOrEqual 3
        foreach ($state in 'Success', 'Warning', 'Error', 'Info') {
            Get-Contrast $colors.OnStatus $colors[$state] | Should -BeGreaterOrEqual 3
        }
    }

    It 'defines every color the window uses, in both themes' {
        $xaml = Get-Content -LiteralPath $script:XamlPath -Raw
        $used = [regex]::Matches($xaml, 'DynamicResource (\w+)Brush') | ForEach-Object { $_.Groups[1].Value }
        foreach ($name in ($used | Sort-Object -Unique)) {
            $script:ThemeColors.Light.Keys | Should -Contain $name
            $script:ThemeColors.Dark.Keys | Should -Contain $name
        }
    }

    It 'has no fixed colors in the window' {
        Get-Content -LiteralPath $script:XamlPath -Raw | Should -Not -Match '"#[0-9A-Fa-f]{3,8}"'
    }
}

Describe 'C# version' {
    BeforeAll { $script:CSharp = Get-Content -Path (Join-Path $PSScriptRoot 'template-wizard.cs') -Raw }

    It 'has the same <Theme> colors' -ForEach @(@{ Theme = 'Light' }, @{ Theme = 'Dark' }) {
        $pattern = "(?s)Dictionary<string, string> $Theme = .*?\};"
        $table = [regex]::Match($script:CSharp, $pattern).Value
        $pairs = [regex]::Matches($table, '\{ "(\w+)", "(#\w{6})" \}')
        $pairs.Count | Should -Be $script:ThemeColors[$Theme].Count
        foreach ($pair in $pairs) {
            $name = $pair.Groups[1].Value
            $pair.Groups[2].Value | Should -Be $script:ThemeColors[$Theme][$name] -Because "$name must match"
        }
    }

    It 'has the same icons' {
        foreach ($icon in $script:ResultIcons.Values) {
            $script:CSharp | Should -BeLike "*""$($icon.Shape)""*"
            $script:CSharp | Should -BeLike "*""$($icon.Mark)""*"
        }
    }
}

Describe 'Get-ThemeName' {
    It 'lets high contrast win over the choice' {
        Get-ThemeName -Choice 'Dark' -HighContrast $true | Should -Be 'HighContrast'
    }
    It 'uses the choice when there is one' {
        Get-ThemeName -Choice 'Light' -HighContrast $false | Should -Be 'Light'
    }
    It 'follows Windows for System: setting <Setting> gives <Expected>' -ForEach @(
        @{ Setting = 0; Expected = 'Dark' }
        @{ Setting = 1; Expected = 'Light' }
    ) {
        $value = $Setting
        Mock Get-ItemProperty { [PSCustomObject]@{ AppsUseLightTheme = $value } }
        Get-ThemeName -Choice 'System' -HighContrast $false | Should -Be $Expected
    }
    It 'falls back to Light when Windows has no setting' {
        Mock Get-ItemProperty { }
        Get-ThemeName -Choice 'System' -HighContrast $false | Should -Be 'Light'
    }
}

Describe 'Entry checks' {
    It 'accepts a normal name' { Get-NameProblem -Name 'Monthly Reports' | Should -Be '' }
    It 'rejects the name "<_>"' -ForEach '', '  ', 'a/b', 'what?', 'ends.', 'CON', 'nul.txt', ('x' * 61) {
        Get-NameProblem -Name $_ | Should -Not -Be ''
    }
    It 'finds a missing location' {
        Get-LocationProblem -Location (Join-Path $TestDrive 'nope') | Should -Match 'not found'
        Get-LocationProblem -Location $TestDrive | Should -Be ''
    }
    It 'rejects a relative path and a registry path' {
        Get-LocationProblem -Location 'Reports' | Should -Not -Be ''
        Get-LocationProblem -Location 'HKCU:\Software' | Should -Not -Be ''
    }
    It 'limits the description to 80 characters' {
        Get-DescriptionProblem -Description ('x' * 80) | Should -Be ''
        Get-DescriptionProblem -Description ('x' * 81) | Should -Match '81'
    }
}

Describe 'Get-ErrorCode' {
    It 'returns the code of the innermost exception' {
        $inner = New-Object -TypeName System.UnauthorizedAccessException
        $outer = New-Object -TypeName System.Exception -ArgumentList 'wrapper', $inner
        Get-ErrorCode -Exception $outer | Should -Be '0x80070005'
    }
    It 'returns the Windows number for a program that could not start' {
        $exception = New-Object -TypeName System.ComponentModel.Win32Exception -ArgumentList 2
        Get-ErrorCode -Exception $exception | Should -Be '2'
    }
    It 'returns nothing for a plain throw, because its code says nothing' {
        try { throw 'plain text' } catch { $exception = $_.Exception }
        Get-ErrorCode -Exception $exception | Should -Be ''
    }
}

Describe 'Get-CodeText' {
    It 'calls it an error code only for an error' {
        Get-CodeText -State Error -Code '1603' | Should -Be 'Error code: 1603'
        Get-CodeText -State Warning -Code '3010' | Should -Be 'Code: 3010'
        Get-CodeText -State Error -Code '' | Should -Be ''
    }
}

Describe 'New-ProjectFolder' {
    BeforeEach {
        $script:Folder = Join-Path -Path $TestDrive -ChildPath ([guid]::NewGuid())
        $null = New-Item -Path $script:Folder -ItemType Directory
        $script:Work = @{
            Choice = Get-TestChoice -Location $script:Folder
            Progress = @{ StepText = ''; StepsDone = 0; StepCount = 1; StopRequested = $false }
            LogFile = Join-Path -Path $script:Folder -ChildPath 'test.log'
        }
        $script:Root = Join-Path -Path $script:Folder -ChildPath 'Sample'
    }

    It 'creates everything and reports Success' {
        $result = New-ProjectFolder @script:Work
        $result.State | Should -Be 'Success'
        $result.ExitCode | Should -Be 0
        Join-Path $script:Root 'Docs' | Should -Exist
        Join-Path $script:Root 'README.md' | Should -Exist
        $script:Work.Progress.StepsDone | Should -Be 3
    }

    It 'creates nothing with -WhatIf, but still logs' {
        $result = New-ProjectFolder @script:Work -WhatIf
        $result.State | Should -Be 'Info'
        $script:Root | Should -Not -Exist
        Get-Content $script:Work.LogFile -Raw | Should -Match 'Would create: .*Docs'
    }

    It 'warns and overwrites nothing when the folder is there' {
        $null = New-Item -Path $script:Root -ItemType Directory
        Set-Content -Path (Join-Path $script:Root 'README.md') -Value 'keep me'
        (New-ProjectFolder @script:Work).State | Should -Be 'Warning'
        Get-Content (Join-Path $script:Root 'README.md') | Should -Be 'keep me'
    }

    It 'stops and reports Warning when asked to' {
        $script:Work.Progress.StopRequested = $true
        $result = New-ProjectFolder @script:Work
        $result.State | Should -Be 'Warning'
        $result.ExitCode | Should -Be 1
        $result.Text | Should -Match 'not started 3'
    }

    It 'reports Error with the same code on screen and in the log when the main folder fails' {
        Mock New-Item { throw (New-Object -TypeName System.UnauthorizedAccessException) }
        $result = New-ProjectFolder @script:Work
        $result.State | Should -Be 'Error'
        $result.ExitCode | Should -Be 2
        $result.Code | Should -Be '0x80070005'
        Get-Content $script:Work.LogFile -Raw | Should -Match 'Error code: 0x80070005'
    }

    It 'reports Warning and names the item when only part fails' {
        $null = New-Item -Path $script:Root -ItemType Directory
        Mock New-Item { throw (New-Object -TypeName System.UnauthorizedAccessException) }
        $result = New-ProjectFolder @script:Work
        $result.State | Should -Be 'Warning'
        $result.Text | Should -Match 'Failed: Docs'
        $result.Code | Should -Be '0x80070005'
    }

    It 'still names the failure when the person also stopped' {
        $outcomes = @(
            [PSCustomObject]@{ Path = $script:Root; Status = 'Created'; Code = ''; Problem = '' }
            [PSCustomObject]@{ Path = "$script:Root/Docs"; Status = 'Failed'; Code = '0x80070005'; Problem = 'Denied.' }
        )
        $result = Get-ProjectResult -Outcome $outcomes -ItemCount 4 -Root $script:Root -AlreadyThere $false
        $result.Text | Should -Match 'not started 2.*Failed: Docs. Denied'
        $result.Code | Should -Be '0x80070005'
    }

    It 'reports Error when a file already has the folder name' {
        $null = New-Item -Path $script:Root -ItemType File
        (New-ProjectFolder @script:Work).State | Should -Be 'Error'
    }
}

Describe 'Log' {
    It 'writes one line per event in the shared format' {
        $path = Join-Path -Path $TestDrive -ChildPath 'format.log'
        Write-WizardLog -Path $path -Level Error -Component 'Test' -Message "first`r`nsecond"
        $lines = @(Get-Content -Path $path)
        $lines.Count | Should -Be 1
        $lines[0] | Should -Match '^\d{4}-\d\d-\d\d \d\d:\d\d:\d\d \[Error\] \[Test\] first second$'
    }

    It 'keeps going and remembers the problem when the log cannot be written' {
        Mock Add-Content { throw 'Disk full' }
        Mock Write-Warning { }
        { Write-WizardLog -Path 'x.log' -Component 'Test' -Message 'text' } | Should -Not -Throw
        $script:LogProblem | Should -Be 'Disk full'
    }

    It 'names the file with the date and time' {
        $path = Open-WizardLog -Folder (Join-Path $TestDrive 'logs') -PreviewOnly $false
        Split-Path -Path $path -Leaf | Should -Match '^ProjectFolder-Create-\d{8}_\d{6}\.log$'
        $path | Should -Exist
    }
}
