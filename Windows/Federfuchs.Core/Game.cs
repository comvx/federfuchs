using System.Globalization;
using System.Text.Json.Serialization;

namespace Federfuchs.Core;

/// Only counts enter the writing loop. Each mode has independent progress and
/// a pending reward. The wallet, wardrobe and equipment are shared.
public sealed partial class Game
{
    private sealed class Progress
    {
        public Project? Active { get; set; }
        public int PartialKeys { get; set; }
        public int Words { get; set; }
        public int? Earned { get; set; }
        public int Completed { get; set; }
        public int Total { get; set; }
        public int Daily { get; set; }
        public DateOnly? Day { get; set; }

        public void Reset(Project? project = null)
        {
            Active = project;
            PartialKeys = Words = 0;
            Earned = null;
        }

        public void RecordWord(DateTimeOffset now)
        {
            var today = DateOnly.FromDateTime(now.Date);
            if (Day != today) Daily = 0;
            Day = today;
            ++Daily;
            ++Total;
            ++Words;
        }

        public bool IsValid(int ratio)
        {
            if (PartialKeys < 0 || PartialKeys >= ratio || Daily < 0 || Daily > Total ||
                Words < 0 || Words > Total || Completed < 0 || Completed > Total ||
                (Total > 0 && (Daily == 0 || Day is null))) return false;
            if (Active is null) return Words == 0 && PartialKeys == 0 && Earned is null;
            return Words < Active.Words ? Earned is null :
                Words == Active.Words && Completed > 0 && Earned is > 0 && PartialKeys == 0;
        }
    }

    [JsonInclude, JsonRequired] private Progress Campaign { get; set; } = new() { Active = Projects[0] };
    [JsonInclude, JsonRequired] private Progress Free { get; set; } = new();
    [JsonInclude] private int GoalRatio { get; set; } = 5;
    [JsonInclude] private int[] Levels { get; set; } = [1, 1, 1];
    [JsonInclude] private List<string> Inventory { get; set; } = [];
    [JsonInclude] private List<Letter> Inbox { get; set; } = [];
    [JsonInclude] private List<Entry> Entries { get; set; } = [];

    public bool Minimalist { get; set; }
    [JsonInclude] public int Coins { get; private set; }
    [JsonInclude] public int Mood { get; private set; } = 90;
    [JsonInclude] public int Place { get; private set; }
    [JsonInclude] public int Outfit { get; private set; }
    [JsonInclude] public int Fur { get; private set; }
    [JsonInclude] public int Machine { get; private set; }

    private Progress Current => Minimalist ? Free : Campaign;
    [JsonIgnore] public Project? Active => Current.Active;
    [JsonIgnore] public int Words => Current.Words;
    [JsonIgnore] public int PartialKeys => Current.PartialKeys;
    [JsonIgnore] public int TotalWords => Current.Total;
    [JsonIgnore] public int TodayWords => WordsOn(DateOnly.FromDateTime(DateTime.Today));
    [JsonIgnore] public int CompletedGoals => Free.Completed;
    [JsonIgnore] public int CompletedProjects => Campaign.Completed;
    [JsonIgnore] public int KeysPerWord => Minimalist ? GoalRatio : 6 - Level(Skill.Speed);
    [JsonIgnore] public IReadOnlyList<Entry> Journal => Entries;
    [JsonIgnore] public IReadOnlyList<Letter> Letters => Minimalist ? [] : Inbox;
    [JsonIgnore] public Reward? Reward => Current.Earned is int pay && Active is Project project
        ? new(project.Title, Words, pay, Letters.FirstOrDefault(letter => letter.Id == CompletedProjects))
        : null;

    [JsonIgnore]
    public int Ratio
    {
        get => GoalRatio;
        set
        {
            var updated = Math.Clamp(value, 1, 20);
            Free.PartialKeys = Free.PartialKeys * updated / GoalRatio;
            GoalRatio = updated;
        }
    }

    public int WordsOn(DateOnly date) => Current.Day == date ? Current.Daily : 0;

    public bool CanStart(Project project) => !Minimalist && Active is null &&
        project.Scope <= Level(Skill.Scope) && Projects.Contains(project);

    public bool Start(Project project)
    {
        if (!CanStart(project)) return false;
        Campaign.Reset(project);
        return true;
    }

