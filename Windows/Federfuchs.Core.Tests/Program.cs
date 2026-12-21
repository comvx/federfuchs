using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using Federfuchs.Core;

internal static class Program
{
    private static readonly DateTimeOffset Day = new(2026, 12, 21, 10, 0, 0, TimeSpan.FromHours(1));
    private static readonly ShopItem[] Items = Enum.GetValues<ShopCategory>().SelectMany(c => c.Items()).ToArray();

    private static int Main()
    {
        Action[] tests = [CatalogLayout, Campaign, AllUpgradesAndProjects, MoodAndPay, FreeWriting, ModeChanges,
            EveryPurchase, AllCombinationsAndGifts, MachinePay, ClockTransitions, ReminderTiming,
            YouTubeHosts, Persistence, RewardRestart, InvalidSaves, Artwork.Validate];
        int failed = 0;
        foreach (var test in tests)
        {
            try
            {
                test();
                Console.WriteLine($"PASS {test.Method.Name}");
            }
            catch (Exception error)
            {
                ++failed;
                Console.Error.WriteLine($"FAIL {test.Method.Name} {error}");
            }
        }
        Console.WriteLine($"{tests.Length - failed}/{tests.Length} Federfuchs.Core tests passed.");
        return failed == 0 ? 0 : 1;
    }

    private static void Check(bool ok, [System.Runtime.CompilerServices.CallerArgumentExpression(nameof(ok))] string expression = "")
    {
        if (!ok) throw new InvalidOperationException(expression);
    }

    private static void Type(Game game, int count, DateTimeOffset? time = null)
    {
        for (int i = 0; i < count; ++i) Check(game.TypeKey(time ?? Day));
    }

    private static void Finish(Game game) =>
        Type(game, (game.Active!.Words - game.Words) * game.KeysPerWord - game.PartialKeys);

    private static Game Fund(int amount)
    {
        var game = new Game { Minimalist = true, Ratio = 1 };
        Check(game.StartGoal("", amount));
        Finish(game);
        Check(game.Claim() && game.Coins == amount);
        game.Minimalist = false;
        return game;
    }

    private static Game Restore(Game game)
    {
        var json = JsonSerializer.Serialize(game);
        var restored = JsonSerializer.Deserialize<Game>(json)!;
        Check(JsonSerializer.Serialize(restored) == json);
        return restored;
    }

    private static void CatalogLayout()
    {
        Check(Game.Projects.Count == 8 && Game.Places.Count == 20 && Game.Outfits.Count == 8);
        Check(Game.Furs.Count == 6 && Game.Machines.Count == 4 && Game.Places[10].Price == 90);
        Check(Items.Select(item => item.Id).Distinct().Count() == 38);
        Check(Items.Count(item => item.Price is null) == 2);
        foreach (var category in Enum.GetValues<ShopCategory>())
        {
            var items = category.Items();
            Check(items.All(item => item.Category == category && items[item.Index] == item));
            var sections = Enumerable.Range(0, category.Sections().Count).SelectMany(i => category.Items(i));
            Check(sections.SequenceEqual(items));
            Check(category.Items(-1).Count == 0 && category.Items(int.MaxValue).Count == 0);
            Check(items.Any(item => item.Price is > 0 and <= 36));
        }
        Check(ShopCategory.Furs.Items(0).Count == 6);
    }

    private static void Campaign()
    {
        var game = new Game();
        Check(game.Active == Game.Projects[0] && game.Mood == 90 && game.KeysPerWord == 5);
        Check(!game.Claim() && !game.Start(Game.Projects[0]) && !game.StartGoal("x", 1));
        Type(game, 249);
        Check(game.Words == 49 && game.PartialKeys == 4 && game.Reward is null);
        Check(game.TypeKey(Day) && game.Reward?.Pay == 36 && game.Coins == 0);
        Check(!game.TypeKey() && !game.Abandon() && game.CompletedProjects == 1);
        game = Restore(game);
        Check(game.Claim() && !game.Claim() && game.Coins == 36 && !game.TypeKey());
        Check(game.Start(Game.Projects[1]));
        Type(game, 4);
        Check(game.Upgrade(Skill.Speed) && game.PartialKeys == 3 && game.KeysPerWord == 4);
        Check(game.TypeKey(Day) && game.Words == 1);
        Check(game.Abandon() && !game.Abandon() && game.TotalWords == 51);
    }

