#Requires -Version 5.1
<#
.SYNOPSIS
    Shows a wizard that creates a project folder. Copy it as the starting point for any wizard.

.DESCRIPTION
    Save this file as Verb-Noun.ps1 with template-wizard.xaml beside it as Verb-Noun.xaml.
    The pages are Details, Options, Review, Progress and Result. The work runs in the background, so the
    window stays responsive. Every run writes a log. Exit codes: 0 done, 1 finished with problems, 2 failed.

    To build your own wizard, replace the page panels in the XAML and everything in the "This wizard"
    section. Keep the "Shared parts" section as it is, apart from the log function.

.PARAMETER LogFolder
    Folder for the log file. The default is a logs folder beside this script.

.PARAMETER Theme
    Theme to start with: System (the Windows setting), Light or Dark.

.EXAMPLE
    .\Show-ProjectFolderWizard.ps1

.EXAMPLE
    .\Show-ProjectFolderWizard.ps1 -Theme Dark -WhatIf
    Runs every page, but creates nothing and says so.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$LogFolder,

    [ValidateSet('System', 'Light', 'Dark')]
    [string]$Theme = 'System'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# ----- This wizard: replace everything down to "Shared parts" -----

$script:WizardVersion = '1.0.0'
$script:LogNamePrefix = 'ProjectFolder-Create'
$script:ActionLabel = '_Create folder'

# Page names and titles, in order. Add your own steps before Review. Each needs a panel called <name>Page.
$script:Pages = [ordered]@{
    Details = 'Name the folder'
    Options = 'Choose options'
    Review = 'Review your choices'
    Progress = 'Creating the folder'
    Result = 'Result'
}

# The control that gets the keyboard focus on each of your own steps.
$script:FirstControl = @{ Details = 'NameBox'; Options = 'SubfoldersTab' }

# The function that does the work, then every function it calls. They run in the background.
$script:WorkFunctions = @('New-ProjectFolder', 'New-ProjectItem', 'Get-ProjectResult')

function Get-PrerequisiteProblem {
    <#
    .SYNOPSIS
        Says what must be fixed before the first page, or returns an empty string. Check admin rights and
        needed files here.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param()

    return ''
}

function Initialize-WizardPage {
    <#
    .SYNOPSIS
        Sets the starting values of your pages and connects the buttons on them.
    #>
    [CmdletBinding()]
    param()

    $controls = $script:Wizard.Controls
    $controls.LocationBox.Text = [Environment]::GetFolderPath('MyDocuments')
    $controls.BrowseButton.Add_Click({ Select-Location })
}

function Select-Location {
    <#
    .SYNOPSIS
        Opens the Windows folder picker and fills in the location.
    #>
    [CmdletBinding()]
    param()

    $picker = New-Object -TypeName System.Windows.Forms.FolderBrowserDialog
    try {
        $picker.SelectedPath = $script:Wizard.Controls.LocationBox.Text
        if ($picker.ShowDialog() -eq 'OK') { $script:Wizard.Controls.LocationBox.Text = $picker.SelectedPath }
    } finally {
        $picker.Dispose()
    }
}

function Get-NameProblem {
    <#
    .SYNOPSIS
        Says what is wrong with a folder name, or returns an empty string when it is fine.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowEmptyString()][string]$Name)

    if ([string]::IsNullOrWhiteSpace($Name)) { return 'Enter a folder name.' }
    if ($Name.Length -gt 60) { return "Use 60 characters or fewer. This name has $($Name.Length)." }
    # Characters Windows doesn't allow in a file name: \ / : * ? " < > |
    if ($Name -match '[\\/:*?"<>|]') { return 'Remove these characters: \ / : * ? " < > |' }
    if ($Name -match '[. ]$') { return 'Remove the period or space at the end of the name.' }
    # Names Windows keeps for devices, with or without an extension.
    if ($Name -match '^(CON|PRN|AUX|NUL|COM\d|LPT\d)(\.|$)') { return 'Windows reserves this name. Choose another.' }
    return ''
}

function Get-LocationProblem {
    <#
    .SYNOPSIS
        Says what is wrong with the parent folder, or returns an empty string when it is fine.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowEmptyString()][string]$Location)

    if ([string]::IsNullOrWhiteSpace($Location)) { return 'Choose a location.' }
    # .NET checks folders only. Test-Path also accepts registry paths and paths relative to the current folder.
    if (-not ([IO.Path]::IsPathRooted($Location) -and [IO.Directory]::Exists($Location))) {
        return 'This folder was not found. Check the path or choose Browse.'
    }
    return ''
}

function Get-DescriptionProblem {
    <#
    .SYNOPSIS
        Says what is wrong with the description, or returns an empty string when it is fine.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([AllowEmptyString()][string]$Description)

    if ($Description.Length -gt 80) { return "Use 80 characters or fewer. This has $($Description.Length)." }
    return ''
}

function Get-WizardChoice {
    <#
    .SYNOPSIS
        Reads every choice from the window into one object.
    #>
    [CmdletBinding()]
    param()

    $controls = $script:Wizard.Controls
    $subfolders = foreach ($name in 'Docs', 'Scripts', 'Reports') {
        if ($controls["${name}Check"].IsChecked) { $name }
    }
    [PSCustomObject]@{
        Name = $controls.NameBox.Text
        Location = $controls.LocationBox.Text
        Subfolders = @($subfolders)
        AddReadme = [bool]$controls.ReadmeCheck.IsChecked
        Description = $controls.DescriptionBox.Text
    }
}

