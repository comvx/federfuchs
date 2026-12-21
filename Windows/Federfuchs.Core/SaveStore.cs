using System.Text.Json;
using System.Text.Json.Serialization;

namespace Federfuchs.Core;

public sealed class Save
{
    public int Version { get; init; } = 1;
    [JsonRequired] public Game Game { get; set; } = new();
    public FocusClock Clock { get; set; } = new();
    public bool Global { get; set; }
    public bool Pinned { get; set; } = true;
    public bool Paused { get; set; }
    public ReminderSettings Reminders { get; set; } = new();
}

public static class SaveStore
{
    private static readonly JsonSerializerOptions Options = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
        AllowDuplicateProperties = false,
        RespectNullableAnnotations = true,
        RespectRequiredConstructorParameters = true,
        WriteIndented = true
    };

    // Only a missing file starts a new game. Unreadable saves are left in place.
    public static Save Load(string path)
    {
        try
        {
            using var stream = File.OpenRead(path);
            var save = JsonSerializer.Deserialize<Save>(stream, Options)
                ?? throw new InvalidDataException("Spielstand ist leer.");
            Validate(save);
            return save;
        }
        catch (FileNotFoundException) { return new Save(); }
        catch (DirectoryNotFoundException) { return new Save(); }
        catch (JsonException error)
        {
            throw new InvalidDataException("Spielstand konnte nicht gelesen werden.", error);
        }
    }

    public static void Write(string path, Save save)
    {
        Validate(save);
        string fullPath = Path.GetFullPath(path);
        string folder = Path.GetDirectoryName(fullPath)!;
        Directory.CreateDirectory(folder);
        string staging = Path.Combine(folder, $".{Guid.NewGuid():N}.tmp");
        try
        {
            using (var stream = new FileStream(staging, FileMode.CreateNew, FileAccess.Write, FileShare.None))
            {
                JsonSerializer.Serialize(stream, save, Options);
                stream.Flush(flushToDisk: true);
            }
            File.Move(staging, fullPath, overwrite: true);
        }
        finally
        {
            File.Delete(staging);
        }
    }

    private static void Validate(Save save)
    {
        if (save.Version != 1 || !save.Game.IsValid() || save.Reminders.Minutes is < 1 or > 60 ||
            save.Clock.Paused is < 0 or > 7200 || (save.Clock.Paused.HasValue && save.Clock.Running))
            throw new InvalidDataException("Unbekannter oder beschädigter Spielstand.");
    }
}
