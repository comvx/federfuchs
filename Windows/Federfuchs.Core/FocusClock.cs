using System.Globalization;
using System.Text.Json.Serialization;

namespace Federfuchs.Core;

public sealed class FocusClock
{
    private int work = 25, rest = 5;
    public int Work { get => work; set => work = Math.Clamp(value, 1, 120); }
    public int Rest { get => rest; set => rest = Math.Clamp(value, 1, 60); }
    public bool OnBreak { get; set; }
    public DateTimeOffset? Deadline { get; set; }
    public int? Paused { get; set; }

    [JsonIgnore] public int Duration => (OnBreak ? Rest : Work) * 60;
    [JsonIgnore] public bool Running => Deadline.HasValue;
    [JsonIgnore] public string Phase => OnBreak ? "Pause" : "Fokus";

    public int Remaining(DateTimeOffset now) => Deadline is DateTimeOffset end
        ? (int)Math.Clamp(Math.Ceiling((end - now).TotalSeconds), 0, int.MaxValue)
        : Paused ?? Duration;

    public string Display(DateTimeOffset now)
    {
        var seconds = Remaining(now);
        return string.Create(CultureInfo.InvariantCulture, $"{seconds / 60:00}:{seconds % 60:00}");
    }

    public void Toggle(DateTimeOffset now)
    {
        if (Running)
        {
            Paused = Remaining(now);
            Deadline = null;
        }
        else
        {
            Deadline = now.AddSeconds(Paused ?? Duration);
            Paused = null;
        }
    }

    public void Reset()
    {
        Deadline = null;
        Paused = null;
    }

    public bool Advance(DateTimeOffset now)
    {
        if (Deadline is not DateTimeOffset end || now < end) return false;
        Reset();
        // Anchor the break to the focus deadline, even after suspension.
        if (!OnBreak && now - end < TimeSpan.FromMinutes(Rest))
        {
            OnBreak = true;
            Toggle(end);
        }
        else OnBreak = false;
        return true;
    }
}
