using System.Globalization;
using Federfuchs.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;
using GameCatalog = Federfuchs.Core.Game;

namespace Federfuchs;

internal sealed partial class MainWindow
{
    private static readonly CultureInfo GermanNumbers = CultureInfo.GetCultureInfo("de-DE");
    private int? openedLetter;

    private static string Amount(int value) => value.ToString("N0", GermanNumbers);
    private static string WordCount(int words) => words == 1 ? "1 Wort" : $"{Amount(words)} Wörter";
    private static string CoinCount(int coins) => coins == 1 ? "1 Münze" : $"{Amount(coins)} Münzen";

    private StackPanel WritingPage(string title, bool wallet = false)
    {
        var page = Column(12);
        page.Padding = new Thickness(18, 12, 18, 20);
        var heading = Label(title, 22, true);
        page.Children.Add(wallet ? Pair(heading, Label(CoinCount(Game.Coins), 14, true)) : heading);
        return page;
    }

    private TextBlock Explanation(string value)
    {
        var text = Label(value, 13, false, true);
        text.TextWrapping = TextWrapping.Wrap;
        return text;
    }

    private TextBlock WritingTitle(string value)
    {
        var label = Label(value, 15, true);
        label.TextWrapping = TextWrapping.Wrap;
        label.MaxLines = 2;
        label.TextTrimming = TextTrimming.CharacterEllipsis;
        return label;
    }

    private ProgressBar WritingProgress(Project project) => new()
    {
        Minimum = 0, Maximum = project.Words, Value = Game.Words,
        Foreground = new SolidColorBrush(Windows.UI.Color.FromArgb(255, 177, 76, 33))
    };

    private void BeginWriting()
    {
        ResetReminder();
        Changed();
        Go(Route.Home);
    }

    private void CurrentWriting(StackPanel page)
    {
        if (Game.Active is not { } project) return;
        var body = Column(8);
        var summary = Column(3);
        summary.Children.Add(WritingTitle(project.Title));
        summary.Children.Add(Explanation($"{Amount(Game.Words)} / {WordCount(project.Words)}"));
        var actions = Row(6);
        var confirmation = Column(6);
        confirmation.Visibility = Visibility.Collapsed;

        void Abandon()
        {
            if (Game.Active != project || !Game.Abandon()) { Refresh(); return; }
            ResetReminder();
            Changed();
            Refresh();
        }

        if (Game.Reward == null)
        {
            actions.Children.Add(Btn("Verwerfen", () =>
            {
                if (Game.Words == 0 && Game.PartialKeys == 0) { Abandon(); return; }
                actions.Visibility = Visibility.Collapsed;
                confirmation.Visibility = Visibility.Visible;
            }));
            confirmation.Children.Add(WritingTitle("Fortschritt verwerfen?"));
            confirmation.Children.Add(Explanation("Der aktuelle Fortschritt geht verloren. Statistik und Münzen bleiben erhalten."));
            var choices = Row();
            choices.Children.Add(Btn("Abbrechen", () =>
            {
                actions.Visibility = Visibility.Visible;
                confirmation.Visibility = Visibility.Collapsed;
            }));
            choices.Children.Add(Btn("Verwerfen", Abandon));
            confirmation.Children.Add(choices);
        }
        actions.Children.Add(Btn(Game.Reward == null ? "Weiter" : "Abschluss", () => Go(Route.Home), true));
        body.Children.Add(Pair(summary, actions));
        body.Children.Add(WritingProgress(project));
        body.Children.Add(confirmation);
        page.Children.Add(Card(body));
    }

    private UIElement ProjectsPage()
    {
        var page = WritingPage("Aufträge", true);
        CurrentWriting(page);
        int scope = Game.Level(Skill.Scope);
        page.Children.Add(Explanation($"Umfang {scope} von 4   ·   {Amount(Game.CompletedProjects)} abgeschlossen"));
        foreach (var project in GameCatalog.Projects)
        {
            if (project.Id == Game.Active?.Id) continue;
            var summary = Column(3);
            summary.Children.Add(WritingTitle(project.Title));
            summary.Children.Add(Explanation($"{WordCount(project.Words)}   ·   {CoinCount(Game.Payout(project))}"));
            var action = project.Scope > scope
                ? Btn($"Stufe {project.Scope}", () => Go(Route.Talents))
                : Btn("Starten", () =>
                {
                    if (Game.Start(project)) BeginWriting();
                }, true, Game.CanStart(project));
            action.MinWidth = 86;
            ToolTipService.SetToolTip(action, project.Scope > scope
                ? "Projektumfang unter Talente verbessern"
                : Game.Active == null ? "Auftrag annehmen" : "Beende zuerst den aktuellen Auftrag.");
            page.Children.Add(Card(Pair(summary, action)));
        }
        return Scroll(page);
    }

