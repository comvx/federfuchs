using Federfuchs.Core;
using Microsoft.UI.Input;
using Microsoft.UI.Windowing;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Input;
using System.Runtime.InteropServices;
using Windows.System;
using Windows.UI.Core;
using Windows.UI.ViewManagement;
using WinRT.Interop;

namespace Federfuchs;

internal sealed partial class MainWindow : Window
{
    private enum Route { Home, Projects, Talents, Shop, Mail, Goals, Journal, Settings, Debug, Timer }
    private readonly string savePath = Path.Combine(Environment.GetFolderPath(
        Environment.SpecialFolder.LocalApplicationData), "Federfuchs", "Spielstand.json");
    private Save state = new();
    private Save? original;
    private Game Game => state.Game;
    private readonly nint hwnd;
    private readonly Grid root = new();
    private readonly DispatcherTimer pulse = new() { Interval = TimeSpan.FromMilliseconds(40) };
    private readonly UISettings motion = new();
    private readonly InputCounter counter;
    private readonly BrowserBridge bridge = new();
    private readonly DesktopVisit visit;
    private readonly WritingReminder reminder = new();
    private bool dirty, readOnly, compact, active, outside, closed, loaded;
    private long savedAt;
    private DateTimeOffset typingUntil, sleepAt = DateTimeOffset.Now.AddSeconds(9);
    private Route route;
    private Border? toast;
    private string? notice;
    private long noticeEnd;
    private Route[] Tabs => Game.Minimalist
        ? [Route.Home, Route.Goals, Route.Journal, Route.Shop]
        : [Route.Home, Route.Projects, Route.Talents, Route.Shop, Route.Mail];

    [DllImport("user32.dll")] private static extern uint GetDpiForWindow(nint window);
    [DllImport("user32.dll")] private static extern bool IsIconic(nint window);

    public MainWindow()
    {
        Title = "Federfuchs";
        hwnd = WindowNative.GetWindowHandle(this);
        try { state = SaveStore.Load(savePath); }
        catch (Exception ex) when (ex is IOException or InvalidDataException or UnauthorizedAccessException)
        {
            readOnly = true;
            notice = "Spielstand unlesbar. Die Datei bleibt erhalten. Änderungen sind nur vorübergehend.";
        }
        counter = new InputCounter(hwnd);
        if (state.Global && !counter.SetEnabled(true))
        {
            state.Global = false;
            Notify("Systemweite Zählung derzeit nicht verfügbar.");
        }
        bridge.SetEnabled(state.Reminders.CloseYouTube && state.Reminders.Enabled);
        visit = new((pose, frame) => StudioArt.Desktop(Game.Outfit, Game.Fur, pose, frame));
        root.IsTabStop = true;
        Content = root;
        root.PreviewKeyDown += KeyPressed;
        root.ActualThemeChanged += (_, _) => { if (loaded && !closed) Refresh(); };
        root.Loaded += (_, _) =>
        {
            if (loaded) return;
            loaded = true;
            ApplySize();
            Refresh();
            pulse.Start();
        };
        root.PointerMoved += (_, _) => ShowMiniControl();
        root.PointerExited += (_, _) => HideMiniControl();
        root.DoubleTapped += (_, args) =>
        {
            if (compact) { args.Handled = true; ToggleCompact(); }
        };
        pulse.Tick += (_, _) => Tick();
        Activated += (_, args) =>
        {
            active = args.WindowActivationState != WindowActivationState.Deactivated;
            if (!active) Flush();
        };
        Closed += (_, _) =>
        {
            closed = true;
            pulse.Stop();
            trip?.Cancel();
            visit.Dispose();
            counter.Dispose();
            bridge.Dispose();
            Flush();
        };
        AppWindow.SetIcon(Path.Combine(AppContext.BaseDirectory, "Assets", "AppIcon.ico"));
        ApplySize();
    }

    private void ApplySize()
    {
        if (AppWindow.Presenter is OverlappedPresenter presenter)
        {
            presenter.IsResizable = false;
            presenter.IsMaximizable = false;
            presenter.IsAlwaysOnTop = state.Pinned;
            presenter.SetBorderAndTitleBar(!compact, !compact);
        }
        double scale = GetDpiForWindow(hwnd) / 96.0;
        AppWindow.ResizeClient(new((int)Math.Round((compact ? 320 : 440) * scale),
            (int)Math.Round((compact ? 222 : 528) * scale)));
    }