function Get-ReviewRow {
    <#
    .SYNOPSIS
        Lists every setting for the review page, including the ones left at their defaults.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][PSCustomObject]$Choice)

    $subfolderText = 'None'
    if ($Choice.Subfolders.Count -gt 0) { $subfolderText = $Choice.Subfolders -join ', ' }
    $readmeText = 'No'
    if ($Choice.AddReadme) { $readmeText = 'Yes' }
    $descriptionText = 'None'
    if ($Choice.Description) { $descriptionText = $Choice.Description }

    [PSCustomObject]@{ Setting = 'Folder name'; Value = $Choice.Name }
    [PSCustomObject]@{ Setting = 'Location'; Value = $Choice.Location }
    [PSCustomObject]@{ Setting = 'Subfolders'; Value = $subfolderText }
    [PSCustomObject]@{ Setting = 'Readme file'; Value = $readmeText }
    [PSCustomObject]@{ Setting = 'Description'; Value = $descriptionText }
}

function Test-WizardPage {
    <#
    .SYNOPSIS
        Checks the entries on a page, shows any problem beside its field and returns true when all are fine.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param([Parameter(Mandatory)][string]$Page)

    $controls = $script:Wizard.Controls
    if ($Page -eq 'Details') {
        $nameProblem = Get-NameProblem -Name $controls.NameBox.Text
        $locationProblem = Get-LocationProblem -Location $controls.LocationBox.Text
        # Shown in reverse order, so the focus ends on the first field with a problem.
        Show-FieldProblem -Field 'Location' -Problem $locationProblem
        Show-FieldProblem -Field 'Name' -Problem $nameProblem
        return -not ($nameProblem -or $locationProblem)
    }
    if ($Page -eq 'Options') {
        $problem = Get-DescriptionProblem -Description $controls.DescriptionBox.Text
        if ($problem) {
            # The field may be on a hidden tab, so open that tab and name it.
            $controls.OptionTabs.SelectedItem = $controls.ReadmeTab
            $controls.OptionTabs.UpdateLayout()
            Show-PageMessage -State Error -Heading 'Check the Readme tab' -Text 'The description is too long.'
        }
        Show-FieldProblem -Field 'Description' -Problem $problem
        return -not $problem
    }
    return $true
}

function New-ProjectFolder {
    <#
    .SYNOPSIS
        Creates the folder, its subfolders and the readme, and returns one result for the result page.
        Runs in the background, so it must not touch the window. It reports through the Progress table.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][PSCustomObject]$Choice,
        [Parameter(Mandatory)][hashtable]$Progress,
        [Parameter(Mandatory)][string]$LogFile
    )

    $root = Join-Path -Path $Choice.Location -ChildPath $Choice.Name
    $alreadyThere = Test-Path -LiteralPath $root
    $items = @([PSCustomObject]@{ Path = $root; Type = 'Directory' })
    foreach ($subfolder in $Choice.Subfolders) {
        $items += [PSCustomObject]@{ Path = (Join-Path -Path $root -ChildPath $subfolder); Type = 'Directory' }
    }
    if ($Choice.AddReadme) {
        $items += [PSCustomObject]@{ Path = (Join-Path -Path $root -ChildPath 'README.md'); Type = 'File' }
    }

    $outcomes = @()
    $Progress.StepCount = $items.Count
    foreach ($item in $items) {
        if ($Progress.StopRequested) { break }
        $Progress.StepText = "Creating $(Split-Path -Path $item.Path -Leaf)"
        $outcome = New-ProjectItem -Item $item -Choice $Choice -LogFile $LogFile
        $outcomes += $outcome
        $Progress.StepsDone++
        # Nothing else can work without the main folder.
        if ($item.Path -eq $root -and $outcome.Status -eq 'Failed') { break }
    }
    Get-ProjectResult -Outcome $outcomes -ItemCount $items.Count -Root $root -AlreadyThere $alreadyThere
}

function New-ProjectItem {
    <#
    .SYNOPSIS
        Creates one folder or the readme, logs it and returns Created, Kept, Preview or Failed.
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory)][PSCustomObject]$Item,
        [Parameter(Mandatory)][PSCustomObject]$Choice,
        [Parameter(Mandatory)][string]$LogFile
    )

    $status = 'Created'
    $code = ''
    $problem = ''
    try {
        $wantedType = @{ Directory = 'Container'; File = 'Leaf' }[$Item.Type]
        if (Test-Path -LiteralPath $Item.Path -PathType $wantedType) {
            $status = 'Kept'
        } elseif (-not $PSCmdlet.ShouldProcess($Item.Path, 'Create')) {
            $status = 'Preview'
        } elseif ($Item.Type -eq 'Directory') {
            $null = New-Item -Path $Item.Path -ItemType Directory
        } else {
            $lines = @("# $($Choice.Name)", '', $Choice.Description)
            Set-Content -LiteralPath $Item.Path -Value $lines -Encoding UTF8
        }
        if ($status -eq 'Created' -and -not (Test-Path -LiteralPath $Item.Path)) {
            throw 'Windows reported no error, but the item is not there.'
        }
    } catch {
        $status = 'Failed'
        $code = Get-ErrorCode -Exception $_.Exception
        $problem = $_.Exception.Message
    }

    $logText = @{
        Created = "Created: $($Item.Path)"
        Kept = "Already there, not changed: $($Item.Path)"
        Preview = "Would create: $($Item.Path)"
        Failed = "Could not create: $($Item.Path). $problem $(Get-CodeText -State Error -Code $code)"
    }
    $level = 'Info'
    if ($status -eq 'Failed') { $level = 'Error' }
    Write-WizardLog -Path $LogFile -Level $level -Component 'New-ProjectItem' -Message $logText[$status]
    [PSCustomObject]@{ Path = $Item.Path; Status = $status; Code = $code; Problem = $problem }
}

