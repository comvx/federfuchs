namespace Federfuchs.Core;

public sealed record Project(int Id, string Title, int Words, int Pay, int Scope);
public sealed record Letter(int Id, string Sender, string Title, string Body, bool Read = false);
public sealed record Reward(string Title, int Words, int Pay, Letter? Letter);
public sealed record Entry(int Id, string Title, int Words, int Pay, DateTimeOffset Date);

public enum Skill { Speed, Quality, Scope }
public enum ShopCategory { Places, Outfits, Furs, Machines }

public static class Catalog
{
    public static string Title(this Skill skill) => skill switch
    {
        Skill.Speed => "Tipptempo",
        Skill.Quality => "Schreibqualität",
        Skill.Scope => "Projektumfang",
        _ => throw new ArgumentOutOfRangeException(nameof(skill))
    };

    public static string Detail(this Skill skill) => skill switch
    {
        Skill.Speed => "Ein Anschlag weniger pro Wort",
        Skill.Quality => "25 % mehr Grundlohn pro Stufe",
        Skill.Scope => "Größere Aufträge freischalten",
        _ => throw new ArgumentOutOfRangeException(nameof(skill))
    };

    public static string Title(this ShopCategory category) => category switch
    {
        ShopCategory.Places => "Orte",
        ShopCategory.Outfits => "Outfits",
        ShopCategory.Furs => "Fellfarben",
        ShopCategory.Machines => "Maschinen",
        _ => throw new ArgumentOutOfRangeException(nameof(category))
    };

    public static IReadOnlyList<string> Sections(this ShopCategory category) => category switch
    {
        ShopCategory.Places => ["Drinnen", "Draußen", "Natur", "Reisen", "Fantasie"],
        ShopCategory.Outfits => ["Accessoires", "Neue Hüte"],
        ShopCategory.Furs => ["Fellfarben"],
        ShopCategory.Machines => ["Modelle"],
        _ => []
    };

    public static IReadOnlyList<ShopItem> Items(this ShopCategory category) => category switch
    {
        ShopCategory.Places => Game.Places,
        ShopCategory.Outfits => Game.Outfits,
        ShopCategory.Furs => Game.Furs,
        ShopCategory.Machines => Game.Machines,
        _ => []
    };

    public static IReadOnlyList<ShopItem> Items(this ShopCategory category, int section)
    {
        if (section < 0 || section >= category.Sections().Count) return [];
        if (category is ShopCategory.Furs or ShopCategory.Machines) return category.Items();
        return category.Items().Skip(section * 4).Take(4).ToArray();
    }
}

public sealed record ShopItem(string Title, ShopCategory Category, int Index, int? Price, int BonusPercent = 0)
{
    public string Id => Category switch
    {
        ShopCategory.Places => $"place-{Index}",
        ShopCategory.Outfits => $"outfit-{Index}",
        ShopCategory.Furs => $"fur-{Index}",
        ShopCategory.Machines => $"machine-{Index}",
        _ => throw new ArgumentOutOfRangeException(nameof(Category))
    };

    public bool Place => Category == ShopCategory.Places;
    public string? Detail => Category != ShopCategory.Machines ? null :
        BonusPercent == 0 ? "Standardmodell" : $"{BonusPercent} % mehr Grundlohn";
}

public sealed partial class Game
{
    public static IReadOnlyList<Project> Projects { get; } =
    [
        new(1, "Flaschenpost", 50, 30, 1),
        new(2, "Waldgeflüster", 120, 75, 1),
        new(3, "Die Mooszeitung", 250, 165, 2),
        new(4, "Brief an den Mond", 500, 350, 2),
        new(5, "Das Buch der Gezeiten", 1_000, 750, 3),
        new(6, "Nachtzug nach Norden", 2_500, 2_000, 3),
        new(7, "Atlas der Wolken", 5_000, 4_250, 4),
        new(8, "Die letzte Insel", 10_000, 9_000, 4)
    ];

    public static IReadOnlyList<ShopItem> Places { get; } =
    [
        new("Dachatelier", ShopCategory.Places, 0, 0),
        new("Leuchtturm", ShopCategory.Places, 1, 120),
        new("Berghütte", ShopCategory.Places, 2, 480),
        new("Sternwarte", ShopCategory.Places, 3, null),
        new("Palmenstrand", ShopCategory.Places, 4, 30),
        new("Weltraum", ShopCategory.Places, 5, 300),
        new("Gipfelwiese", ShopCategory.Places, 6, 85),
        new("Vulkanstrand", ShopCategory.Places, 7, 220),
        new("Glühwürmchenwald", ShopCategory.Places, 8, 35),
        new("Kirschblüten", ShopCategory.Places, 9, 55),
        new("Polarlicht", ShopCategory.Places, 10, 90),
        new("Seerosen", ShopCategory.Places, 11, 45),
        new("Nachtzug", ShopCategory.Places, 12, 95),
        new("Regencafé", ShopCategory.Places, 13, 30),
        new("Wüstenoase", ShopCategory.Places, 14, 140),
        new("Segelschiff", ShopCategory.Places, 15, 195),
        new("Kristallhöhle", ShopCategory.Places, 16, 125),
        new("Wolkenschloss", ShopCategory.Places, 17, 270),
        new("Korallenriff", ShopCategory.Places, 18, 150),
        new("Pilzdorf", ShopCategory.Places, 19, 35)
    ];

    public static IReadOnlyList<ShopItem> Outfits { get; } =
    [
        new("Ohne Accessoire", ShopCategory.Outfits, 0, 0),
        new("Waldschal", ShopCategory.Outfits, 1, 35),
        new("Rotes Barett", ShopCategory.Outfits, 2, 150),
        new("Zauberhut", ShopCategory.Outfits, 3, null),
        new("Königskrone", ShopCategory.Outfits, 4, 240),
        new("Sonnenhut", ShopCategory.Outfits, 5, 25),
        new("Piratenhut", ShopCategory.Outfits, 6, 95),
        new("Zylinder", ShopCategory.Outfits, 7, 175)
    ];

    public static IReadOnlyList<ShopItem> Furs { get; } =
    [
        new("Fuchsrot", ShopCategory.Furs, 0, 0),
        new("Polarweiß", ShopCategory.Furs, 1, 30),
        new("Silbergrau", ShopCategory.Furs, 2, 55),
        new("Schokobraun", ShopCategory.Furs, 3, 40),
        new("Rosé", ShopCategory.Furs, 4, 70),
        new("Eisblau", ShopCategory.Furs, 5, 110)
    ];

    public static IReadOnlyList<ShopItem> Machines { get; } =
    [
        new("Waldgrün", ShopCategory.Machines, 0, 0),
        new("Kirschrot", ShopCategory.Machines, 1, 35, 10),
        new("Mitternacht", ShopCategory.Machines, 2, 160, 20),
        new("Goldfeder", ShopCategory.Machines, 3, 420, 35)
    ];

    private static readonly Dictionary<int, (Letter Letter, ShopItem Gift)> Surprises = new()
    {
        [2] = (new(2, "Mira, die Eule", "Ein Platz unter den Sternen",
            "Ich habe deine Geschichten bis zum Morgengrauen gelesen. Oben in der Sternwarte habe ich dir einen Schreibtisch ans Fenster gerückt. Der Schlüssel liegt im Umschlag!"), Places[3]),
        [5] = (new(5, "Jori, der Dachs", "Hut ab!",
            "Mein erster Zauberspruch hat nur meine Socken verschwinden lassen. Vielleicht steckt die Magie ja in deinen Worten? Den Zauberhut schenke ich dir."), Outfits[3])
    };
}
