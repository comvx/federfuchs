using Federfuchs.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;

namespace Federfuchs;

internal sealed partial class MainWindow
{
    private UIElement Toggle(string title, bool value, Action<bool> action, bool enabled = true)
    {
        var check = new CheckBox
        {
            Content = title, IsChecked = value, IsEnabled = enabled, Foreground = Ink,
            FontSize = 14, MinHeight = 32, Padding = new(8, 0, 0, 0)
        };
        check.Click += (_, _) => action(check.IsChecked == true);
        return check;
    }

    private Grid Minutes(string title, int value, int max, Action<int> update, bool enabled = true)
    {
        var controls = Row(5);
        var text = Label($"{value} min", 14, true);
        text.Width = 64;
        text.TextAlignment = TextAlignment.Center;
        var less = Btn("−", () => { });
        var more = Btn("+", () => { });
        void Set(int updated)
        {
            value = Math.Clamp(updated, 1, max);
            text.Text = $"{value} min";
            less.IsEnabled = enabled && value > 1;
            more.IsEnabled = enabled && value < max;
            update(value);
            Changed(); UpdateStatus();
        }
        less.IsEnabled = enabled && value > 1;
        more.IsEnabled = enabled && value < max;
        less.Click += (_, _) => Set(value - 1);
        more.Click += (_, _) => Set(value + 1);
        controls.Children.Add(less);
        controls.Children.Add(text);
        controls.Children.Add(more);
        return Pair(Label(title, 14, true), controls);
    }

    private UIElement TimerPage()
    {
        var page = WritingPage("Arbeitszeit und Pause");
        var clock = state.Clock;
        clockText = Label("", 30, true);
        clockText.HorizontalAlignment = HorizontalAlignment.Center;
        page.Children.Add(clockText);
        var buttons = Row(10);
        buttons.HorizontalAlignment = HorizontalAlignment.Center;
        buttons.Children.Add(Btn(clock.Running ? "Anhalten" : clock.Paused == null ? "Starten" : "Weiter", () =>
        {
            clock.Toggle(DateTimeOffset.Now); Changed(); Refresh();
        }, true));
        buttons.Children.Add(Btn("Zurücksetzen", () =>
        {
            clock.Reset(); clock.OnBreak = false;
            Changed(); Refresh();
        }));
        page.Children.Add(buttons);
        var settings = Column();
        settings.Children.Add(Minutes("Arbeitszeit", clock.Work, 120, v => clock.Work = v, !clock.Running && clock.Paused == null));
        settings.Children.Add(Minutes("Pause", clock.Rest, 60, v => clock.Rest = v, !clock.Running && clock.Paused == null));
        page.Children.Add(Card(settings));
        page.Children.Add(Explanation("Nach der Arbeitszeit beginnt die Pause automatisch. Die Schreiberinnerung ruht während der Pause. Zum Ändern der Zeiten setze den Timer zurück."));
        page.Children.Add(Btn("Zum Atelier", () => Go(Route.Home)));
        return Scroll(page);
    }

    private UIElement SettingsPage()
    {
        var page = WritingPage("Einstellungen");
        var modes = Row();
        void ChangeMode(bool free)
        {
            if (Game.Minimalist == free) return;
            ResetReminder();
            Game.Minimalist = free;
            Changed(); Go(free ? Route.Goals : Route.Home);
        }
        modes.Children.Add(Btn("Aufträge", () => ChangeMode(false), !Game.Minimalist));
        modes.Children.Add(Btn("Freies Schreiben", () => ChangeMode(true), Game.Minimalist));
        page.Children.Add(modes);
        page.Children.Add(Explanation("Dein Fortschritt bleibt beim Wechsel erhalten. Beide Modi teilen sich Münzen und Ausstattung."));
        var input = Column(5);
        input.Children.Add(Toggle("Systemweit zählen", state.Global, value =>
        {
            ResetReminder();
            if (counter.SetEnabled(value)) { state.Global = value; Changed(); }
            else Notify("Die Eingabezählung konnte nicht umgeschaltet werden.");
            Refresh();
        }, original == null));
        input.Children.Add(Explanation("Zählt optional Anschläge in anderen Apps. Es wird kein getippter Text aus anderen Programmen gespeichert. Auch Korrekturen und Tastenkürzel können mitzählen."));
        input.Children.Add(Toggle("Zählung pausieren", state.Paused, _ => Pause()));
        page.Children.Add(Card(input));
        page.Children.Add(Pair(Label("Arbeitszeit und Pause", 14, true), Btn("Timer", () => Go(Route.Timer))));
        page.Children.Add(Pair(Label("Funktionen ausprobieren", 14, true), Btn("Debug · Strg+Umschalt+D", () => Go(Route.Debug))));
        var alerts = Column(6);
        var settings = state.Reminders;
        void Reconfigure()
        {
            ResetReminder();
            bridge.SetEnabled(original == null && settings.Enabled && settings.CloseYouTube);
            Changed(); Refresh();
        }
        alerts.Children.Add(Toggle("Schreiberinnerung", settings.Enabled,
            v => { settings.Enabled = v; Reconfigure(); }));
        alerts.Children.Add(Minutes("Bei Inaktivität nach", settings.Minutes, 60,
            v => { settings.Minutes = v; ResetReminder(); }, settings.Enabled));
        alerts.Children.Add(Explanation("Nach dem ersten Anschlag eines laufenden Auftrags oder Wortziels. Lass das Atelier oder die Kompaktansicht sichtbar."));
        alerts.Children.Add(Toggle("YouTube schließen", settings.CloseYouTube,
            v => { settings.CloseYouTube = v; Reconfigure(); }, original == null && settings.Enabled));
        alerts.Children.Add(Explanation("Mit der optionalen Erweiterung für Chrome und Edge schließt der Fuchs YouTube-Tabs in verbundenen Profilen. Tippen oder Abbrechen stoppt den Countdown von 15 Sekunden. Ungesicherte Eingaben können verloren gehen."));
        if (settings.Enabled && settings.CloseYouTube && original == null)
        {
            disconnectText = Explanation("");
            alerts.Children.Add(disconnectText);
            alerts.Children.Add(Explanation("Anleitung im Programmordner unter BrowserExtension → README.md. Klicke zum Verbinden im Browser auf die Erweiterung."));
        }
        page.Children.Add(Card(alerts));
        page.Children.Add(Explanation("Der Spielstand liegt lokal in %LOCALAPPDATA%\\Federfuchs\\Spielstand.json."));
        return Scroll(page);
    }