function Get-ProjectResult {
    <#
    .SYNOPSIS
        Turns the outcome of each item into the one result the person sees.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Outcome,
        [Parameter(Mandatory)][int]$ItemCount,
        [Parameter(Mandatory)][string]$Root,
        [Parameter(Mandatory)][bool]$AlreadyThere
    )

    $failed = @($Outcome | Where-Object { $_.Status -eq 'Failed' })
    $created = @($Outcome | Where-Object { $_.Status -eq 'Created' })
    $skippedCount = $ItemCount - $Outcome.Count
    $counts = "Created $($created.Count), failed $($failed.Count), not started $skippedCount."

    if ($failed.Count -gt 0 -and $failed[0].Path -eq $Root) {
        $result = @{
            State = 'Error'; Heading = "The folder wasn't created"; Text = $failed[0].Problem
            NextStep = 'Fix this or choose another location, then run this again.'
            Code = $failed[0].Code; ExitCode = 2
        }
    } elseif ($failed.Count -gt 0) {
        # Checked before a stop, so stopping never hides a failure.
        $names = ($failed | ForEach-Object { Split-Path -Path $_.Path -Leaf }) -join ', '
        $result = @{
            State = 'Warning'; Heading = "Some items weren't created"
            Text = "$counts Failed: $names. $($failed[0].Problem)"
            NextStep = 'Add those items yourself, or run this again.'
            Code = @($failed.Code | Where-Object { $_ } | Select-Object -Unique) -join ', '; ExitCode = 1
        }
    } elseif ($skippedCount -gt 0) {
        $result = @{
            State = 'Warning'; Heading = 'You stopped before it finished'; Text = $counts
            NextStep = 'Run this again to add the rest.'; ExitCode = 1
        }
    } elseif (@($Outcome | Where-Object { $_.Status -eq 'Preview' }).Count -gt 0) {
        $result = @{
            State = 'Info'; Heading = 'Preview finished'; Text = 'Nothing was created or changed.'
            NextStep = 'The log lists what would be created.'
        }
    } elseif ($AlreadyThere) {
        $result = @{
            State = 'Warning'; Heading = 'The folder was already there'
            Text = "Missing items were added and nothing was overwritten. $counts"
            NextStep = "Check that $Root is the folder you meant."
        }
    } else {
        $result = @{ State = 'Success'; Heading = 'The folder was created'; Text = "$Root is ready to use. $counts" }
    }
    ConvertTo-WizardResult @result
}

# ----- Shared parts: colors and icons -----

# Text colors have at least 4.5:1 contrast on Window and Surface, and control borders at least 3:1.
# The tests check this, so run them after changing a color.
$script:ThemeColors = @{
    Light = @{
        Window = '#FFFFFF'; Surface = '#F7F7F7'; Text = '#191919'; Muted = '#5C5C5C'
        Divider = '#E0E0E0'; ControlBorder = '#767676'; Accent = '#1B66BD'; OnAccent = '#FFFFFF'
        Success = '#0A7A1C'; Warning = '#8F5600'; Error = '#C42B2C'; Info = '#1B66BD'; OnStatus = '#FFFFFF'
    }
    Dark = @{
        Window = '#191919'; Surface = '#262626'; Text = '#EFEFEF'; Muted = '#ABABAB'
        Divider = '#3A3A3A'; ControlBorder = '#8A8A8A'; Accent = '#62AAF5'; OnAccent = '#191919'
        Success = '#4CC764'; Warning = '#FBB315'; Error = '#FF8A8A'; Info = '#62AAF5'; OnStatus = '#191919'
    }
}

# Icons are drawn on a 24 x 24 grid, because WPF shows emoji in black and white.
$script:ResultIcons = @{
    Success = @{ Shape = 'M 12,1 A 11,11 0 1 1 11.99,1 Z'; Mark = 'M 6.5,12.5 L 10.5,16.5 L 17.5,8' }
    Warning = @{ Shape = 'M 12,1.5 L 23.5,22 L 0.5,22 Z'; Mark = 'M 12,8.5 L 12,14.5 M 12,17 L 12,19.5' }
    Error = @{ Shape = 'M 7.5,1 L 16.5,1 L 23,7.5 L 23,16.5 L 16.5,23 L 7.5,23 L 1,16.5 L 1,7.5 Z'
        Mark = 'M 7.5,7.5 L 16.5,16.5 M 16.5,7.5 L 7.5,16.5'
    }
    Info = @{ Shape = 'M 12,1 A 11,11 0 1 1 11.99,1 Z'; Mark = 'M 12,5.5 L 12,8 M 12,10.5 L 12,18.5' }
}

# ----- Shared parts: results, codes and log -----

function ConvertTo-WizardResult {
    <#
    .SYNOPSIS
        Builds a result for the result page and the log: Success, Warning, Error or Info.
    .PARAMETER Code
        The code that Windows, an installer or a wrapper returned, unchanged. Leave it out when there is none.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][ValidateSet('Success', 'Warning', 'Error', 'Info')][string]$State,
        [Parameter(Mandatory)][string]$Heading,
        [Parameter(Mandatory)][string]$Text,
        [string]$NextStep = '',
        [string]$Code = '',
        [int]$ExitCode = 0
    )

    [PSCustomObject]@{
        State = $State
        Heading = $Heading
        Text = $Text
        NextStep = $NextStep
        Code = $Code
        ExitCode = $ExitCode
    }
}