    public bool StartGoal(string? title, int words)
    {
        if (!Minimalist || Active is not null || words is < 1 or > 1_000_000) return false;
        var clean = string.Join(" ", (title ?? "").Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));
        var text = new StringInfo(clean);
        if (text.LengthInTextElements > 80) clean = text.SubstringByTextElements(0, 80);
        Free.Reset(new(-(CompletedGoals + 1), clean.Length == 0 ? "Freies Schreiben" : clean, words, words, 0));
        return true;
    }

    public bool Abandon()
    {
        if (Active is null || Current.Earned is not null) return false;
        Current.Reset();
        return true;
    }

    public int Payout(Project project)
    {
        if (project.Scope == 0) return project.Words;
        var percent = 100 + 25 * (Level(Skill.Quality) - 1) + (Mood >= 70 ? 20 : 0)
            + Machines[Machine].BonusPercent;
        return project.Pay * percent / 100;
    }

    public bool Care()
    {
        if (Minimalist || Mood == 100) return false;
        Mood = Math.Min(100, Mood + 20);
        return true;
    }

    public bool TypeKey(DateTimeOffset? now = null)
    {
        var progress = Current;
        if (progress.Active is not Project active || progress.Earned is not null) return false;
        if (++progress.PartialKeys < KeysPerWord) return true;
        progress.PartialKeys = 0;
        var date = now ?? DateTimeOffset.Now;
        progress.RecordWord(date);
        if (Minimalist) ++Coins;
        else if (progress.Total % 10 == 0) Mood = Math.Max(0, Mood - 1);
        if (progress.Words != active.Words) return true;

        // Settle once. Later purchases cannot retroactively change an earned reward.
        var pay = Payout(active);
        progress.Earned = pay;
        ++progress.Completed;
        if (Minimalist) Entries.Insert(0, new(CompletedGoals, active.Title, Words, pay, date));
        else if (Surprises.TryGetValue(CompletedProjects, out var surprise)) Inbox.Insert(0, surprise.Letter);
        return true;
    }

    public bool Claim()
    {
        if (Current.Earned is not int pay) return false;
        if (!Minimalist) Coins += pay;
        Current.Reset();
        return true;
    }

    public bool Read(Letter letter)
    {
        if (Minimalist || !Surprises.TryGetValue(letter.Id, out var surprise)) return false;
        var index = Inbox.FindIndex(item => item.Id == letter.Id && !item.Read);
        if (index < 0) return false;
        Inbox[index] = Inbox[index] with { Read = true };
        Inventory.Add(surprise.Gift.Id);
        return true;
    }

    public int Level(Skill skill) => Levels[(int)skill];
    public int? UpgradeCost(Skill skill) => Level(skill) switch
    {
        1 => 35, 2 => 180, 3 => 850, _ => null
    };

    public bool Upgrade(Skill skill)
    {
        if (Minimalist || UpgradeCost(skill) is not int cost || Coins < cost) return false;
        var previous = KeysPerWord;
        ++Levels[(int)skill];
        Campaign.PartialKeys = Campaign.PartialKeys * KeysPerWord / previous;
        Coins -= cost;
        return true;
    }

    public bool Owns(ShopItem item) => item.Price == 0 || Inventory.Contains(item.Id);

    public bool Equipped(ShopItem item) => item.Category switch
    {
        ShopCategory.Places => Place == item.Index,
        ShopCategory.Outfits => Outfit == item.Index,
        ShopCategory.Furs => Fur == item.Index,
        ShopCategory.Machines => Machine == item.Index,
        _ => false
    };

    public bool Select(ShopItem item)
    {
        if (Equipped(item) || !item.Category.Items().Contains(item)) return false;
        if (!Owns(item))
        {
            if (item.Price is not int cost || Coins < cost) return false;
            Coins -= cost;
            Inventory.Add(item.Id);
        }
        switch (item.Category)
        {
            case ShopCategory.Places: Place = item.Index; break;
            case ShopCategory.Outfits: Outfit = item.Index; break;
            case ShopCategory.Furs: Fur = item.Index; break;
            case ShopCategory.Machines: Machine = item.Index; break;
        }
        return true;
    }

    internal bool IsValid()
    {
        if (Coins < 0 || Mood is < 0 or > 100 || GoalRatio is < 1 or > 20 ||
            Levels.Length != 3 || Levels.Any(level => level is < 1 or > 4)) return false;
        if (!Campaign.IsValid(6 - Level(Skill.Speed)) || !Free.IsValid(GoalRatio)) return false;
        if (Campaign.Active is Project project &&
            (!Projects.Contains(project) || project.Scope > Level(Skill.Scope))) return false;
        if (Free.Active is Project goal && (goal.Scope != 0 || goal.Words is < 1 or > 1_000_000 ||
            goal.Words != goal.Pay || string.IsNullOrWhiteSpace(goal.Title))) return false;
        if (Entries.Count != CompletedGoals || Entries.Any(entry => entry is null ||
            entry.Words is < 1 or > 1_000_000 || entry.Pay != entry.Words)) return false;
        if (Inventory.Any(string.IsNullOrWhiteSpace) || Inbox.Any(letter => letter is null ||
            letter.Id > CompletedProjects || !Surprises.TryGetValue(letter.Id, out var surprise) ||
            letter.Read != Owns(surprise.Gift))) return false;
        return Enum.GetValues<ShopCategory>().All(category =>
            category.Items().Any(item => Equipped(item) && Owns(item)));
    }
}