    private static void AllUpgradesAndProjects()
    {
        var game = Fund(3 * (35 + 180 + 850));
        Check(game.Abandon());
        for (int level = 1; level <= 4; level++)
        {
            foreach (var project in Game.Projects)
            {
                Check(game.CanStart(project) == (project.Scope <= level));
                Check(game.Start(project) == (project.Scope <= level));
                if (game.Active != null) Check(game.Abandon());
            }
            foreach (var skill in Enum.GetValues<Skill>())
            {
                Check(game.Level(skill) == level && game.Upgrade(skill) == (level < 4));
                if (level == 4) Check(game.UpgradeCost(skill) is null);
            }
            game = Restore(game);
        }
        Check(game.Coins == 0 && game.KeysPerWord == 2);
        foreach (var project in Game.Projects)
        {
            Check(game.Start(project));
            Finish(game);
            Check(game.Reward?.Pay == game.Payout(project));
            game = Restore(game);
            Check(game.Claim() && !game.Claim());
        }
        Check(game.CompletedProjects == 8 && game.Mood == 0);
        Check(game.TotalWords == Game.Projects.Sum(p => p.Words));
        Check(game.Care() && game.Mood == 20);
    }

    private static void MoodAndPay()
    {
        var game = Fund(70);
        var project = Game.Projects[2];
        Check(game.Upgrade(Skill.Scope) && game.Abandon() && game.Start(project));
        Type(game, 209 * game.KeysPerWord);
        Check(game.Mood == 70 && game.Payout(project) == 198);
        Type(game, game.KeysPerWord);
        Check(game.Mood == 69 && game.Payout(project) == 165);
        Finish(game);
        Check(game.Mood == 65 && game.Reward?.Pay == 165);
        Check(game.Care() && game.Care() && !game.Care() && game.Mood == 100);
        Check(game.Upgrade(Skill.Quality) && game.Payout(project) == 239);
        Check(game.Reward?.Pay == 165 && game.Claim() && game.Coins == 165);
    }

    private static void FreeWriting()
    {
        var game = new Game { Minimalist = true };
        Check(!game.StartGoal(null, 0) && !game.StartGoal(null, 1_000_001));
        Check(game.StartGoal("  ", 1_000_000) && game.Active?.Title == "Freies Schreiben");
        Check(!game.StartGoal("x", 12));
        game.Ratio = int.MaxValue;
        Type(game, 18);
        Check(game.Ratio == 20 && game.PartialKeys == 18);
        game.Ratio = 5;
        Check(game.PartialKeys == 4);
        Type(game, 1);
        Check(game.Coins == 1 && game.Words == 1 && game.Abandon() && game.Journal.Count == 0);
        Check(game.StartGoal("  Ein\tlanger\nTag ", 10) && game.Active?.Title == "Ein langer Tag");
        game.Ratio = int.MinValue;
        Check(game.KeysPerWord == 1 && !game.Care() && !game.Upgrade(Skill.Speed));
        Type(game, 9);
        Type(game, 1, Day.AddDays(1));
        Check(game.TotalWords == 11 && game.WordsOn(DateOnly.FromDateTime(Day.Date.AddDays(1))) == 1);
        Check(game.WordsOn(DateOnly.FromDateTime(Day.Date)) == 0);
        Check(game.Coins == 11 && game.Claim() && game.Coins == 11);
        Check(game.StartGoal(string.Concat(Enumerable.Repeat("🦊", 81)), 1));
        Check(new StringInfo(game.Active!.Title).LengthInTextElements == 80);
        Finish(game);
        Check(game.Journal.Count == 2 && game.Journal[0].Words == 1 && game.Journal[1].Words == 10);
        Check(game.Letters.Count == 0 && game.Reward?.Letter is null);
    }

    private static void ModeChanges()
    {
        var game = new Game { Minimalist = true, Ratio = 3 };
        Check(game.StartGoal("Wechsel", 80));
        for (int n = 1; n <= 240; ++n)
        {
            foreach (bool minimal in new[] { false, true })
            {
                game.Minimalist = minimal;
                Type(game, 1);
                int ratio = minimal ? 3 : 5;
                Check(game.Words == n / ratio && game.PartialKeys == n % ratio);
            }
        }
        game.Minimalist = false;
        Finish(game);
        game = Restore(game);
        Check(game.Reward?.Pay == 36 && game.Claim());
        game.Minimalist = true;
        Check(game.Reward?.Pay == 80 && game.Claim() && game.Coins == 116);
    }

