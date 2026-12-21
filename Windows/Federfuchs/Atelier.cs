using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;
using Microsoft.UI.Xaml.Automation;
using Federfuchs.Core;
using System.Runtime.InteropServices;
using Windows.Graphics;

namespace Federfuchs;

internal sealed partial class MainWindow
{
    private TextBlock? clockText, walletText, moodText, statusText, progressText, disconnectText, warningText;
    private ProgressBar? wordBar;
    private Border? alert;
    private Button? miniControl;
    private long hideControlAt;
    private string currentWarning = "";

    [DllImport("user32.dll")] private static extern bool GetCursorPos(out PointInt32 point);

    private UIElement Studio()
    {
        var studio = new Grid { Width = compact ? 320 : 440, Height = 222, Background = Paper };
        scene = new Image { Width = studio.Width, Height = studio.Height, Stretch = Stretch.Fill };
        AutomationProperties.SetName(scene, "Federfuchs am Schreibtisch");
        studio.Children.Add(scene);
        if (compact)
        {
            PointInt32? dragOrigin = null;
            PointInt32 windowOrigin = default;
            scene.PointerPressed += (sender, args) =>
            {
                if (!args.GetCurrentPoint(null).Properties.IsLeftButtonPressed || !GetCursorPos(out var start)) return;
                dragOrigin = start;
                windowOrigin = AppWindow.Position;
                ((Image)sender).CapturePointer(args.Pointer);
            };
            scene.PointerMoved += (_, _) =>
            {
                if (dragOrigin is not { } begin || !GetCursorPos(out var at)) return;
                if (Math.Abs(at.X - begin.X) + Math.Abs(at.Y - begin.Y) > 4)
                    AppWindow.Move(new(windowOrigin.X + at.X - begin.X, windowOrigin.Y + at.Y - begin.Y));
            };
            scene.PointerReleased += (sender, args) =>
            {
                dragOrigin = null;
                ((Image)sender).ReleasePointerCapture(args.Pointer);
            };
            scene.PointerCaptureLost += (_, _) => dragOrigin = null;
            miniControl = Btn("Atelier ↗", ToggleCompact);
            miniControl.VerticalAlignment = VerticalAlignment.Top;
            miniControl.HorizontalAlignment = HorizontalAlignment.Right;
            miniControl.Margin = new(8);
            miniControl.Visibility = Visibility.Collapsed;
            studio.Children.Add(miniControl);
        }
        warningText = Label("", 13, true);
        alert = new Border
        {
            Background = Paper, CornerRadius = new(9), Padding = new(10, 5, 7, 5),
            Margin = new(10), VerticalAlignment = VerticalAlignment.Bottom, Visibility = Visibility.Collapsed,
            Child = Pair(warningText, Btn("Abbrechen", () => { ResetReminder(); Refresh(); }))
        };
        studio.Children.Add(alert);
        return studio;
    }

    private void ShowMiniControl()
    {
        if (miniControl == null) return;
        hideControlAt = Environment.TickCount64 + 2000;
        miniControl.Visibility = Visibility.Visible;
    }

    private void HideMiniControl()
    {
        if (miniControl != null) miniControl.Visibility = Visibility.Collapsed;
    }

