// The C# version of template-wizard.ps1: the same wizard, window, words, log and exit codes.
//
// It builds with the C# compiler that comes with Windows, so there is nothing to install. That compiler knows
// C# 5 only, so this file doesn't use newer syntax such as $"text {value}". Build it from this folder:
//
//   $framework = "$env:windir\Microsoft.NET\Framework64\v4.0.30319"
//   & "$framework\csc.exe" /nologo /target:winexe /out:template-wizard.exe "/lib:$framework\WPF" `
//       /resource:template-wizard.xaml,Wizard.xaml `
//       /reference:PresentationFramework.dll,PresentationCore.dll,WindowsBase.dll,System.Xaml.dll `
//       template-wizard.cs
//
// The window file goes inside the program, so the .exe runs on its own.
// Run it: .\template-wizard.exe [-Theme System|Light|Dark] [-LogFolder <folder>] [-WhatIf]
// Exit codes: 0 done, 1 finished with problems, 2 failed.
//
// To build your own wizard, replace the page panels in the XAML and everything under "This wizard".
// Keep the "Shared parts" as they are, apart from the log class.

using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Runtime.Versioning;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Automation;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interop;
using System.Windows.Markup;
using System.Windows.Media;
using System.Windows.Shapes;
using Microsoft.Win32;
using Path = System.IO.Path;

[assembly: AssemblyTitle("Create a project folder")]
[assembly: AssemblyVersion("1.0.0.0")]
// Without this line, Windows runs the program with the older behavior of .NET Framework 4.0.
[assembly: TargetFramework(".NETFramework,Version=v4.8")]

namespace ProjectFolderWizard
{
    // ----- This wizard: replace everything down to "Shared parts" -----

    /// <summary>What the person chose. The background work gets this copy and never reads the window.</summary>
    public sealed class ProjectFolderChoice
    {
        public string Name { get; set; }
        public string Location { get; set; }
        public IList<string> Subfolders { get; set; }
        public bool AddReadme { get; set; }
        public string Description { get; set; }
    }

    /// <summary>Checks entries. Each method says what is wrong, or returns an empty string.</summary>
    public static class ProjectFolderChecks
    {
        public static string GetNameProblem(string name)
        {
            if (string.IsNullOrWhiteSpace(name)) { return "Enter a folder name."; }
            if (name.Length > 60) { return "Use 60 characters or fewer. This name has " + name.Length + "."; }
            if (name.IndexOfAny("\\/:*?\"<>|".ToCharArray()) >= 0)
            {
                return "Remove these characters: \\ / : * ? \" < > |";
            }
            if (name.EndsWith(".") || name.EndsWith(" "))
            {
                return "Remove the period or space at the end of the name.";
            }
            // Names Windows keeps for devices, with or without an extension.
            if (Regex.IsMatch(name, @"^(CON|PRN|AUX|NUL|COM\d|LPT\d)(\.|$)", RegexOptions.IgnoreCase))
            {
                return "Windows reserves this name. Choose another.";
            }
            return "";
        }

        public static string GetLocationProblem(string location)
        {
            if (string.IsNullOrWhiteSpace(location)) { return "Choose a location."; }
            bool isUsable = location.IndexOfAny(Path.GetInvalidPathChars()) < 0
                && Path.IsPathRooted(location)
                && Directory.Exists(location);
            return isUsable ? "" : "This folder was not found. Check the path or choose Browse.";
        }

        public static string GetDescriptionProblem(string description)
        {
            if (description.Length <= 80) { return ""; }
            return "Use 80 characters or fewer. This has " + description.Length + ".";
        }
    }

    /// <summary>Creates the folder, its subfolders and the readme. Runs in the background.</summary>
    public sealed class ProjectFolderWork
    {
        private enum ItemStatus { Created, Kept, Preview, Failed }

        private sealed class ItemOutcome
        {
            public string Path;
            public ItemStatus Status;
            public string Code = "";
            public string Problem = "";
        }

        private readonly ProjectFolderChoice choice;
        private readonly WizardLog log;
        private readonly bool previewOnly;

        public ProjectFolderWork(ProjectFolderChoice choice, WizardLog log, bool previewOnly)
        {
            this.choice = choice;
            this.log = log;
            this.previewOnly = previewOnly;
        }

        public WizardResult Run(IProgress<WizardProgress> progress, CancellationToken stop)
        {
            string root = Path.Combine(choice.Location, choice.Name);
            bool alreadyThere = Directory.Exists(root);
            var folders = new List<string> { root };
            folders.AddRange(choice.Subfolders.Select(name => Path.Combine(root, name)));
            var paths = new List<string>(folders);
            if (choice.AddReadme) { paths.Add(Path.Combine(root, "README.md")); }

            var outcomes = new List<ItemOutcome>();
            foreach (string path in paths)
            {
                if (stop.IsCancellationRequested) { break; }
                string stepText = "Creating " + Path.GetFileName(path);
                progress.Report(new WizardProgress(stepText, outcomes.Count, paths.Count));
                ItemOutcome outcome = CreateItem(path, folders.Contains(path));
                outcomes.Add(outcome);
                // Nothing else can work without the main folder.
                if (path == root && outcome.Status == ItemStatus.Failed) { break; }
            }
            return GetResult(outcomes, paths.Count, root, alreadyThere);
        }