    private UIElement TalentsPage()
    {
        var page = WritingPage("Talente", true);
        page.Children.Add(Explanation("Jede Stufe gilt für alle Aufträge. Bei mindestens 70 % Stimmung gibt es 20 % mehr Grundlohn."));
        foreach (var skill in Enum.GetValues<Skill>())
        {
            var skillInfo = Column(4);
            var heading = Column(2);
            heading.Children.Add(WritingTitle(skill.Title()));
            heading.Children.Add(Explanation($"Stufe {Game.Level(skill)} von 4"));
            UIElement action;
            if (Game.UpgradeCost(skill) is int cost)
            {
                var upgrade = Btn($"↑  {CoinCount(cost)}", () =>
                {
                    if (!Game.Upgrade(skill)) return;
                    Changed();
                    Refresh();
                    Notify($"{skill.Title()} verbessert!");
                }, true, !Game.Minimalist && Game.Coins >= cost);
                ToolTipService.SetToolTip(upgrade, $"{skill.Title()} für {CoinCount(cost)} verbessern");
                action = upgrade;
            }
            else action = Label("Maximum", 14, true);
            skillInfo.Children.Add(Pair(heading, action));
            skillInfo.Children.Add(Explanation(skill.Detail()));
            page.Children.Add(Card(skillInfo));
        }
        return Scroll(page);
    }

    private UIElement MailPage()
    {
        var page = WritingPage("Post");
        if (Game.Letters.Count == 0)
        {
            var empty = Column(6);
            empty.Children.Add(WritingTitle("Noch keine Post"));
            empty.Children.Add(Explanation("Manchmal kommt beim Abschluss eines Auftrags ein Brief mit einem Geschenk."));
            empty.Children.Add(Btn("Zu den Aufträgen", () => Go(Route.Projects)));
            page.Children.Add(Card(empty));
        }
        foreach (var letter in Game.Letters)
        {
            bool expanded = openedLetter == letter.Id && letter.Read;
            var envelope = Column(10);
            var from = Column(3);
            from.Children.Add(WritingTitle(letter.Title));
            from.Children.Add(Explanation(letter.Sender));
            var open = Btn(expanded ? "Schließen" : letter.Read ? "Lesen" : "Öffnen", () =>
            {
                openedLetter = expanded ? null : letter.Id;
                bool unlocked = !expanded && Game.Read(letter);
                if (unlocked) Changed();
                Refresh();
                if (unlocked) Notify("Geschenk im Laden freigeschaltet!");
            }, !letter.Read);
            envelope.Children.Add(Pair(from, open));
            if (expanded)
            {
                var message = Label(letter.Body, 16);
                message.FontFamily = new FontFamily("Georgia");
                message.TextWrapping = TextWrapping.Wrap;
                envelope.Children.Add(message);
                var gift = letter.Id == 5 ? GameCatalog.Outfits[3] : GameCatalog.Places[3];
                envelope.Children.Add(WritingTitle($"Geschenk · {gift.Title}"));
                var actions = Row();
                actions.Children.Add(Btn(Game.Equipped(gift) ? "Ausgewählt" : "Verwenden", () =>
                {
                    if (!Game.Select(gift)) return;
                    Changed();
                    Go(Route.Home);
                }, true, Game.Owns(gift) && !Game.Equipped(gift)));
                actions.Children.Add(Btn("Zum Laden", () => Go(Route.Shop)));
                envelope.Children.Add(actions);
            }
            page.Children.Add(Card(envelope));
        }
        return Scroll(page);
    }