function Get-ErrorCode {
    <#
    .SYNOPSIS
        Returns the Windows error code behind an exception, such as 0x80070005 for access denied.
        Returns an empty string when there is only a general code that says nothing.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][Exception]$Exception)

    # PowerShell wraps the real error, and the wrapper has only a general code.
    $innermost = $Exception
    while ($innermost.InnerException) { $innermost = $innermost.InnerException }
    if ($innermost -is [ComponentModel.Win32Exception]) { return [string]$innermost.NativeErrorCode }

    $code = '0x{0:X8}' -f $innermost.HResult
    # What .NET gives every plain exception, including one from PowerShell's own throw.
    if ($code -in '0x80131500', '0x80131501') { return '' }
    $code
}

function Get-CodeText {
    <#
    .SYNOPSIS
        Words a code the same way on the screen and in the log. Returns an empty string when there is no code.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][string]$State, [AllowEmptyString()][string]$Code)

    if (-not $Code) { return '' }
    # A warning such as 3010 (restart needed) isn't an error, so it isn't called one.
    if ($State -eq 'Error') { return "Error code: $Code" }
    "Code: $Code"
}

function Write-WizardLog {
    <#
    .SYNOPSIS
        Adds one line to the log in the logging-standards format. Replace it with your shared logging module.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Path,
        [ValidateSet('Info', 'Success', 'Warning', 'Error')][string]$Level = 'Info',
        [Parameter(Mandatory)][string]$Component,
        [Parameter(Mandatory)][string]$Message
    )

    $time = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    # One event per line, even when an error message has several.
    $oneLine = $Message -replace '\s*[\r\n]+\s*', ' '
    try {
        # A preview is logged too, so this line ignores -WhatIf.
        $line = "$time [$Level] [$Component] $oneLine"
        Add-Content -LiteralPath $Path -Value $line -Encoding UTF8 -WhatIf:$false -ErrorAction Stop
    } catch {
        # A full disk mustn't stop the work halfway. The result page says that the log is incomplete.
        $script:LogProblem = $_.Exception.Message
        Write-Warning "Could not write to the log: $script:LogProblem"
    }
}

function Write-ResultLog {
    <#
    .SYNOPSIS
        Logs a result with the same level, words and code that the person sees.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][PSCustomObject]$Result)

    $codeText = Get-CodeText -State $Result.State -Code $Result.Code
    $message = "$($Result.Heading). $($Result.Text) $codeText".Trim()
    Write-WizardLog -Path $script:Wizard.LogFile -Level $Result.State -Component 'Show-WizardResult' -Message $message
}

function Open-WizardLog {
    <#
    .SYNOPSIS
        Creates the log folder and file, writes the start line and returns the path of the log.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Folder,
        [string]$Theme = 'System',
        [bool]$PreviewOnly
    )

    $script:LogProblem = ''
    if (-not (Test-Path -LiteralPath $Folder)) {
        $null = New-Item -Path $Folder -ItemType Directory -WhatIf:$false
    }
    $fileName = '{0}-{1}.log' -f $script:LogNamePrefix, (Get-Date -Format 'yyyyMMdd_HHmmss')
    $path = Join-Path -Path $Folder -ChildPath $fileName
    $startParts = @(
        "Start. $(Split-Path -Path $PSCommandPath -Leaf) $script:WizardVersion"
        "computer $env:COMPUTERNAME", "account $env:USERNAME", "PowerShell $($PSVersionTable.PSVersion)"
        "parameters: LogFolder=$Folder, Theme=$Theme, WhatIf=$PreviewOnly"
    )
    Write-WizardLog -Path $path -Component 'Open-WizardLog' -Message ($startParts -join ', ')
    $path
}

# ----- Shared parts: theme -----

function Get-ThemeName {
    <#
    .SYNOPSIS
        Turns the chosen theme into Light, Dark or HighContrast.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param([Parameter(Mandatory)][string]$Choice, [bool]$HighContrast)

    # Someone who turned on high contrast needs it, so it wins over the choice in the window.
    if ($HighContrast) { return 'HighContrast' }
    if ($Choice -ne 'System') { return $Choice }

    $key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
    # The value is missing on some Windows versions. Light is the Windows default.
    $setting = Get-ItemProperty -Path $key -Name 'AppsUseLightTheme' -ErrorAction SilentlyContinue
    if ($setting -and $setting.AppsUseLightTheme -eq 0) { return 'Dark' }
    'Light'
}

function Get-HighContrastBrush {
    <#
    .SYNOPSIS
        Returns the person's own high contrast colors for each color name in the theme table.
    #>
    [CmdletBinding()]
    param()

    $colors = [System.Windows.SystemColors]
    $brushes = @{
        Window = $colors::WindowBrush; Surface = $colors::WindowBrush
        Accent = $colors::HighlightBrush; OnAccent = $colors::HighlightTextBrush
        OnStatus = $colors::WindowBrush
    }
    foreach ($name in $script:ThemeColors.Light.Keys) {
        if (-not $brushes.ContainsKey($name)) { $brushes[$name] = $colors::WindowTextBrush }
    }
    $brushes
}

function Switch-WizardTheme {
    <#
    .SYNOPSIS
        Applies the chosen theme to the open window straight away.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Choice)

    $highContrast = [System.Windows.SystemParameters]::HighContrast
    $themeName = Get-ThemeName -Choice $Choice -HighContrast $highContrast
    $resources = $script:Wizard.Window.Resources
    if ($themeName -eq 'HighContrast') {
        $brushes = Get-HighContrastBrush
    } else {
        $converter = New-Object -TypeName System.Windows.Media.BrushConverter
        $brushes = @{}
        foreach ($color in $script:ThemeColors[$themeName].GetEnumerator()) {
            $brushes[$color.Key] = $converter.ConvertFromString($color.Value)
        }
    }
    foreach ($name in $brushes.Keys) { $resources["${name}Brush"] = $brushes[$name] }

    foreach ($name in 'System', 'Light', 'Dark') {
        $script:Wizard.Controls["Theme$name"].IsEnabled = -not $highContrast
    }
    $script:Wizard.Theme = $Choice
    Switch-TitleBarTheme -Dark ($themeName -eq 'Dark')
}