        private ItemOutcome CreateItem(string path, bool isFolder)
        {
            var outcome = new ItemOutcome { Path = path };
            try
            {
                if (isFolder ? Directory.Exists(path) : File.Exists(path))
                {
                    outcome.Status = ItemStatus.Kept;
                    log.Write(LogLevel.Info, "CreateItem", "Already there, not changed: " + path);
                }
                else if (previewOnly)
                {
                    outcome.Status = ItemStatus.Preview;
                    log.Write(LogLevel.Info, "CreateItem", "Would create: " + path);
                }
                else
                {
                    if (isFolder) { Directory.CreateDirectory(path); } else { WriteReadme(path); }
                    if (!(isFolder ? Directory.Exists(path) : File.Exists(path)))
                    {
                        throw new Exception("Windows reported no error, but the item is not there.");
                    }
                    outcome.Status = ItemStatus.Created;
                    log.Write(LogLevel.Info, "CreateItem", "Created: " + path);
                }
            }
            catch (Exception exception)
            {
                outcome.Status = ItemStatus.Failed;
                outcome.Code = ErrorCodes.Get(exception);
                outcome.Problem = exception.Message;
                string codeText = ErrorCodes.GetText(ResultState.Error, outcome.Code);
                string message = "Could not create: " + path + ". " + outcome.Problem + " " + codeText;
                log.Write(LogLevel.Error, "CreateItem", message.Trim());
            }
            return outcome;
        }

        private void WriteReadme(string path)
        {
            string[] lines = { "# " + choice.Name, "", choice.Description };
            File.WriteAllLines(path, lines, Encoding.UTF8);
        }

        private static WizardResult GetResult(
            List<ItemOutcome> outcomes, int itemCount, string root, bool alreadyThere)
        {
            List<ItemOutcome> failed = outcomes.Where(item => item.Status == ItemStatus.Failed).ToList();
            int createdCount = outcomes.Count(item => item.Status == ItemStatus.Created);
            int skippedCount = itemCount - outcomes.Count;
            string counts = string.Format(
                "Created {0}, failed {1}, not started {2}.", createdCount, failed.Count, skippedCount);

            if (failed.Count > 0 && failed[0].Path == root)
            {
                return new WizardResult(ResultState.Error, "The folder wasn't created", failed[0].Problem)
                {
                    NextStep = "Fix this or choose another location, then run this again.",
                    Code = failed[0].Code,
                    ExitCode = 2
                };
            }
            // Checked before a stop, so stopping never hides a failure.
            if (failed.Count > 0)
            {
                string names = string.Join(", ", failed.Select(item => Path.GetFileName(item.Path)));
                IEnumerable<string> codes = failed.Select(item => item.Code).Where(code => code != "").Distinct();
                string text = counts + " Failed: " + names + ". " + failed[0].Problem;
                return new WizardResult(ResultState.Warning, "Some items weren't created", text)
                {
                    NextStep = "Add those items yourself, or run this again.",
                    Code = string.Join(", ", codes),
                    ExitCode = 1
                };
            }
            if (skippedCount > 0)
            {
                return new WizardResult(ResultState.Warning, "You stopped before it finished", counts)
                {
                    NextStep = "Run this again to add the rest.",
                    ExitCode = 1
                };
            }
            if (outcomes.Any(item => item.Status == ItemStatus.Preview))
            {
                return new WizardResult(ResultState.Info, "Preview finished", "Nothing was created or changed.")
                {
                    NextStep = "The log lists what would be created."
                };
            }
            if (alreadyThere)
            {
                string text = "Missing items were added and nothing was overwritten. " + counts;
                return new WizardResult(ResultState.Warning, "The folder was already there", text)
                {
                    NextStep = "Check that " + root + " is the folder you meant."
                };
            }
            string readyText = root + " is ready to use. " + counts;
            return new WizardResult(ResultState.Success, "The folder was created", readyText);
        }
    }

    /// <summary>The pages of this wizard. The base class does everything that is the same in every wizard.</summary>
    public sealed class ProjectFolderWindow : WizardWindow
    {
        public const string LogNamePrefix = "ProjectFolder-Create";

        private ProjectFolderChoice choice;

        public ProjectFolderWindow(WizardLog log, bool previewOnly) : base(log, previewOnly)
        {
            // Add your own steps before Review. Each needs a panel called <name>Page in the XAML, and the
            // control that gets the keyboard focus.
            AddStep("Details", "Name the folder", "NameBox");
            AddStep("Options", "Choose options", "SubfoldersTab");
            ActionLabel = "_Create folder";
            ProgressTitle = "Creating the folder";

            Find<TextBox>("LocationBox").Text = Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments);
            Find<Button>("BrowseButton").Click += delegate { SelectLocation(); };
        }

        /// <summary>Says what must be fixed first, such as admin rights or a missing file.</summary>
        protected override string GetPrerequisiteProblem()
        {
            return "";
        }