    private UIElement HomePage()
    {
        var home = Column(0);
        home.Children.Add(Studio());
        var stats = new Grid { Height = 46, Background = Surface, Padding = new(14, 0, 14, 0) };
        var left = Row(6);
        var wallet = Btn("", () => Go(Route.Shop));
        walletText = Label("", 13, true);
        wallet.Content = walletText;
        left.Children.Add(wallet);
        var mood = Btn("", () =>
        {
            if (Game.Minimalist) { Go(Route.Journal); return; }
            if (Game.Care()) { Changed(); UpdateStatus(); }
            else Notify("Dein Fuchs ist rundum glücklich.");
        });
        moodText = Label("", 13, true);
        mood.Content = moodText;
        left.Children.Add(mood);
        var timerButton = Btn("", () => Go(Route.Timer));
        clockText = Label("", 13, true);
        timerButton.Content = clockText;
        stats.Children.Add(Pair(left, timerButton));
        home.Children.Add(stats);

        var writing = Column(8);
        writing.Padding = new(18, 12, 18, 8);
        if (Game.Reward is { } reward)
        {
            var text = Label(Game.Minimalist ? "Ziel erreicht!" : "Auftrag geschafft!", 22, true);
            text.HorizontalAlignment = HorizontalAlignment.Center;
            writing.Children.Add(text);
            var amount = Label($"{WordCount(reward.Words)}   ·   {CoinCount(reward.Pay)}" +
                (reward.Letter == null ? "" : "   ·   Neue Post"));
            amount.HorizontalAlignment = HorizontalAlignment.Center;
            writing.Children.Add(amount);
            var claim = Btn(Game.Minimalist ? "Zum Journal" : "Lohn abholen", () =>
            {
                if (!Game.Claim()) return;
                Changed(); Flush();
                Go(Game.Minimalist ? Route.Journal : reward.Letter == null ? Route.Projects : Route.Mail);
            }, true);
            claim.HorizontalAlignment = HorizontalAlignment.Center;
            writing.Children.Add(claim);
        }
        else if (Game.Active is { } project)
        {
            var heading = Label(project.Title, 20, true);
            heading.MaxLines = 1;
            heading.TextTrimming = TextTrimming.CharacterEllipsis;
            progressText = Label("", 14, true);
            writing.Children.Add(Pair(heading, progressText));
            wordBar = WritingProgress(project);
            wordBar.Foreground = ActionColor;
            wordBar.Background = Surface;
            writing.Children.Add(wordBar);
            statusText = Label("", 13, false, true);
            writing.Children.Add(Pair(statusText, Btn(state.Paused ? "Weiter" : "Pausieren", Pause)));
            var note = Btn(state.Global ? "Systemweite Zählung an" : "Auch in anderen Apps mitzählen …",
                           () => Go(Route.Settings));
            note.HorizontalAlignment = HorizontalAlignment.Center;
            note.Background = Paper;
            writing.Children.Add(note);
        }
        else
        {
            var question = Label(Game.Minimalist ? "Was möchtest du schreiben?" : "Bereit für die nächste Geschichte?", 20, true);
            question.HorizontalAlignment = HorizontalAlignment.Center;
            writing.Children.Add(question);
            var choose = Btn(Game.Minimalist ? "Wortziel setzen" : "Auftrag wählen",
                             () => Go(Game.Minimalist ? Route.Goals : Route.Projects), true);
            choose.HorizontalAlignment = HorizontalAlignment.Center;
            writing.Children.Add(choose);
        }
        home.Children.Add(writing);
        return home;
    }

    private void UpdateStatus()
    {
        if (walletText != null) walletText.Text = $"●  {Amount(Game.Coins)}";
        if (moodText != null) moodText.Text = Game.Minimalist ? $"Heute {Amount(Game.TodayWords)}" : $"♥  {Game.Mood} %";
        if (clockText != null) clockText.Text = $"{state.Clock.Phase}  {state.Clock.Display(DateTimeOffset.Now)}";
        if (disconnectText != null)
            disconnectText.Text = bridge.IsConnected ? "Browser verbunden" : "Keine Verbindung · Erweiterung in Chrome oder Edge öffnen";
        if (Game.Active is { } project)
        {
            if (progressText != null) progressText.Text = $"{Amount(Game.Words)} / {Amount(project.Words)}";
            if (wordBar != null) wordBar.Value = Game.Words;
            if (statusText != null) statusText.Text = state.Paused ? "Zählung pausiert" :
                $"{Game.PartialKeys} / {Game.KeysPerWord} Anschläge   ·   {CoinCount(Game.Payout(project))}";
        }
        if (miniControl != null) miniControl.Content = (state.Paused ? "Pausiert" : Game.Reward != null ? "Geschafft!" :
            Game.Active is { } goal ? $"{Amount(Game.Words)} / {Amount(goal.Words)}" : "Atelier") + "   ↗";
        if (alert != null && warningText != null)
        {
            warningText.Text = currentWarning;
            alert.Visibility = currentWarning.Length > 0 ? Visibility.Visible : Visibility.Collapsed;
        }
    }
}