    private UIElement GoalsPage()
    {
        var page = WritingPage("Ziele");
        CurrentWriting(page);
        if (Game.Active == null)
        {
            var form = Column(10);
            var title = new TextBox { Header = "Titel (optional)", MaxLength = 80, PlaceholderText = "Freies Schreiben" };
            var target = new TextBox
            {
                Text = "500", Width = 144, MaxLength = 9,
                PlaceholderText = "1 – 1.000.000", TextAlignment = TextAlignment.Right
            };
            Microsoft.UI.Xaml.Automation.AutomationProperties.SetName(target, "Wortziel");
            int Words()
            {
                var text = target.Text.Trim();
                if (!int.TryParse(text, NumberStyles.AllowThousands, GermanNumbers, out var words)) return 0;
                return !text.Contains('.') || text == Amount(words) ? words : 0;
            }
            var start = Btn("Ziel starten", () =>
            {
                if (Game.StartGoal(title.Text, Words())) BeginWriting();
            }, true);
            var validation = Explanation("Gib eine ganze Zahl von 1 bis 1.000.000 ein.");
            validation.Visibility = Visibility.Collapsed;
            target.TextChanged += (_, _) =>
            {
                start.IsEnabled = Words() is >= 1 and <= 1_000_000;
                validation.Visibility = start.IsEnabled ? Visibility.Collapsed : Visibility.Visible;
            };
            form.Children.Add(title);
            form.Children.Add(Pair(Label("Wortziel"), target));
            form.Children.Add(validation);
            form.Children.Add(start);
            page.Children.Add(Card(form));
        }

        var rate = Column(8);
        var ratio = Label("", 14, true);
        var steps = Row(5);
        var down = Btn("−", () => { --Game.Ratio; Changed(); });
        var up = Btn("+", () => { ++Game.Ratio; Changed(); });
        void DisplayRatio()
        {
            ratio.Text = Game.Ratio == 1 ? "1 Anschlag pro Wort" : $"{Game.Ratio} Anschläge pro Wort";
            down.IsEnabled = Game.Ratio > 1;
            up.IsEnabled = Game.Ratio < 20;
        }
        down.Click += (_, _) => DisplayRatio();
        up.Click += (_, _) => DisplayRatio();
        Microsoft.UI.Xaml.Automation.AutomationProperties.SetName(down, "Weniger Anschläge pro Wort");
        Microsoft.UI.Xaml.Automation.AutomationProperties.SetName(up, "Mehr Anschläge pro Wort");
        steps.Children.Add(down);
        steps.Children.Add(up);
        DisplayRatio();
        rate.Children.Add(Pair(ratio, steps));
        rate.Children.Add(Explanation("Für jedes geschätzte Wort bekommst du sofort eine Münze. Erreichte Ziele landen im Journal."));
        page.Children.Add(Card(rate));
        return Scroll(page);
    }

    private UIElement JournalPage()
    {
        var page = WritingPage("Journal");
        var metrics = new Grid();
        void Metric(string caption, int value)
        {
            var item = Column(2);
            item.Children.Add(Label(Amount(value), 18, true));
            item.Children.Add(Explanation(caption));
            Grid.SetColumn(item, metrics.ColumnDefinitions.Count);
            metrics.ColumnDefinitions.Add(new ColumnDefinition { Width = new GridLength(1, GridUnitType.Star) });
            metrics.Children.Add(item);
        }
        Metric("Heute", Game.TodayWords);
        Metric("Wörter gesamt", Game.TotalWords);
        Metric("Ziele erreicht", Game.CompletedGoals);
        page.Children.Add(Card(metrics));
        if (Game.Active is { } goal && Game.Reward == null)
        {
            var progress = Column(6);
            progress.Children.Add(WritingTitle(goal.Title));
            progress.Children.Add(WritingProgress(goal));
            progress.Children.Add(Explanation($"{Amount(Game.Words)} / {WordCount(goal.Words)}"));
            page.Children.Add(Card(progress));
        }
        if (Game.Journal.Count == 0)
        {
            var empty = Column(6);
            empty.Children.Add(WritingTitle("Dein erstes Kapitel"));
            empty.Children.Add(Explanation("Schließe ein Wortziel ab, um es hier festzuhalten."));
            empty.Children.Add(Btn("Zu den Zielen", () => Go(Route.Goals)));
            page.Children.Add(Card(empty));
        }
        else
        {
            var entries = Column();
            int shown = 0;
            void More()
            {
                int limit = Math.Min(shown + 12, Game.Journal.Count);
                while (shown < limit)
                {
                    var entry = Game.Journal[shown++];
                    var summary = Column(3);
                    summary.Children.Add(WritingTitle(entry.Title));
                    summary.Children.Add(Explanation(entry.Date.ToLocalTime().ToString("dd. MMM yyyy · HH:mm", GermanNumbers)));
                    entries.Children.Add(Card(Pair(summary, Label(WordCount(entry.Words), 14, true))));
                }
            }
            page.Children.Add(entries);
            More();
            if (shown < Game.Journal.Count)
            {
                var more = Btn("Weitere Einträge", More);
                more.Click += (_, _) =>
                {
                    if (shown >= Game.Journal.Count) more.Visibility = Visibility.Collapsed;
                };
                page.Children.Add(more);
            }
        }
        return Scroll(page);
    }
}