        protected override bool CheckStep(string step)
        {
            if (step == "Details")
            {
                string nameProblem = ProjectFolderChecks.GetNameProblem(Find<TextBox>("NameBox").Text);
                string locationProblem =
                    ProjectFolderChecks.GetLocationProblem(Find<TextBox>("LocationBox").Text);
                // Shown in reverse order, so the focus ends on the first field with a problem.
                ShowFieldProblem("Location", locationProblem);
                ShowFieldProblem("Name", nameProblem);
                return nameProblem == "" && locationProblem == "";
            }

            string problem = ProjectFolderChecks.GetDescriptionProblem(Find<TextBox>("DescriptionBox").Text);
            if (problem != "")
            {
                // The field may be on a hidden tab, so open that tab and name it.
                var tabs = Find<TabControl>("OptionTabs");
                tabs.SelectedItem = Find<TabItem>("ReadmeTab");
                tabs.UpdateLayout();
                ShowPageMessage(ResultState.Error, "Check the Readme tab", "The description is too long.", "");
            }
            ShowFieldProblem("Description", problem);
            return problem == "";
        }

        protected override IList<ReviewRow> ReadChoices()
        {
            string[] names = { "Docs", "Scripts", "Reports" };
            choice = new ProjectFolderChoice
            {
                Name = Find<TextBox>("NameBox").Text,
                Location = Find<TextBox>("LocationBox").Text,
                Subfolders = names.Where(name => Find<CheckBox>(name + "Check").IsChecked == true).ToList(),
                AddReadme = Find<CheckBox>("ReadmeCheck").IsChecked == true,
                Description = Find<TextBox>("DescriptionBox").Text
            };
            string subfolderText = string.Join(", ", choice.Subfolders);
            return new List<ReviewRow>
            {
                new ReviewRow("Folder name", choice.Name),
                new ReviewRow("Location", choice.Location),
                new ReviewRow("Subfolders", subfolderText == "" ? "None" : subfolderText),
                new ReviewRow("Readme file", choice.AddReadme ? "Yes" : "No"),
                new ReviewRow("Description", choice.Description == "" ? "None" : choice.Description)
            };
        }

        protected override WizardResult DoWork(IProgress<WizardProgress> progress, CancellationToken stop)
        {
            return new ProjectFolderWork(choice, Log, PreviewOnly).Run(progress, stop);
        }

