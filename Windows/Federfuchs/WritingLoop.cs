using System.Runtime.InteropServices;
using Federfuchs.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;

namespace Federfuchs;

internal sealed partial class MainWindow
{
    private enum VisitKind { Paw, Sample, YouTube }
    private CancellationTokenSource? trip;
    private long lastRefresh;
    private bool manualWarning;
    private ReminderStage phase;
    private static readonly ReminderSettings immediate = new() { Minutes = 1, CloseYouTube = true };

    [DllImport("user32.dll")] private static extern nint OpenInputDesktop(uint flags, bool inherit, uint access);
    [DllImport("user32.dll")] private static extern bool CloseDesktop(nint desktop);
    private static bool SessionAvailable()
    {
        nint desktop = OpenInputDesktop(0, false, 1);
        if (desktop == 0) return false;
        CloseDesktop(desktop);
        return true;
    }

    private void Tick()
    {
        if (closed) return;
        long ms = Environment.TickCount64;
        var now = DateTimeOffset.Now;
        bool visible = AppWindow.IsVisible && !IsIconic(hwnd);
        int count = counter.TakeCount();
        if (count > 0 && state.Global && (!active || route == Route.Home)) Count(count);
        if (dirty && ms - savedAt >= 1800) Flush();
        if (notice != null && ms >= noticeEnd) { notice = null; DisplayNotice(); }
        if (miniControl?.Visibility == Visibility.Visible && ms >= hideControlAt) HideMiniControl();
        if (state.Clock.Advance(now))
        {
            ResetReminder(); Changed();
            Notify(state.Clock.OnBreak ? "Zeit für eine Pause!" : "Pause vorbei. Bereit für die nächste Runde?");
            if (route == Route.Timer) Refresh();
        }
        if (ms - lastRefresh >= 200 || !visible)
        {
            lastRefresh = ms;
            bool eligible = route == Route.Home && visible && (manualWarning ||
                (!state.Paused && Game.Active != null && Game.Reward == null && !state.Clock.OnBreak &&
                 (state.Global || active)));
            if ((reminder.Visible || outside) && (!visible || !SessionAvailable())) ResetReminder();
            var options = manualWarning ? immediate : state.Reminders;
            if (original != null || (!bridge.IsConnected && !manualWarning))
                options = new() { Enabled = options.Enabled, Minutes = options.Minutes, CloseYouTube = false };
            if (trip == null)
            {
                reminder.Update(now, options, eligible);
                if (reminder.Visible && !SessionAvailable()) ResetReminder();
                if (reminder.Stage == ReminderStage.Quiet) manualWarning = false;
                if (phase == ReminderStage.Quiet && reminder.Visible) whipStart = ms;
                phase = reminder.Stage;
                currentWarning = phase switch
                {
                    ReminderStage.Waving => "Zeit zum Weiterschreiben!",
                    ReminderStage.Warning => $"YouTube schließt in {reminder.Seconds} s",
                    ReminderStage.Closing => "YouTube wird geprüft …",
                    _ => ""
                };
                if (phase == ReminderStage.Closing) StartVisit(VisitKind.YouTube);
            }
            if (visible) UpdateStatus();
        }
        if (visible) DrawScene();
    }

    private void Count(int count)
    {
        if (count <= 0) return;
        ResetReminder();
        if (state.Paused || Game.Reward != null || Game.Active == null) { UpdateStatus(); return; }
        var now = DateTimeOffset.Now;
        typingUntil = now.AddMilliseconds(550);
        sleepAt = now.AddSeconds(9);
        for (int i = 0; i < count && Game.TypeKey(now); i++) { }
        Changed();
        if (Game.Reward != null)
        {
            Flush();
            if (route != Route.Home) Notify("Geschafft! Im Atelier wartet dein Abschluss.");
            Refresh();
        }
        else
        {
            reminder.Wrote(now);
            UpdateStatus();
        }
    }

    private void ResetReminder()
    {
        trip?.Cancel();
        reminder.Reset();
        manualWarning = false;
        phase = ReminderStage.Quiet;
        currentWarning = "";
    }

    private void ManualCountdown()
    {
        if (!CanCloseTabs()) return;
        ResetReminder();
        Go(Route.Home);
        manualWarning = true;
        reminder.Wrote(DateTimeOffset.Now.AddMinutes(-1));
    }

    private bool CanCloseTabs()
    {
        if (original == null && state.Reminders.Enabled && state.Reminders.CloseYouTube && bridge.IsConnected)
            return true;
        Notify("Aktiviere YouTube in den Einstellungen und verbinde die Erweiterung.");
        return false;
    }

    private async void StartVisit(VisitKind kind)
    {
        if (closed) return;
        if (trip != null) { ResetReminder(); return; }
        if (kind == VisitKind.YouTube && !CanCloseTabs()) { ResetReminder(); return; }
        if (kind != VisitKind.YouTube) ResetReminder();
        if (kind == VisitKind.Sample) Go(Route.Home);
        using var source = new CancellationTokenSource();
        trip = source;
        var token = source.Token;
        async Task Approach(BrowserTab? target)
        {
            if (!SessionAvailable() || IsIconic(hwnd) || !AppWindow.IsVisible) source.Cancel();
            token.ThrowIfCancellationRequested();
            outside = true;
            DrawScene(true);
            await visit.ApproachAsync(hwnd, target, token);
            int pending = counter.TakeCount();
            if (pending > 0) Count(pending);
            if (!SessionAvailable() || IsIconic(hwnd) || !AppWindow.IsVisible) source.Cancel();
            token.ThrowIfCancellationRequested();
        }
        async Task Return()
        {
            await visit.RetreatAsync(token);
            outside = false;
            if (!closed) DrawScene(true);
        }

        try
        {
            switch (kind)
            {
                case VisitKind.Paw:
                    outside = true;
                    DrawScene(true);
                    await visit.PawAsync(hwnd, token);
                    break;
                case VisitKind.Sample:
                    currentWarning = "Übung am Beispieltab";
                    UpdateStatus();
                    try { await Approach(null); }
                    finally { await Return(); }
                    break;
                case VisitKind.YouTube:
                    currentWarning = "YouTube wird geprüft …";
                    UpdateStatus();
                    int closedTabs = await bridge.CloseYouTubeAsync(Approach, Return, token);
                    token.ThrowIfCancellationRequested();
                    Notify(closedTabs switch
                    {
                        0 => "Kein passender YouTube-Tab gefunden.",
                        1 => "Ein YouTube-Tab geschlossen.",
                        _ => $"{closedTabs} YouTube-Tabs geschlossen."
                    });
                    break;
            }
        }
        catch (OperationCanceledException) { }
        catch (Exception ex) when (ex is IOException or InvalidOperationException or
            System.ComponentModel.Win32Exception or ExternalException or UnauthorizedAccessException)
        {
            if (!closed) Notify("Besuch abgebrochen. Der Fuchs ist zurück.");
        }
        finally
        {
            outside = false;
            trip = null;
            if (!token.IsCancellationRequested) ResetReminder();
            if (!closed) { UpdateStatus(); DrawScene(true); }
        }
    }
}