    private static bool Pressed(VirtualKey key) =>
        (InputKeyboardSource.GetKeyStateForCurrentThread(key) & CoreVirtualKeyStates.Down) != 0;

    private void KeyPressed(object sender, KeyRoutedEventArgs args)
    {
        if (Pressed(VirtualKey.Control))
        {
            args.Handled = true;
            if (args.Key == VirtualKey.D && Pressed(VirtualKey.Shift)) Go(Route.Debug);
            else if (args.Key == VirtualKey.D) StartVisit(VisitKind.Paw);
            else if (args.Key == VirtualKey.K) ToggleCompact();
            else if (args.Key == VirtualKey.P) Pause();
            else if (args.Key == VirtualKey.T) Go(Route.Timer);
            else if (args.Key == VirtualKey.Number1 || args.Key == VirtualKey.Number2 ||
                args.Key == VirtualKey.Number3 || args.Key == VirtualKey.Number4 || args.Key == VirtualKey.Number5)
            {
                int index = (int)args.Key - (int)VirtualKey.Number1;
                if (index < Tabs.Length) Go(Tabs[index]);
            }
            else args.Handled = false;
            return;
        }
        if (args.Key == VirtualKey.Escape)
        {
            if (reminder.Visible || outside) { ResetReminder(); Refresh(); }
            else if (compact) ToggleCompact();
            else if (route == Route.Shop && shopPreview != null) { shopPreview = null; Refresh(); }
            else if (route != Route.Home) Go(Route.Home);
            args.Handled = true;
            return;
        }
        if (route != Route.Home || args.KeyStatus.WasKeyDown || Pressed(VirtualKey.Menu) ||
            args.Key is VirtualKey.Shift or VirtualKey.Control or VirtualKey.Menu or VirtualKey.Tab
            or VirtualKey.LeftWindows or VirtualKey.RightWindows or VirtualKey.CapitalLock) return;
        if (!state.Global) Count(1);
        // A space between words should not press the last clicked button.
        if (args.Key == VirtualKey.Space && Game.Active != null && Game.Reward == null) args.Handled = true;
    }