function Switch-TitleBarTheme {
    <#
    .SYNOPSIS
        Asks Windows for a dark or light title bar. Older Windows versions ignore this and keep the light one.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][bool]$Dark)

    $handle = (New-Object -TypeName System.Windows.Interop.WindowInteropHelper $script:Wizard.Window).Handle
    # There is no handle until the window is on screen. The SourceInitialized event calls this again.
    if ($handle -eq [IntPtr]::Zero) { return }

    if (-not ('WizardNative.Dwm' -as [type])) {
        Add-Type -Namespace WizardNative -Name Dwm -MemberDefinition @'
[DllImport("dwmapi.dll")]
public static extern int DwmSetWindowAttribute(IntPtr window, int attribute, ref int value, int size);
'@
    }
    $useDarkMode = 20
    $value = [int]$Dark
    # The title bar is only decoration, so a refusal isn't shown or logged.
    $null = [WizardNative.Dwm]::DwmSetWindowAttribute($handle, $useDarkMode, [ref]$value, 4)
}

# ----- Shared parts: messages and pages -----

function Show-ResultIcon {
    <#
    .SYNOPSIS
        Draws the icon for a state in the message bar or on the result page.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][ValidateSet('Message', 'Result')][string]$Place, [Parameter(Mandatory)][string]$State)

    $shape = $script:Wizard.Controls["${Place}Shape"]
    $mark = $script:Wizard.Controls["${Place}Mark"]
    $shape.Data = [System.Windows.Media.Geometry]::Parse($script:ResultIcons[$State].Shape)
    $mark.Data = [System.Windows.Media.Geometry]::Parse($script:ResultIcons[$State].Mark)
    # A resource reference, not a fixed brush, so the icon follows a theme change.
    $shape.SetResourceReference([System.Windows.Shapes.Shape]::FillProperty, "${State}Brush")
    $mark.SetResourceReference([System.Windows.Shapes.Shape]::StrokeProperty, 'OnStatusBrush')
}

function Show-OptionalText {
    <#
    .SYNOPSIS
        Fills a text block, or hides it when there is nothing to say.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Control, [AllowEmptyString()][string]$Text)

    $script:Wizard.Controls[$Control].Text = $Text
    $visibility = 'Collapsed'
    if ($Text) { $visibility = 'Visible' }
    $script:Wizard.Controls[$Control].Visibility = $visibility
}

function Show-FieldProblem {
    <#
    .SYNOPSIS
        Shows a problem under its field and moves the focus there, or clears it when Problem is empty.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Field, [AllowEmptyString()][string]$Problem)

    $box = $script:Wizard.Controls["${Field}Box"]
    $text = ''
    $borderBrush = 'ControlBorderBrush'
    if ($Problem) {
        $text = "Error: $Problem"
        $borderBrush = 'ErrorBrush'
        $null = $box.Focus()
    }
    Show-OptionalText -Control "${Field}Error" -Text $text
    $box.SetResourceReference([System.Windows.Controls.Control]::BorderBrushProperty, $borderBrush)
    # The focus color would hide the red border, so the style checks this tag.
    $box.Tag = @($null, 'Problem')[[int][bool]$Problem]
    # Screen readers read this along with the field's name.
    [System.Windows.Automation.AutomationProperties]::SetHelpText($box, $text)
}

function Show-PageMessage {
    <#
    .SYNOPSIS
        Shows the bar at the top of the page, for a problem that isn't about one field.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][ValidateSet('Success', 'Warning', 'Error', 'Info')][string]$State,
        [Parameter(Mandatory)][string]$Heading,
        [Parameter(Mandatory)][string]$Text,
        [string]$Code = ''
    )

    $controls = $script:Wizard.Controls
    Show-ResultIcon -Place Message -State $State
    $controls.MessageHeading.Text = "${State}: $Heading"
    $controls.MessageHeading.SetResourceReference([System.Windows.Controls.TextBlock]::ForegroundProperty,
        "${State}Brush")
    $controls.MessageBar.SetResourceReference([System.Windows.Controls.Border]::BorderBrushProperty,
        "${State}Brush")
    $controls.MessageText.Text = $Text
    Show-OptionalText -Control 'MessageCode' -Text (Get-CodeText -State $State -Code $Code)
    $controls.MessageBar.Visibility = 'Visible'
}