    private UIElement DebugPage()
    {
        var page = WritingPage("Debug-Modus");
        var quick = Row(6);
        quick.Children.Add(Btn("Tippen", () =>
        {
            typingUntil = DateTimeOffset.Now.AddSeconds(4); sleepAt = typingUntil.AddSeconds(9);
            Go(Route.Home);
        }));
        quick.Children.Add(Btn("Schlafen", () =>
        {
            typingUntil = sleepAt = DateTimeOffset.Now;
            Go(Route.Home);
        }));
        quick.Children.Add(Btn("Peitsche am Beispieltab", () => StartVisit(VisitKind.Sample), true));
        page.Children.Add(quick);
        page.Children.Add(Explanation("Der Beispieltab zeigt den Ausflug auf den Desktop ohne Browserzugriff."));
        if (original == null)
        {
            page.Children.Add(Label("Echte YouTube-Tabs", 16, true));
            var actions = Row();
            actions.Children.Add(Btn("15 s Countdown", ManualCountdown));
            var confirm = Column(6);
            confirm.Visibility = Visibility.Collapsed;
            actions.Children.Add(Btn("Jetzt schließen …", () =>
            {
                if (CanCloseTabs()) confirm.Visibility = Visibility.Visible;
            }));
            page.Children.Add(actions);
            confirm.Children.Add(Explanation("Alle YouTube-Tabs in den verbundenen Profilen schließen? Ungespeicherte Inhalte können verloren gehen."));
            var buttons = Row();
            buttons.Children.Add(Btn("Tabs schließen", () =>
            {
                if (!CanCloseTabs()) return;
                Go(Route.Home);
                StartVisit(VisitKind.YouTube);
            }, true));
            buttons.Children.Add(Btn("Abbrechen", () => confirm.Visibility = Visibility.Collapsed));
            confirm.Children.Add(buttons);
            page.Children.Add(confirm);
            disconnectText = Explanation("");
            page.Children.Add(disconnectText);
        }
        page.Children.Add(Label("Testspiel", 17, true));
        page.Children.Add(Explanation("Getrennt vom eigenen Spielstand. Beende das Testspiel oben im Fenster. Automatisches Schließen von Tabs ist hier aus."));
        var tests = Row(6);
        tests.Children.Add(Btn("Laden · 5.000", () => Trial("shop")));
        tests.Children.Add(Btn("Auftrag", () => Trial("project")));
        tests.Children.Add(Btn("Wortziel", () => Trial("goal")));
        var more = Row(6);
        more.Children.Add(Btn("Abschluss", () => Trial("reward")));
        more.Children.Add(Btn("Brief", () => Trial("letter")));
        more.Children.Add(Btn("Pause in 5 s", () => Trial("timer")));
        page.Children.Add(tests);
        page.Children.Add(more);
        return Scroll(page);
    }

    private void Trial(string kind)
    {
        ResetReminder();
        Flush();
        original ??= state;
        state = new Save { Pinned = original.Pinned };
        counter.SetEnabled(false);
        bridge.SetEnabled(false);
        openedLetter = null;
        ResetShop();
        if (kind is "goal" or "shop")
        {
            Game.Minimalist = true;
            Game.Ratio = 1;
            Game.StartGoal("Eine kleine Geschichte", kind == "shop" ? 5000 : 50);
            while (Game.Words < Game.Active!.Words - 1) Game.TypeKey();
            if (kind == "shop")
            {
                Game.TypeKey(); Game.Claim(); Game.Ratio = 5; Game.Minimalist = false;
            }
        }
        else if (kind == "timer") state.Clock.Deadline = DateTimeOffset.Now.AddSeconds(5);
        else
        {
            for (int i = 0; i < 249; i++) Game.TypeKey();
            if (kind != "project") Game.TypeKey();
            if (kind == "letter")
            {
                Game.Claim();
                Game.Start(Core.Game.Projects[0]);
                for (int i = 0; i < 250; i++) Game.TypeKey();
            }
        }
        Go(kind == "shop" ? Route.Shop : Route.Home);
    }

    private void EndTest()
    {
        if (original == null) return;
        ResetReminder();
        state = original;
        original = null;
        if (!counter.SetEnabled(state.Global)) state.Global = false;
        bridge.SetEnabled(state.Reminders.Enabled && state.Reminders.CloseYouTube);
        openedLetter = null;
        ResetShop();
        ApplySize();
        Go(Route.Home);
        Notify("Eigener Spielstand wieder aktiv");
    }
}