    private void Go(Route next)
    {
        if (next != Route.Home) ResetReminder();
        if (compact && next != Route.Home) { compact = false; ApplySize(); }
        if (route != next && next == Route.Mail) openedLetter = null;
        route = next;
        Refresh();
    }
    private void ToggleCompact()
    {
        compact = !compact;
        route = Route.Home;
        ApplySize();
        Refresh();
    }
    private void Pause()
    {
        state.Paused = !state.Paused;
        ResetReminder();
        Changed();
        Refresh();
    }
    private void Changed() { if (original == null && !readOnly) dirty = true; }
    private void Flush()
    {
        if (!dirty || original != null || readOnly) return;
        savedAt = Environment.TickCount64;
        try { SaveStore.Write(savePath, state); dirty = false; }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or InvalidDataException)
        {
            if (!closed) Notify("Speichern fehlgeschlagen. Der letzte Spielstand bleibt erhalten.");
        }
    }
    private void Notify(string message)
    {
        notice = message;
        noticeEnd = Environment.TickCount64 + 3500;
        DisplayNotice();
    }
    private void DisplayNotice()
    {
        if (toast == null || closed) return;
        string? message = readOnly ? "Spielstand unlesbar. Änderungen werden nicht gespeichert." : notice;
        toast.Visibility = message == null ? Visibility.Collapsed : Visibility.Visible;
        toast.Child = message == null ? null : new TextBlock
        {
            Text = message, FontSize = 12, Foreground = Paper, TextWrapping = TextWrapping.Wrap,
            TextAlignment = TextAlignment.Center
        };
    }

    private void Refresh()
    {
        if (closed) return;
        root.Children.Clear();
        root.RowDefinitions.Clear();
        scene = null; preview = null; miniControl = null;
        clockText = statusText = progressText = moodText = walletText = disconnectText = null;
        wordBar = null; alert = null;
        root.Background = Paper;
        if (compact)
        {
            root.Children.Add(Studio());
        }
        else
        {
            root.RowDefinitions.Add(new() { Height = new(42) });
            root.RowDefinitions.Add(new() { Height = new(1, GridUnitType.Star) });
            root.RowDefinitions.Add(new() { Height = new(56) });
            root.Children.Add(Header());
            var page = route switch
            {
                Route.Projects => ProjectsPage(), Route.Talents => TalentsPage(), Route.Mail => MailPage(),
                Route.Goals => GoalsPage(), Route.Journal => JournalPage(), Route.Shop => ShopPage(),
                Route.Settings => SettingsPage(), Route.Debug => DebugPage(), Route.Timer => TimerPage(),
                _ => HomePage()
            };
            Grid.SetRow((FrameworkElement)page, 1);
            root.Children.Add(page);
            var nav = Navigation();
            Grid.SetRow((FrameworkElement)nav, 2);
            root.Children.Add(nav);
        }
        toast = new Border
        {
            CornerRadius = new(12), Background = Ink, Padding = new(14, 6, 14, 6),
            HorizontalAlignment = HorizontalAlignment.Center, VerticalAlignment = VerticalAlignment.Bottom,
            Margin = new(8, 0, 8, 6), IsHitTestVisible = false
        };
        if (!compact) Grid.SetRow(toast, 1);
        root.Children.Add(toast);
        if (route == Route.Home) root.Focus(FocusState.Programmatic);
        DisplayNotice();
        UpdateStatus();
        DrawScene(true);
    }

    private UIElement Header()
    {
        var controls = Row(3);
        controls.Children.Add(Glyph("🐾", "Kurz auf den Desktop · Strg+D", () => StartVisit(VisitKind.Paw), outside));
        controls.Children.Add(Glyph("\uE73F", "Kompaktansicht · Strg+K", ToggleCompact));
        controls.Children.Add(Glyph("\uE718", "Immer im Vordergrund", () =>
        {
            state.Pinned = !state.Pinned;
            ApplySize(); Changed(); Refresh();
        }, state.Pinned));
        controls.Children.Add(Glyph("\uE713", "Einstellungen", () =>
            Go(route == Route.Settings ? Route.Home : Route.Settings), route == Route.Settings));
        UIElement title = original == null ? Label("Federfuchs", 19, true) : Btn("Test beenden", EndTest);
        var strip = Pair(title, controls);
        strip.Padding = new(16, 4, 10, 4);
        return strip;
    }

    private UIElement Navigation()
    {
        var nav = new Grid { ColumnSpacing = 4, Padding = new(8, 5, 8, 5), Background = Surface };
        foreach (var tab in Tabs)
        {
            var (text, icon) = tab switch
            {
                Route.Projects => ("Aufträge", "\uE8A5"), Route.Talents => ("Talente", "\uE734"),
                Route.Shop => ("Laden", "\uE719"), Route.Mail => ("Post", "\uE715"),
                Route.Goals => ("Ziele", "\uE7C1"), Route.Journal => ("Journal", "\uE8F1"),
                _ => ("Atelier", "\uE80F")
            };
            if ((tab == Route.Mail && Game.Letters.Any(l => !l.Read)) ||
                (tab == Route.Home && Game.Reward != null)) text += " •";
            var button = Btn(text, () => Go(tab));
            button.Padding = new(0);
            button.HorizontalAlignment = HorizontalAlignment.Stretch;
            button.Background = route == tab ? Tint : Surface;
            var stack = Column(2);
            var symbol = Label(icon, 16);
            symbol.FontFamily = new("Segoe Fluent Icons, Segoe MDL2 Assets");
            var caption = Label(text, 12, true);
            caption.Foreground = symbol.Foreground = route == tab ? Accent : Dim;
            caption.HorizontalAlignment = symbol.HorizontalAlignment = HorizontalAlignment.Center;
            stack.Children.Add(symbol);
            stack.Children.Add(caption);
            button.Content = stack;
            Microsoft.UI.Xaml.Automation.AutomationProperties.SetName(button, text);
            Grid.SetColumn(button, nav.ColumnDefinitions.Count);
            nav.ColumnDefinitions.Add(new() { Width = new(1, GridUnitType.Star) });
            nav.Children.Add(button);
        }
        return nav;
    }
}