function Show-WizardPage {
    <#
    .SYNOPSIS
        Switches to a page and sets its title, buttons and keyboard focus.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Page)

    $controls = $script:Wizard.Controls
    foreach ($name in $script:Pages.Keys) { $controls["${name}Page"].Visibility = 'Collapsed' }
    $controls["${Page}Page"].Visibility = 'Visible'
    $controls.MessageBar.Visibility = 'Collapsed'
    $script:Wizard.Page = $Page
    $controls.PageTitleText.Text = $script:Pages[$Page]

    # Progress and Result aren't steps the person fills in, so they aren't counted.
    $steps = @($script:Pages.Keys | Where-Object { $_ -notin 'Progress', 'Result' })
    $stepNumber = [array]::IndexOf($steps, $Page) + 1
    $stepText = ''
    if ($stepNumber -gt 0) { $stepText = "Step $stepNumber of $($steps.Count)" }
    Show-OptionalText -Control 'StepText' -Text $stepText

    $isStep = $stepNumber -gt 0
    $controls.BackButton.Visibility = @('Collapsed', 'Visible')[[int]($stepNumber -gt 1)]
    $controls.NextButton.Visibility = @('Collapsed', 'Visible')[[int]$isStep]
    $controls.NextButton.Content = @('_Next', $script:Wizard.ActionLabel)[[int]($Page -eq 'Review')]
    $controls.CancelButton.IsEnabled = $true
    $controls.CancelButton.Content = @{ Progress = 'Stop'; Result = 'Close' }[$Page]
    if ($isStep) { $controls.CancelButton.Content = 'Cancel' }

    $script:Wizard.Window.UpdateLayout()
    $controls.ContentScroller.ScrollToTop()
    # Only a page that is too long needs a stop for the arrow keys.
    $controls.ContentScroller.Focusable = $controls.ContentScroller.ScrollableHeight -gt 0
    # Review and Progress put the focus on the title, so a second Enter can't stop work that just started.
    $focusName = 'PageTitleText'
    if ($Page -eq 'Result') { $focusName = 'ResultHeading' }
    if ($script:FirstControl.ContainsKey($Page)) { $focusName = $script:FirstControl[$Page] }
    $null = $controls[$focusName].Focus()
}

function Show-ReviewPage {
    <#
    .SYNOPSIS
        Fills the review page from the current choices and shows it.
    #>
    [CmdletBinding()]
    param()

    $controls = $script:Wizard.Controls
    $script:Wizard.Choice = Get-WizardChoice
    $controls.ReviewList.ItemsSource = @(Get-ReviewRow -Choice $script:Wizard.Choice)
    $intro = 'Nothing has been changed yet. Choose Back to change a setting.'
    if ($script:Wizard.PreviewOnly) { $intro = 'Preview only: nothing will be created or changed.' }
    $controls.ReviewIntro.Text = $intro
    Show-WizardPage -Page 'Review'
}

function Show-WizardResult {
    <#
    .SYNOPSIS
        Logs a result and shows it on the result page, with its code and the path of the log.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][PSCustomObject]$Result)

    $script:Wizard.Result = $Result
    Write-ResultLog -Result $Result

    $controls = $script:Wizard.Controls
    Show-ResultIcon -Place Result -State $Result.State
    $controls.ResultHeading.Text = "$($Result.State): $($Result.Heading)"
    $controls.ResultHeading.SetResourceReference([System.Windows.Controls.TextBlock]::ForegroundProperty,
        "$($Result.State)Brush")
    $controls.ResultText.Text = $Result.Text
    $nextStepText = ''
    if ($Result.NextStep) { $nextStepText = "Next: $($Result.NextStep)" }
    Show-OptionalText -Control 'ResultNextStep' -Text $nextStepText
    Show-OptionalText -Control 'ResultCode' -Text (Get-CodeText -State $Result.State -Code $Result.Code)
    $logText = "Log: $($script:Wizard.LogFile)"
    if ($script:LogProblem) { $logText += " (incomplete: $script:LogProblem)" }
    $controls.ResultLog.Text = $logText
    Show-WizardPage -Page 'Result'
}

function Copy-ResultDetail {
    <#
    .SYNOPSIS
        Copies the result, its code and the log path, so the person can paste them into a ticket.
    #>
    [CmdletBinding()]
    param()

    $controls = $script:Wizard.Controls
    $lines = foreach ($name in 'ResultHeading', 'ResultText', 'ResultNextStep', 'ResultCode', 'ResultLog') {
        if ($controls[$name].Text) { $controls[$name].Text }
    }
    [System.Windows.Clipboard]::SetText($lines -join [Environment]::NewLine)
    $controls.CopyDetailsButton.Content = 'Copied'
}

# ----- Shared parts: background work -----

function Invoke-WizardWork {
    <#
    .SYNOPSIS
        Runs the first of the work functions in the background and starts the timer that watches it.
    #>
    [CmdletBinding()]
    param()

    # The background runspace starts empty, so hand it every function the work uses.
    $sessionState = [System.Management.Automation.Runspaces.InitialSessionState]::CreateDefault()
    $sharedFunctions = 'ConvertTo-WizardResult', 'Get-ErrorCode', 'Get-CodeText', 'Write-WizardLog'
    foreach ($name in $script:WorkFunctions + $sharedFunctions) {
        $definition = (Get-Command -Name $name -CommandType Function).Definition
        $entryType = 'System.Management.Automation.Runspaces.SessionStateFunctionEntry'
        $sessionState.Commands.Add((New-Object -TypeName $entryType -ArgumentList $name, $definition))
    }

    # Work that is one long step, such as an installer, sets StepCount to 0 for a moving bar without a count,
    # and CanStop to false when stopping halfway would do harm.
    $script:Wizard.Progress = [hashtable]::Synchronized(@{
            StepText = 'Starting'; StepsDone = 0; StepCount = 1; StopRequested = $false; CanStop = $true
        })
    $shell = [PowerShell]::Create($sessionState)
    $null = $shell.AddScript({
            param($WorkFunction, $WorkParameters)
            Set-StrictMode -Version Latest
            $ErrorActionPreference = 'Stop'
            & $WorkFunction @WorkParameters
        }).AddArgument($script:WorkFunctions[0]).AddArgument(@{
            Choice = $script:Wizard.Choice
            Progress = $script:Wizard.Progress
            LogFile = $script:Wizard.LogFile
            WhatIf = $script:Wizard.PreviewOnly
        })
    Write-WizardLog -Path $script:Wizard.LogFile -Component 'Invoke-WizardWork' -Message 'Confirmed. Work started.'
    $script:Wizard.WorkHandle = $shell.BeginInvoke()
    $script:Wizard.Shell = $shell
    $script:Wizard.Timer.Start()
    Show-WizardPage -Page 'Progress'
}