        private void SelectLocation()
        {
            var box = Find<TextBox>("LocationBox");
            // .NET Framework has no folder picker for WPF, so this is the one from Windows Forms.
            using (var picker = new System.Windows.Forms.FolderBrowserDialog())
            {
                picker.SelectedPath = box.Text;
                if (picker.ShowDialog() == System.Windows.Forms.DialogResult.OK) { box.Text = picker.SelectedPath; }
            }
        }
    }

    // ----- Shared parts: start and end -----

    public static class Program
    {
        [STAThread]
        public static int Main(string[] arguments)
        {
            Stopwatch duration = Stopwatch.StartNew();
            WizardLog log = null;
            int exitCode = 2;
            try
            {
                StartOptions options = StartOptions.Read(arguments);
                log = WizardLog.Open(options.LogFolder, ProjectFolderWindow.LogNamePrefix, options.ToString());
                var window = new ProjectFolderWindow(log, options.PreviewOnly);
                exitCode = window.Run(options.Theme);
            }
            catch (Exception exception)
            {
                string codeText = ErrorCodes.GetText(ResultState.Error, ErrorCodes.Get(exception));
                string message = (exception.Message + " " + codeText).Trim();
                if (log != null) { log.Write(LogLevel.Error, "Main", message); }
                // A standard message box, because there is no window to show the error in.
                MessageBox.Show(
                    "Error: " + message, "Couldn't open the window", MessageBoxButton.OK, MessageBoxImage.Error);
            }
            if (log != null)
            {
                string[] outcomes = { "Done or cancelled", "Finished with problems", "Failed" };
                log.Write(LogLevel.Info, "Main", string.Format(
                    "End. {0}, exit code {1}, {2:0} seconds",
                    outcomes[exitCode], exitCode, duration.Elapsed.TotalSeconds));
            }
            return exitCode;
        }
    }

    /// <summary>Reads the same parameters as the PowerShell version.</summary>
    public sealed class StartOptions
    {
        public string Theme { get; private set; }
        public string LogFolder { get; private set; }
        public bool PreviewOnly { get; private set; }

        public static StartOptions Read(string[] arguments)
        {
            var options = new StartOptions
            {
                Theme = "System",
                LogFolder = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "logs")
            };
            for (int index = 0; index < arguments.Length; index++)
            {
                string name = arguments[index].ToLowerInvariant();
                if (name == "-whatif")
                {
                    options.PreviewOnly = true;
                    continue;
                }
                if (name != "-theme" && name != "-logfolder")
                {
                    throw new ArgumentException("Unknown parameter: " + arguments[index] + ".");
                }
                index++;
                if (index == arguments.Length) { throw new ArgumentException(name + " needs a value."); }
                if (name == "-logfolder") { options.LogFolder = Path.GetFullPath(arguments[index]); }
                if (name == "-theme") { options.Theme = ReadTheme(arguments[index]); }
            }
            return options;
        }

        public override string ToString()
        {
            return "LogFolder=" + LogFolder + ", Theme=" + Theme + ", WhatIf=" + PreviewOnly;
        }

        private static string ReadTheme(string value)
        {
            string[] themes = { "System", "Light", "Dark" };
            string match = themes.FirstOrDefault(
                theme => theme.Equals(value, StringComparison.OrdinalIgnoreCase));
            if (match == null) { throw new ArgumentException("Theme must be System, Light or Dark."); }
            return match;
        }
    }

    // ----- Shared parts: results, codes and log -----

    public enum ResultState { Success, Warning, Error, Info }

    public enum LogLevel { Info, Success, Warning, Error }

    /// <summary>How the work ended, for the result page and the log.</summary>
    public sealed class WizardResult
    {
        public WizardResult(ResultState state, string heading, string text)
        {
            State = state;
            Heading = heading;
            Text = text;
            NextStep = "";
            Code = "";
        }

        public ResultState State { get; private set; }
        public string Heading { get; private set; }
        public string Text { get; private set; }
        public string NextStep { get; set; }

        /// <summary>The code Windows or an installer returned, unchanged. Empty when there is none.</summary>
        public string Code { get; set; }
        public int ExitCode { get; set; }
    }

    public sealed class ReviewRow
    {
        public ReviewRow(string setting, string value)
        {
            Setting = setting;
            Value = value;
        }

        public string Setting { get; private set; }
        public string Value { get; private set; }
    }

    /// <summary>
    /// How far the work is. Work that is one long step, such as an installer, reports a StepCount of 0 for a
    /// moving bar without a count, and sets CanStop to false when stopping halfway would do harm.
    /// </summary>
    public sealed class WizardProgress
    {
        public WizardProgress(string stepText, int stepsDone, int stepCount)
        {
            StepText = stepText;
            StepsDone = stepsDone;
            StepCount = stepCount;
            CanStop = true;
        }

        public string StepText { get; private set; }
        public int StepsDone { get; private set; }
        public int StepCount { get; private set; }
        public bool CanStop { get; set; }
    }

    public static class ErrorCodes
    {
        /// <summary>
        /// Returns the Windows error code behind an exception, such as 0x80070005 for access denied, or an
        /// empty string when there is only a general code that says nothing.
        /// </summary>
        public static string Get(Exception exception)
        {
            Exception innermost = exception.GetBaseException();
            var programError = innermost as Win32Exception;
            if (programError != null)
            {
                return programError.NativeErrorCode.ToString(CultureInfo.InvariantCulture);
            }
            string code = "0x" + innermost.HResult.ToString("X8", CultureInfo.InvariantCulture);
            // What .NET gives every plain exception.
            return code == "0x80131500" || code == "0x80131501" ? "" : code;
        }

        /// <summary>Words a code the same way on the screen and in the log.</summary>
        public static string GetText(ResultState state, string code)
        {
            if (code == "") { return ""; }
            // A warning such as 3010 (restart needed) isn't an error, so it isn't called one.
            return (state == ResultState.Error ? "Error code: " : "Code: ") + code;
        }
    }

    /// <summary>Writes the logging-standards format. Replace it with your shared logging library.</summary>
    public sealed class WizardLog
    {
        private readonly object writeLock = new object();

        private WizardLog(string path)
        {
            FilePath = path;
            Problem = "";
        }

        public string FilePath { get; private set; }

        /// <summary>Why the log is incomplete, or an empty string.</summary>
        public string Problem { get; private set; }

        public static WizardLog Open(string folder, string namePrefix, string parameters)
        {
            Directory.CreateDirectory(folder);
            string time = DateTime.Now.ToString("yyyyMMdd_HHmmss", CultureInfo.InvariantCulture);
            var log = new WizardLog(Path.Combine(folder, namePrefix + "-" + time + ".log"));
            AssemblyName program = Assembly.GetExecutingAssembly().GetName();
            log.Write(LogLevel.Info, "Main", string.Format(
                "Start. {0} {1}, computer {2}, account {3}, .NET {4}, parameters: {5}",
                program.Name, program.Version.ToString(3), Environment.MachineName, Environment.UserName,
                Environment.Version, parameters));
            return log;
        }

        public void Write(LogLevel level, string component, string message)
        {
            string time = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss", CultureInfo.InvariantCulture);
            // One event per line, even when an error message has several.
            string oneLine = Regex.Replace(message, @"\s*[\r\n]+\s*", " ");
            string line = string.Format("{0} [{1}] [{2}] {3}", time, level, component, oneLine);
            try
            {
                // The window and the background work can both write.
                lock (writeLock) { File.AppendAllText(FilePath, line + Environment.NewLine, Encoding.UTF8); }
            }
            catch (Exception exception)
            {
                // A full disk mustn't stop the work halfway. The result page says that the log is incomplete.
                Problem = exception.Message;
            }
        }
    }

    // ----- Shared parts: colors and icons -----

    /// <summary>
    /// The same colors and icons as template-wizard.ps1. Change them there too: its tests compare the two files
    /// and check the contrast.
    /// </summary>
    public static class WizardTheme
    {
        public static readonly Dictionary<string, string> Light = new Dictionary<string, string>
        {
            { "Window", "#FFFFFF" }, { "Surface", "#F7F7F7" }, { "Text", "#191919" }, { "Muted", "#5C5C5C" },
            { "Divider", "#E0E0E0" }, { "ControlBorder", "#767676" }, { "Accent", "#1B66BD" },
            { "OnAccent", "#FFFFFF" }, { "Success", "#0A7A1C" }, { "Warning", "#8F5600" },
            { "Error", "#C42B2C" }, { "Info", "#1B66BD" }, { "OnStatus", "#FFFFFF" }
        };

        public static readonly Dictionary<string, string> Dark = new Dictionary<string, string>
        {
            { "Window", "#191919" }, { "Surface", "#262626" }, { "Text", "#EFEFEF" }, { "Muted", "#ABABAB" },
            { "Divider", "#3A3A3A" }, { "ControlBorder", "#8A8A8A" }, { "Accent", "#62AAF5" },
            { "OnAccent", "#191919" }, { "Success", "#4CC764" }, { "Warning", "#FBB315" },
            { "Error", "#FF8A8A" }, { "Info", "#62AAF5" }, { "OnStatus", "#191919" }
        };

        private const string Circle = "M 12,1 A 11,11 0 1 1 11.99,1 Z";
        private const string Triangle = "M 12,1.5 L 23.5,22 L 0.5,22 Z";
        private const string Octagon =
            "M 7.5,1 L 16.5,1 L 23,7.5 L 23,16.5 L 16.5,23 L 7.5,23 L 1,16.5 L 1,7.5 Z";

        /// <summary>Icons are drawn on a 24 x 24 grid, because WPF shows emoji in black and white.</summary>
        public static string GetIconShape(ResultState state)
        {
            if (state == ResultState.Warning) { return Triangle; }
            return state == ResultState.Error ? Octagon : Circle;
        }

        public static string GetIconMark(ResultState state)
        {
            switch (state)
            {
                case ResultState.Success: return "M 6.5,12.5 L 10.5,16.5 L 17.5,8";
                case ResultState.Warning: return "M 12,8.5 L 12,14.5 M 12,17 L 12,19.5";
                case ResultState.Error: return "M 7.5,7.5 L 16.5,16.5 M 16.5,7.5 L 7.5,16.5";
                default: return "M 12,5.5 L 12,8 M 12,10.5 L 12,18.5";
            }
        }

        /// <summary>Turns the chosen theme into brushes, one for each color name.</summary>
        public static Dictionary<string, Brush> GetBrushes(string choice)
        {
            // Someone who turned on high contrast needs it, so it wins over the choice in the window.
            if (SystemParameters.HighContrast) { return GetHighContrastBrushes(); }
            var converter = new BrushConverter();
            return (IsDark(choice) ? Dark : Light).ToDictionary(
                color => color.Key, color => (Brush)converter.ConvertFromString(color.Value));
        }

        public static bool IsDark(string choice)
        {
            if (choice != "System") { return choice == "Dark"; }
            const string key = @"HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize";
            // The value is missing on some Windows versions. Light is the Windows default.
            object setting = Registry.GetValue(key, "AppsUseLightTheme", 1);
            return setting is int && (int)setting == 0;
        }

        private static Dictionary<string, Brush> GetHighContrastBrushes()
        {
            Dictionary<string, Brush> brushes = Light.Keys.ToDictionary(
                name => name, name => (Brush)SystemColors.WindowTextBrush);
            brushes["Window"] = SystemColors.WindowBrush;
            brushes["Surface"] = SystemColors.WindowBrush;
            brushes["OnStatus"] = SystemColors.WindowBrush;
            brushes["Accent"] = SystemColors.HighlightBrush;
            brushes["OnAccent"] = SystemColors.HighlightTextBrush;
            return brushes;
        }
    }

    // ----- Shared parts: window -----

    /// <summary>Everything that is the same in every wizard: pages, buttons, theme, messages and results.</summary>
    public abstract class WizardWindow : Window
    {
        private const string Review = "Review";
        private const string Progress = "Progress";
        private const string Result = "Result";

        private readonly List<string> steps = new List<string>();
        private readonly Dictionary<string, string> titles = new Dictionary<string, string>();
        private readonly Dictionary<string, string> firstControls = new Dictionary<string, string>();
        private readonly Window layout;
        private string page = "";
        private string theme = "System";
        private bool canStop = true;
        private CancellationTokenSource running;
        private WizardResult finalResult;

        protected WizardWindow(WizardLog log, bool previewOnly)
        {
            Log = log;
            PreviewOnly = previewOnly;
            ActionLabel = "_Start";
            ProgressTitle = "Working";
            layout = LoadLayout();
            TakeOverLayout();
            RegisterEvents();
        }

        protected WizardLog Log { get; private set; }
        protected bool PreviewOnly { get; private set; }
        protected string ActionLabel { get; set; }
        protected string ProgressTitle { get; set; }

        protected abstract string GetPrerequisiteProblem();

        /// <summary>Shows any problem beside its field, and returns true when the whole step is fine.</summary>
        protected abstract bool CheckStep(string step);

        /// <summary>Reads the window into your own object, and lists every setting, defaults included.</summary>
        protected abstract IList<ReviewRow> ReadChoices();

        /// <summary>Does the work. It runs in the background, so it must not touch the window.</summary>
        protected abstract WizardResult DoWork(IProgress<WizardProgress> progress, CancellationToken stop);

        /// <summary>Shows the window, waits until it closes and returns the exit code.</summary>
        public int Run(string startTheme)
        {
            theme = startTheme;
            steps.Add(Review);
            titles[Review] = "Review your choices";
            titles[Progress] = ProgressTitle;
            titles[Result] = "Result";
            Find<RadioButton>("Theme" + startTheme).IsChecked = true;
            ShowDialog();

            if (finalResult != null) { return finalResult.ExitCode; }
            Log.Write(LogLevel.Info, "Run", "Cancelled before any work. Nothing was changed.");
            return 0;
        }

        protected void AddStep(string name, string title, string firstControl)
        {
            steps.Add(name);
            titles[name] = title;
            firstControls[name] = firstControl;
        }

        /// <summary>Finds a control by the name it has in the XAML.</summary>
        protected T Find<T>(string name) where T : class
        {
            var control = layout.FindName(name) as T;
            if (control == null)
            {
                throw new InvalidOperationException(
                    "The window has no " + typeof(T).Name + " called " + name + ".");
            }
            return control;
        }

        // ----- Messages -----

        /// <summary>Shows a problem under its field and moves the focus there, or clears it when empty.</summary>
        protected void ShowFieldProblem(string field, string problem)
        {
            var box = Find<TextBox>(field + "Box");
            string text = problem == "" ? "" : "Error: " + problem;
            SetOptionalText(field + "Error", text);
            box.SetResourceReference(
                Control.BorderBrushProperty, problem == "" ? "ControlBorderBrush" : "ErrorBrush");
            // The focus color would hide the red border, so the style checks this tag.
            box.Tag = problem == "" ? null : "Problem";
            // Screen readers read this along with the field's name.
            AutomationProperties.SetHelpText(box, text);
            if (problem != "") { box.Focus(); }
        }

        /// <summary>Shows the bar at the top of the page, for a problem that isn't about one field.</summary>
        protected void ShowPageMessage(ResultState state, string heading, string text, string code)
        {
            DrawIcon("Message", state);
            var headingBlock = Find<TextBlock>("MessageHeading");
            headingBlock.Text = state + ": " + heading;
            headingBlock.SetResourceReference(TextBlock.ForegroundProperty, state + "Brush");
            Find<TextBlock>("MessageText").Text = text;
            SetOptionalText("MessageCode", ErrorCodes.GetText(state, code));
            var bar = Find<Border>("MessageBar");
            bar.SetResourceReference(Border.BorderBrushProperty, state + "Brush");
            bar.Visibility = Visibility.Visible;
        }

        private void ShowResult(WizardResult result)
        {
            finalResult = result;
            string codeText = ErrorCodes.GetText(result.State, result.Code);
            // The log levels have the same names as the states.
            var level = (LogLevel)Enum.Parse(typeof(LogLevel), result.State.ToString());
            Log.Write(level, "ShowResult", (result.Heading + ". " + result.Text + " " + codeText).Trim());

            DrawIcon("Result", result.State);
            var heading = Find<TextBlock>("ResultHeading");
            heading.Text = result.State + ": " + result.Heading;
            heading.SetResourceReference(TextBlock.ForegroundProperty, result.State + "Brush");
            Find<TextBlock>("ResultText").Text = result.Text;
            SetOptionalText("ResultNextStep", result.NextStep == "" ? "" : "Next: " + result.NextStep);
            SetOptionalText("ResultCode", codeText);
            string logProblem = Log.Problem == "" ? "" : " (incomplete: " + Log.Problem + ")";
            Find<TextBlock>("ResultLog").Text = "Log: " + Log.FilePath + logProblem;
            ShowPage(Result);
        }

        private void ShowUnexpectedError(Exception exception)
        {
            string code = ErrorCodes.Get(exception);
            string message = exception.GetBaseException().Message;
            ShowPageMessage(ResultState.Error, "Something unexpected went wrong", message, code);
            string codeText = ErrorCodes.GetText(ResultState.Error, code);
            Log.Write(LogLevel.Error, "ShowUnexpectedError", (message + " " + codeText).Trim());
        }

        private void SetOptionalText(string name, string text)
        {
            var block = Find<TextBlock>(name);
            block.Text = text;
            block.Visibility = text == "" ? Visibility.Collapsed : Visibility.Visible;
        }

        private void DrawIcon(string place, ResultState state)
        {
            var shape = Find<System.Windows.Shapes.Path>(place + "Shape");
            var mark = Find<System.Windows.Shapes.Path>(place + "Mark");
            shape.Data = Geometry.Parse(WizardTheme.GetIconShape(state));
            mark.Data = Geometry.Parse(WizardTheme.GetIconMark(state));
            // A resource reference, not a fixed brush, so the icon follows a theme change.
            shape.SetResourceReference(Shape.FillProperty, state + "Brush");
            mark.SetResourceReference(Shape.StrokeProperty, "OnStatusBrush");
        }

        // ----- Pages -----

        private void ShowFirstPage()
        {
            string problem = GetPrerequisiteProblem();
            if (problem == "")
            {
                ShowPage(steps[0]);
                return;
            }
            ShowResult(new WizardResult(ResultState.Error, "This can't start yet", problem)
            {
                NextStep = "Fix this, then open it again. Nothing was changed.",
                ExitCode = 2
            });
        }

        private void ShowPage(string name)
        {
            foreach (string other in titles.Keys)
            {
                Find<FrameworkElement>(other + "Page").Visibility =
                    other == name ? Visibility.Visible : Visibility.Collapsed;
            }
            page = name;
            Find<Border>("MessageBar").Visibility = Visibility.Collapsed;
            Find<TextBlock>("PageTitleText").Text = titles[name];

            // Progress and Result aren't steps the person fills in, so they aren't counted.
            int stepNumber = steps.IndexOf(name) + 1;
            bool isStep = stepNumber > 0;
            SetOptionalText("StepText", isStep ? "Step " + stepNumber + " of " + steps.Count : "");
            UpdateButtons(stepNumber);

            UpdateLayout();
            var scroller = Find<ScrollViewer>("ContentScroller");
            scroller.ScrollToTop();
            // Only a page that is too long needs a stop for the arrow keys.
            scroller.Focusable = scroller.ScrollableHeight > 0;
            // Review and Progress put the focus on the title, so a second Enter can't stop work that just started.
            string focusName = name == Result ? "ResultHeading" : "PageTitleText";
            if (firstControls.ContainsKey(name)) { focusName = firstControls[name]; }
            Find<UIElement>(focusName).Focus();
        }

        private void UpdateButtons(int stepNumber)
        {
            var next = Find<Button>("NextButton");
            var cancel = Find<Button>("CancelButton");
            string actionLabel = PreviewOnly ? "_Preview" : ActionLabel;
            next.Content = page == Review ? actionLabel : "_Next";
            next.Visibility = stepNumber > 0 ? Visibility.Visible : Visibility.Collapsed;
            Find<Button>("BackButton").Visibility = stepNumber > 1 ? Visibility.Visible : Visibility.Collapsed;
            cancel.IsEnabled = true;
            cancel.Content = page == Progress ? "Stop" : page == Result ? "Close" : "Cancel";
        }

        private async Task GoForward()
        {
            Find<Border>("MessageBar").Visibility = Visibility.Collapsed;
            if (page == Review)
            {
                await RunWork();
                return;
            }
            if (!CheckStep(page)) { return; }
            string nextPage = steps[steps.IndexOf(page) + 1];
            if (nextPage == Review)
            {
                Find<ItemsControl>("ReviewList").ItemsSource = ReadChoices();
                Find<TextBlock>("ReviewIntro").Text = PreviewOnly
                    ? "Preview only: nothing will be created or changed."
                    : "Nothing has been changed yet. Choose Back to change a setting.";
            }
            ShowPage(nextPage);
        }

        private async Task RunWork()
        {
            Log.Write(LogLevel.Info, "RunWork", "Confirmed. Work started.");
            running = new CancellationTokenSource();
            CancellationToken stop = running.Token;
            // Progress<T> brings each report back to the window's thread.
            var progress = new Progress<WizardProgress>(ShowProgress);
            ShowPage(Progress);
            ShowProgress(new WizardProgress("Starting", 0, 1));

            WizardResult result;
            try
            {
                result = await Task.Run(() => DoWork(progress, stop));
            }
            catch (Exception exception)
            {
                string message = exception.GetBaseException().Message;
                result = new WizardResult(ResultState.Error, "Something unexpected went wrong", message)
                {
                    NextStep = "Copy the details and send them to support.",
                    Code = ErrorCodes.Get(exception),
                    ExitCode = 2
                };
            }
            running.Dispose();
            running = null;
            ShowResult(result);
        }

        private void ShowProgress(WizardProgress progress)
        {
            // A last report can arrive after the work has ended.
            if (running == null) { return; }
            bool isCounted = progress.StepCount > 0;
            var meter = Find<ProgressBar>("ProgressMeter");
            meter.IsIndeterminate = !isCounted;
            string text = progress.StepText;
            if (isCounted)
            {
                meter.Maximum = progress.StepCount;
                meter.Value = progress.StepsDone;
                text += string.Format(" ({0} of {1} done)", progress.StepsDone, progress.StepCount);
            }
            bool isStopping = running.IsCancellationRequested;
            Find<TextBlock>("ProgressText").Text = isStopping ? "Stopping after the current item" : text;
            canStop = progress.CanStop;
            Find<Button>("CancelButton").IsEnabled = canStop && !isStopping;
        }

        private void RequestStop()
        {
            if (!canStop) { return; }
            running.Cancel();
            Find<TextBlock>("ProgressText").Text = "Stopping after the current item";
            Find<Button>("CancelButton").IsEnabled = false;
        }

        private void CopyDetails()
        {
            string[] names = { "ResultHeading", "ResultText", "ResultNextStep", "ResultCode", "ResultLog" };
            IEnumerable<string> lines = names.Select(name => Find<TextBlock>(name).Text).Where(text => text != "");
            Clipboard.SetText(string.Join(Environment.NewLine, lines));
            Find<Button>("CopyDetailsButton").Content = "Copied";
        }

        // ----- Theme -----

        private void ApplyTheme(string choice)
        {
            theme = choice;
            foreach (KeyValuePair<string, Brush> brush in WizardTheme.GetBrushes(choice))
            {
                Resources[brush.Key + "Brush"] = brush.Value;
            }
            foreach (string name in new[] { "System", "Light", "Dark" })
            {
                Find<RadioButton>("Theme" + name).IsEnabled = !SystemParameters.HighContrast;
            }
            SetTitleBarTheme(!SystemParameters.HighContrast && WizardTheme.IsDark(choice));
        }

        private void SetTitleBarTheme(bool dark)
        {
            IntPtr handle = new WindowInteropHelper(this).Handle;
            // There is no handle until the window is on screen. OnSourceInitialized calls this again.
            if (handle == IntPtr.Zero) { return; }
            const int useDarkMode = 20;
            int value = dark ? 1 : 0;
            // The title bar is only decoration. Older Windows versions refuse and keep the light one.
            NativeMethods.DwmSetWindowAttribute(handle, useDarkMode, ref value, sizeof(int));
        }

        private static class NativeMethods
        {
            [DllImport("dwmapi.dll")]
            internal static extern int DwmSetWindowAttribute(IntPtr window, int attribute, ref int value, int size);
        }

        // ----- Setup and events -----

        private static Window LoadLayout()
        {
            using (Stream xaml = Assembly.GetExecutingAssembly().GetManifestResourceStream("Wizard.xaml"))
            {
                if (xaml == null)
                {
                    throw new InvalidOperationException(
                        "The window file is missing. Build it as template-wizard.cs says.");
                }
                return (Window)XamlReader.Load(xaml);
            }
        }

        /// <summary>Moves the content and settings of the XAML window into this one.</summary>
        private void TakeOverLayout()
        {
            object content = layout.Content;
            layout.Content = null;
            Resources = layout.Resources;
            Title = layout.Title;
            Width = layout.Width;
            Height = layout.Height;
            MinWidth = layout.MinWidth;
            MinHeight = layout.MinHeight;
            FontFamily = layout.FontFamily;
            FontSize = layout.FontSize;
            UseLayoutRounding = true;
            WindowStartupLocation = WindowStartupLocation.CenterScreen;
            SetResourceReference(BackgroundProperty, "WindowBrush");
            SetResourceReference(ForegroundProperty, "TextBrush");
            // At high display scaling the screen can be shorter than the window, which would hide the buttons.
            MaxHeight = SystemParameters.WorkArea.Height;
            MaxWidth = SystemParameters.WorkArea.Width;
            Content = content;
        }

        private void RegisterEvents()
        {
            Find<Button>("NextButton").Click += async delegate { await GoForward(); };
            Find<Button>("BackButton").Click += delegate { ShowPage(steps[steps.IndexOf(page) - 1]); };
            Find<Button>("CopyDetailsButton").Click += delegate { CopyDetails(); };
            Find<Button>("OpenLogButton").Click += delegate
            {
                Process.Start("notepad.exe", "\"" + Log.FilePath + "\"");
            };
            Find<RadioButton>("ThemeSystem").Checked += delegate { ApplyTheme("System"); };
            Find<RadioButton>("ThemeLight").Checked += delegate { ApplyTheme("Light"); };
            Find<RadioButton>("ThemeDark").Checked += delegate { ApplyTheme("Dark"); };
            // Without this, an error in any handler would close the window without a word.
            Dispatcher.UnhandledException += (sender, failure) =>
            {
                failure.Handled = true;
                ShowUnexpectedError(failure.Exception);
            };
        }

        protected override void OnSourceInitialized(EventArgs e)
        {
            base.OnSourceInitialized(e);
            ApplyTheme(theme);
        }

        protected override void OnContentRendered(EventArgs e)
        {
            base.OnContentRendered(e);
            ShowFirstPage();
        }

        /// <summary>Picks up a Windows theme change made while the window was in the background.</summary>
        protected override void OnActivated(EventArgs e)
        {
            base.OnActivated(e);
            ApplyTheme(theme);
        }

        /// <summary>Stops a held-down Enter from running through the review page and starting the work.</summary>
        protected override void OnPreviewKeyDown(KeyEventArgs e)
        {
            if (e.IsRepeat && e.Key == Key.Return) { e.Handled = true; }
            base.OnPreviewKeyDown(e);
        }

        /// <summary>Cancel, Stop, Close, Esc and the X in the corner all arrive here.</summary>
        protected override void OnClosing(CancelEventArgs e)
        {
            if (running != null)
            {
                e.Cancel = true;
                RequestStop();
            }
            base.OnClosing(e);
        }
    }
}