    private static void EveryPurchase()
    {
        foreach (var item in Items.Where(item => item.Price > 0))
        foreach (bool minimal in new[] { true, false })
        {
            var game = new Game { Minimalist = true, Ratio = 1 };
            int price = item.Price!.Value;
            Check(game.StartGoal("Einkauf", price));
            Type(game, price - 1);
            game.Minimalist = minimal;
            Check(!game.Select(item) && !game.Owns(item));
            Check(!game.Select(item with { Price = 0 }));
            game.Minimalist = true;
            Type(game, 1);
            game.Minimalist = minimal;
            Check(game.Select(item) && game.Coins == 0);
            game = Restore(game);
            game.Minimalist = !minimal;
            Check(game.Owns(item) && game.Equipped(item) && !game.Select(item));
            Check(game.Select(item.Category.Items()[0]) && game.Select(item) && game.Coins == 0);
        }
    }

    private static void AllCombinationsAndGifts()
    {
        var game = Fund(Items.Sum(item => item.Price ?? 0));
        foreach (var item in Items.Where(item => item.Price > 0)) Check(game.Select(item));
        Check(game.Coins == 0);
        for (int n = 1; n <= 5; ++n)
        {
            if (n > 1) Check(game.Start(Game.Projects[0]));
            int before = game.Letters.Count;
            Type(game, game.Active!.Words * game.KeysPerWord - 1);
            Check(game.Letters.Count == before && game.Reward == null);
            Type(game, 1);
            Check((game.Reward?.Letter != null) == (n is 2 or 5));
            Check(game.Claim());
        }
        Check(game.Letters.Select(l => l.Id).SequenceEqual([5, 2]));
        Check(!game.Select(Game.Places[3]) && !game.Select(Game.Outfits[3]));
        foreach (var letter in game.Letters.ToArray())
        {
            game.Minimalist = true;
            Check(game.Letters.Count == 0 && !game.Read(letter));
            game.Minimalist = false;
            Check(game.Read(letter) && !game.Read(letter));
        }
        game = Restore(game);
        Check(Items.All(game.Owns));
        int balance = game.Coins;
        foreach (var place in Game.Places)
        foreach (var outfit in Game.Outfits)
        foreach (var fur in Game.Furs)
        foreach (var machine in Game.Machines)
        foreach (bool minimal in new[] { false, true })
        {
            game.Minimalist = minimal;
            game.Select(place);
            game.Select(outfit);
            game.Select(fur);
            game.Select(machine);
            Check(game.Equipped(place) && game.Equipped(outfit) && game.Equipped(fur) && game.Equipped(machine));
            Check(game.Coins == balance);
        }
    }

    private static void MachinePay()
    {
        int[] bonuses = [0, 10, 20, 35];
        foreach (var machine in Game.Machines)
        {
            var game = Fund(35 + machine.Price!.Value);
            if (machine.Index > 0) Check(game.Select(machine));
            Check(game.Upgrade(Skill.Quality));
            int pay = 30 * (145 + bonuses[machine.Index]) / 100;
            Check(game.Payout(game.Active!) == pay);
            Finish(game);
            game.Minimalist = true;
            Check(game.StartGoal("Test", 5));
            Finish(game);
            Check(game.Reward?.Pay == 5 && game.Claim() && game.Coins == 5);
            game.Minimalist = false;
            game.Select(Game.Machines[0]);
            Check(game.Reward?.Pay == pay && game.Claim() && game.Coins == 5 + pay);
        }
    }

    private static void ClockTransitions()
    {
        var clock = new FocusClock();
        Check(clock.Display(Day) == "25:00" && !clock.Running);
        clock.Toggle(Day);
        Check(clock.Display(Day.AddMilliseconds(500)) == "25:00");
        clock.Toggle(Day.AddMinutes(1));
        Check(!clock.Running && clock.Paused == 1440);
        clock.Toggle(Day.AddMinutes(2));
        Check(!clock.Advance(Day.AddMinutes(25)));
        Check(clock.Advance(Day.AddMinutes(27)) && clock.OnBreak);
        Check(clock.Display(Day.AddMinutes(27)) == "04:00");
        Check(clock.Advance(Day.AddMinutes(31)) && !clock.OnBreak && !clock.Running);
        clock.Toggle(Day);
        Check(clock.Advance(Day.AddDays(1)) && !clock.Running && !clock.OnBreak);
        clock.Work = -1;
        clock.Rest = int.MaxValue;
        Check(clock.Work == 1 && clock.Rest == 60);
    }

