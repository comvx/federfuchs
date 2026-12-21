using System.Text.Json.Serialization;

namespace Federfuchs.Core;

public sealed class ReminderSettings
{
    public bool Enabled { get; set; } = true;
    public int Minutes { get; set; } = 5;
    public bool CloseYouTube { get; set; }
    [JsonIgnore] public TimeSpan Delay => TimeSpan.FromMinutes(Math.Clamp(Minutes, 1, 60));
}

public enum ReminderStage { Quiet, Waving, Warning, Closing }

/// Timer-only state. A process restart always needs a new counted keystroke.
public sealed class WritingReminder
{
    public const int WarningSeconds = 15;
    private DateTimeOffset? lastInput;
    private DateTimeOffset? warningBegan;
    private DateTimeOffset? lastUpdate;
    private bool completed;

    public ReminderStage Stage { get; private set; }
    public int Seconds { get; private set; }
    public bool Visible => Stage != ReminderStage.Quiet;

    public void Reset()
    {
        lastInput = warningBegan = lastUpdate = null;
        completed = false;
        Stage = ReminderStage.Quiet;
        Seconds = 0;
    }

    public void Wrote(DateTimeOffset now)
    {
        Reset();
        lastInput = now;
    }

    public void Update(DateTimeOffset now, ReminderSettings settings, bool eligible)
    {
        if (!eligible || !settings.Enabled || lastInput is not DateTimeOffset written || now < written ||
            (lastUpdate is DateTimeOffset previous && (now < previous || now - previous > TimeSpan.FromSeconds(5))))
        {
            Reset();
            return;
        }
        lastUpdate = now;
        if (now - written < settings.Delay) return;
        if (!settings.CloseYouTube)
        {
            Stage = ReminderStage.Waving;
            warningBegan = null;
            Seconds = 0;
            return;
        }
        // Connecting while the fox is waving must give a full warning.
        // A finished action stays disarmed until the next counted key.
        if (!completed && Stage is ReminderStage.Quiet or ReminderStage.Waving) warningBegan = now;
        if (warningBegan is not DateTimeOffset began) return;
        Seconds = Math.Max(0, WarningSeconds - (int)(now - began).TotalSeconds);
        Stage = Seconds == 0 ? ReminderStage.Closing : ReminderStage.Warning;
        if (Seconds == 0) warningBegan = null;
    }

    public void CloseNow()
    {
        if (Stage != ReminderStage.Warning) return;
        warningBegan = null;
        Seconds = 0;
        Stage = ReminderStage.Closing;
    }

    public void Finished()
    {
        if (Stage != ReminderStage.Closing) return;
        completed = true;
        Stage = ReminderStage.Waving;
    }
}

public static class YouTubePage
{
    public static bool Matches(string? address)
    {
        if (!Uri.TryCreate(address, UriKind.Absolute, out var uri) ||
            uri.Scheme is not ("http" or "https") ||
            uri.GetLeftPart(UriPartial.Authority).Contains('@')) return false;
        return uri.Host is "youtube.com" or "www.youtube.com" or "m.youtube.com" or "youtu.be" or "www.youtu.be";
    }
}