function Show-WizardProgress {
    <#
    .SYNOPSIS
        Copies the background progress to the window, and shows the result once the work ends.
    #>
    [CmdletBinding()]
    param()

    $controls = $script:Wizard.Controls
    $progress = $script:Wizard.Progress
    $isCounted = $progress.StepCount -gt 0
    $controls.ProgressMeter.IsIndeterminate = -not $isCounted
    $controls.ProgressText.Text = $progress.StepText
    if ($isCounted) {
        $controls.ProgressMeter.Maximum = $progress.StepCount
        $controls.ProgressMeter.Value = $progress.StepsDone
        $controls.ProgressText.Text += " ($($progress.StepsDone) of $($progress.StepCount) done)"
    }
    if ($progress.StopRequested) { $controls.ProgressText.Text = 'Stopping after the current item' }
    $controls.CancelButton.IsEnabled = $progress.CanStop -and -not $progress.StopRequested
    if (-not $script:Wizard.WorkHandle.IsCompleted) { return }

    $script:Wizard.Timer.Stop()
    try {
        $result = $script:Wizard.Shell.EndInvoke($script:Wizard.WorkHandle) | Select-Object -Last 1
        if (-not $result) { throw 'The work ended without a result.' }
    } catch {
        $failure = @{
            State = 'Error'; Heading = 'Something unexpected went wrong'
            Text = $_.Exception.GetBaseException().Message
            NextStep = 'Copy the details and send them to support.'
            Code = Get-ErrorCode -Exception $_.Exception; ExitCode = 2
        }
        $result = ConvertTo-WizardResult @failure
    } finally {
        $script:Wizard.Shell.Dispose()
        $script:Wizard.Shell = $null
    }
    Show-WizardResult -Result $result
}

# ----- Shared parts: window -----

function Step-WizardForward {
    <#
    .SYNOPSIS
        Handles Next and the action button: checks the page, then moves on or starts the work.
    #>
    [CmdletBinding()]
    param()

    $script:Wizard.Controls.MessageBar.Visibility = 'Collapsed'
    if (-not (Test-WizardPage -Page $script:Wizard.Page)) { return }
    if ($script:Wizard.Page -eq 'Review') {
        Invoke-WizardWork
        return
    }
    $names = @($script:Pages.Keys)
    $nextPage = $names[[array]::IndexOf($names, $script:Wizard.Page) + 1]
    if ($nextPage -eq 'Review') { Show-ReviewPage } else { Show-WizardPage -Page $nextPage }
}

function Step-WizardBack {
    <#
    .SYNOPSIS
        Handles Back. Every entry is kept.
    #>
    [CmdletBinding()]
    param()

    $names = @($script:Pages.Keys)
    Show-WizardPage -Page $names[[array]::IndexOf($names, $script:Wizard.Page) - 1]
}