    private static void ReminderTiming()
    {
        var settings = new ReminderSettings { Minutes = 1, CloseYouTube = true };
        var reminder = new WritingReminder();
        void Tick(int seconds) => reminder.Update(Day.AddSeconds(seconds), settings, true);
        void Warn()
        {
            reminder.Wrote(Day);
            Tick(59);
            Check(!reminder.Visible);
            for (int s = 60; s < 75; s++)
            {
                Tick(s);
                Check(reminder.Stage == ReminderStage.Warning && reminder.Seconds == 75 - s);
            }
        }
        Tick(60);
        Check(!reminder.Visible);
        Warn();
        Tick(75);
        Check(reminder.Stage == ReminderStage.Closing);
        reminder.Finished();
        Tick(76);
        Check(reminder.Stage == ReminderStage.Waving);
        Warn();
        reminder.Wrote(Day.AddSeconds(74.5));
        Tick(75);
        Check(!reminder.Visible);
        Warn();
        Tick(81);
        Check(!reminder.Visible);
        Warn();
        reminder.Update(Day.AddSeconds(75), settings, false);
        Tick(76);
        Check(!reminder.Visible);
        Warn();
        reminder.CloseNow();
        Check(reminder.Stage == ReminderStage.Closing);
        settings.CloseYouTube = false;
        reminder.Wrote(Day);
        Tick(60);
        reminder.CloseNow();
        Check(reminder.Stage == ReminderStage.Waving);
        settings.CloseYouTube = true;
        Tick(61);
        Check(reminder.Stage == ReminderStage.Warning && reminder.Seconds == 15);
        settings.Enabled = false;
        Tick(62);
        Check(!reminder.Visible);
    }

    private static void YouTubeHosts()
    {
        foreach (var address in new[] { "https://youtube.com", "https://www.youtube.com/watch?v=q",
                 "https://m.youtube.com/shorts/1", "http://youtu.be/abc", "https://WWW.YOUTUBE.COM:443/",
                 "https://www.youtu.be/x", "https://www.youtube.com/@channel" })
            Check(YouTubePage.Matches(address));
        foreach (var address in new[] { "https://studio.youtube.com/", "https://music.youtube.com/",
                 "https://example.org/?q=youtube.com", "https://youtube.com.example.org", "https://notyoutube.com",
                 "https://user@youtube.com", "https://@youtube.com/", "https://youtube.com@example.org/",
                 "https://example.com/youtube.com",
                 "about:blank", "file://youtube.com/index.html", "chrome://youtube.com", "youtube.com", "", "invalid" })
            Check(!YouTubePage.Matches(address));
    }

    private static void WithSave(Action<string> test)
    {
        var directory = Directory.CreateTempSubdirectory("FederfuchsCore-");
        try { test(Path.Combine(directory.FullName, "Spielstand.json")); }
        finally { directory.Delete(recursive: true); }
    }