function Register-WizardEvent {
    <#
    .SYNOPSIS
        Connects the buttons, theme choices and window events to their functions.
    #>
    [CmdletBinding()]
    param()

    $controls = $script:Wizard.Controls
    $window = $script:Wizard.Window
    $controls.NextButton.Add_Click({ Step-WizardForward })
    $controls.BackButton.Add_Click({ Step-WizardBack })
    $controls.OpenLogButton.Add_Click({
            Start-Process -FilePath 'notepad.exe' -ArgumentList "`"$($script:Wizard.LogFile)`""
        })
    $controls.CopyDetailsButton.Add_Click({ Copy-ResultDetail })
    $controls.ThemeSystem.Add_Checked({ Switch-WizardTheme -Choice 'System' })
    $controls.ThemeLight.Add_Checked({ Switch-WizardTheme -Choice 'Light' })
    $controls.ThemeDark.Add_Checked({ Switch-WizardTheme -Choice 'Dark' })
    $script:Wizard.Timer.Add_Tick({ Show-WizardProgress })

    $window.Add_SourceInitialized({ Switch-WizardTheme -Choice $script:Wizard.Theme })
    # Picks up a Windows theme or high contrast change made while the window was in the background.
    $window.Add_Activated({ Switch-WizardTheme -Choice $script:Wizard.Theme })
    # Holding Enter down would otherwise run through the review page and start the work.
    $window.Add_PreviewKeyDown({
            param($source, $key)
            if ($source -and $key.IsRepeat -and $key.Key -eq 'Return') { $key.Handled = $true }
        })
    # Cancel, Stop, Close, Esc and the X in the corner all arrive here.
    $window.Add_Closing({
            param($source, $closing)
            if ($source -and $script:Wizard.Shell) {
                $closing.Cancel = $true
                if ($script:Wizard.Progress.CanStop) { $script:Wizard.Progress.StopRequested = $true }
            }
        })
    # Without this, an error in any handler above would close the window without a word.
    $window.Dispatcher.Add_UnhandledException({
            param($source, $failure)
            $failure.Handled = [bool]$source
            Show-UnexpectedError -Exception $failure.Exception
        })
}

function Show-UnexpectedError {
    <#
    .SYNOPSIS
        Shows an error nobody planned for in the message bar, and logs it with the same code.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][Exception]$Exception)

    $code = Get-ErrorCode -Exception $Exception
    $message = $Exception.GetBaseException().Message
    Show-PageMessage -State Error -Heading 'Something unexpected went wrong' -Text $message -Code $code
    $logText = "$message $(Get-CodeText -State Error -Code $code)".Trim()
    Write-WizardLog -Path $script:Wizard.LogFile -Level Error -Component 'Show-UnexpectedError' -Message $logText
}

function Import-WizardWindow {
    <#
    .SYNOPSIS
        Loads the XAML and collects every named control.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param([Parameter(Mandatory)][string]$XamlPath, [Parameter(Mandatory)][string]$LogFile, [bool]$PreviewOnly)

    $xamlText = Get-Content -LiteralPath $XamlPath -Raw -Encoding UTF8
    $window = [System.Windows.Markup.XamlReader]::Parse($xamlText)
    $controls = @{}
    foreach ($match in [regex]::Matches($xamlText, 'x:Name="(\w+)"')) {
        $name = $match.Groups[1].Value
        # Names inside a control template aren't found here, and the script doesn't need them.
        $control = $window.FindName($name)
        if ($control) { $controls[$name] = $control }
    }

    $timer = New-Object -TypeName System.Windows.Threading.DispatcherTimer
    $timer.Interval = [TimeSpan]::FromMilliseconds(100)
    @{
        Window = $window; Controls = $controls; Timer = $timer; LogFile = $LogFile; PreviewOnly = $PreviewOnly
        ActionLabel = @($script:ActionLabel, '_Preview')[[int]$PreviewOnly]
        Page = ''; Theme = 'System'; Choice = $null; Progress = $null; Shell = $null; WorkHandle = $null; Result = $null
    }
}

function Show-FirstPage {
    <#
    .SYNOPSIS
        Shows the first step, or an error result when something must be fixed first.
    #>
    [CmdletBinding()]
    param()

    $problem = Get-PrerequisiteProblem
    if (-not $problem) {
        Show-WizardPage -Page @($script:Pages.Keys)[0]
        return
    }
    $result = @{
        State = 'Error'; Heading = "This can't start yet"; Text = $problem
        NextStep = 'Fix this, then open it again. Nothing was changed.'; ExitCode = 2
    }
    Show-WizardResult -Result (ConvertTo-WizardResult @result)
}

function Show-StartupError {
    <#
    .SYNOPSIS
        Shows a standard message box, because there is no window yet to show the error in.
    #>
    [CmdletBinding()]
    param([Parameter(Mandatory)][string]$Message)

    Add-Type -AssemblyName PresentationFramework
    $null = [System.Windows.MessageBox]::Show("Error: $Message", "Couldn't open the window", 'OK', 'Error')
}

function Show-Wizard {
    <#
    .SYNOPSIS
        Opens the wizard, waits until it closes and returns the exit code.
    #>
    [CmdletBinding()]
    [OutputType([int])]
    param(
        [Parameter(Mandatory)][string]$XamlPath,
        [Parameter(Mandatory)][string]$LogFile,
        [Parameter(Mandatory)][string]$Theme,
        [bool]$PreviewOnly
    )

    if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
        throw 'WPF needs a single-threaded window. Start this with powershell.exe -STA.'
    }
    Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms

    $script:Wizard = Import-WizardWindow -XamlPath $XamlPath -LogFile $LogFile -PreviewOnly $PreviewOnly
    $script:Wizard.Theme = $Theme
    Register-WizardEvent
    $script:Wizard.Controls["Theme$Theme"].IsChecked = $true
    # At high display scaling the screen can be shorter than the window, which would hide the buttons.
    $script:Wizard.Window.MaxHeight = [System.Windows.SystemParameters]::WorkArea.Height
    $script:Wizard.Window.MaxWidth = [System.Windows.SystemParameters]::WorkArea.Width
    Initialize-WizardPage
    $script:Wizard.Window.Add_ContentRendered({ Show-FirstPage })
    $null = $script:Wizard.Window.ShowDialog()

    if ($script:Wizard.Result) { return $script:Wizard.Result.ExitCode }
    Write-WizardLog -Path $LogFile -Component 'Show-Wizard' -Message 'Cancelled before any work. Nothing was changed.'
    0
}

# Run only when executed, not when dot-sourced by tests.
if ($MyInvocation.InvocationName -ne '.') {
    $startTime = Get-Date
    $previewOnly = [bool]$WhatIfPreference
    # From here on, only the work itself follows -WhatIf. The window and the log always run.
    $WhatIfPreference = $false
    $exitCode = 2
    $logFile = ''
    try {
        if (-not $LogFolder) { $LogFolder = Join-Path -Path $PSScriptRoot -ChildPath 'logs' }
        # The background work may have another current folder, so it needs the full path.
        $LogFolder = $PSCmdlet.GetUnresolvedProviderPathFromPSPath($LogFolder)
        $logFile = Open-WizardLog -Folder $LogFolder -Theme $Theme -PreviewOnly $previewOnly
        $xamlPath = [IO.Path]::ChangeExtension($PSCommandPath, '.xaml')
        $exitCode = Show-Wizard -XamlPath $xamlPath -LogFile $logFile -Theme $Theme -PreviewOnly $previewOnly
    } catch {
        $codeText = Get-CodeText -State Error -Code (Get-ErrorCode -Exception $_.Exception)
        $message = "$($_.Exception.Message) $codeText".Trim()
        if ($logFile) { Write-WizardLog -Path $logFile -Level Error -Component 'Show-Wizard' -Message $message }
        Write-Error -Message $message -ErrorAction Continue
        Show-StartupError -Message $message
    }
    if ($logFile) {
        $outcome = @{ 0 = 'Done or cancelled'; 1 = 'Finished with problems'; 2 = 'Failed' }[$exitCode]
        $seconds = [int]((Get-Date) - $startTime).TotalSeconds
        $endText = "End. $outcome, exit code $exitCode, $seconds seconds"
        Write-WizardLog -Path $logFile -Component 'Show-Wizard' -Message $endText
    }
    exit $exitCode
}