    private static void Persistence() => WithSave(path =>
    {
        var save = SaveStore.Load(path);
        Check(!File.Exists(path) && !save.Global && save.Pinned);
        save.Game = Fund(500);
        Check(save.Game.Select(Game.Machines[1]) && save.Game.Select(Game.Places[12]));
        Check(save.Game.Upgrade(Skill.Quality));
        Type(save.Game, 11);
        save.Game.Minimalist = true;
        save.Game.Ratio = 7;
        Check(save.Game.StartGoal("Ein Meer voller Sterne", 4));
        Type(save.Game, 15);
        save.Global = true;
        save.Pinned = false;
        save.Paused = true;
        save.Clock.Work = 51;
        save.Clock.Toggle(Day);
        save.Reminders.Minutes = 9;
        save.Reminders.CloseYouTube = false;
        SaveStore.Write(path, save);
        var json = File.ReadAllText(path);
        var copy = SaveStore.Load(path);
        SaveStore.Write(path, copy);
        Check(File.ReadAllText(path) == json);
        Check(copy.Global && !copy.Pinned && copy.Paused && !copy.Reminders.CloseYouTube);
        Check(copy.Reminders.Minutes == 9 && copy.Clock.Remaining(Day) == 51 * 60);
        Check(copy.Game.Journal.Count == 1 && copy.Game.Active?.Title == "Ein Meer voller Sterne");
        Check(copy.Game.Words == 2 && copy.Game.PartialKeys == 1 && copy.Game.KeysPerWord == 7);
        Finish(copy.Game);
        int coins = copy.Game.Coins;
        SaveStore.Write(path, copy);
        copy = SaveStore.Load(path);
        Check(copy.Game.Claim() && copy.Game.Coins == coins);
        copy.Game.Minimalist = false;
        Check(copy.Game.Place == 12 && copy.Game.Machine == 1 && copy.Game.Level(Skill.Quality) == 2);
        Check(copy.Game.Words == 2 && copy.Game.PartialKeys == 1);
        Finish(copy.Game);
        SaveStore.Write(path, copy);
        copy = SaveStore.Load(path);
        Check(copy.Game.Reward?.Pay == 46 && copy.Game.Claim() && !copy.Game.Claim());
        Check(Directory.GetFiles(Path.GetDirectoryName(path)!).Length == 1);
    });

    private static void RewardRestart() => WithSave(path =>
    {
        var save = new Save();
        var game = save.Game;
        void Restart()
        {
            SaveStore.Write(path, save);
            save = SaveStore.Load(path);
            game = save.Game;
        }
        Finish(game);
        Check(game.Claim() && game.Start(Game.Projects[0]));
        Finish(game);
        game.Minimalist = true;
        Check(game.StartGoal("Fuchsbau", 3));
        Finish(game);
        save.Clock.Toggle(Day);
        save.Clock.Toggle(Day.AddSeconds(9));
        Restart();
        Check(save.Clock.Paused == 1491 && !save.Clock.Running);
        Check(game.Reward?.Pay == 3 && game.Reward.Letter == null && game.Coins == 39);
        game.Minimalist = false;
        Check(game.Reward?.Letter is { Read: false, Id: 2 } && !game.Select(Game.Places[3]));
        Check(game.Read(game.Reward!.Letter!) && game.Select(Game.Places[3]));
        Restart();
        Check(game.Reward?.Letter is { Read: true } && !game.Read(game.Letters.Single()));
        Check(game.Place == 3 && game.Claim() && game.Coins == 75);
        game.Minimalist = true;
        Check(game.Claim() && game.Coins == 75 && game.Journal.Single().Title == "Fuchsbau");
        Restart();
        Check(game.Reward == null && !game.Claim());
        game.Minimalist = false;
        Check(game.Reward == null && !game.Claim() && game.Coins == 75);
    });

    private static void InvalidSaves() => WithSave(path =>
    {
        SaveStore.Write(path, new Save());
        var valid = File.ReadAllText(path);
        void Reject(string invalid)
        {
            File.WriteAllText(path, invalid);
            try
            {
                SaveStore.Load(path);
                throw new InvalidOperationException("Invalid save was accepted");
            }
            catch (InvalidDataException) { Check(File.ReadAllText(path) == invalid); }
        }
        Reject("{");
        Reject("null");
        Reject("{}");
        Reject("{\"game\":null}");
        Reject(valid.Replace("\"coins\": 0", "\"coins\": 0, \"coins\": 1"));
        foreach (var (field, value) in new (string, string)[]
        {
            ("machine", "100"), ("machine", "3"), ("outfit", "-1"), ("goalRatio", "0"),
            ("coins", "-1"), ("campaign", "null"), ("entries", "[null]"), ("inbox", "[null]"),
            ("inventory", "null"), ("inventory", "[null]"), ("levels", "[]"), ("levels", "[5,1,1]")
        })
        {
            var data = JsonNode.Parse(valid)!;
            data["game"]![field] = JsonNode.Parse(value);
            Reject(data.ToJsonString());
        }
        var future = JsonNode.Parse(valid)!;
        future["version"] = 77;
        Reject(future.ToJsonString());
        File.WriteAllText(path, valid);
        try
        {
            SaveStore.Write(path, new Save { Version = 99 });
            throw new InvalidOperationException("Invalid save replaced existing progress");
        }
        catch (InvalidDataException) { Check(File.ReadAllText(path) == valid); }
    });
}
