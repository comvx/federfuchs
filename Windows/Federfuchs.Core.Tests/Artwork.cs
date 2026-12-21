using Federfuchs;
using Federfuchs.Core;

internal static class Artwork
{
    public static void Validate()
    {
        int frames = 0;
        void Check(byte[] pixels, bool desktop = false)
        {
            int height = desktop ? StudioArt.DesktopHeight : StudioArt.Height;
            if (pixels.Length != StudioArt.Width * height * 4) throw new Exception("Incorrect frame size");
            for (int i = 3; i < pixels.Length; i += 4)
            {
                if (pixels[i] == 255) continue;
                if (!desktop || pixels[i] != 0 || pixels[i - 1] != 0 || pixels[i - 2] != 0 || pixels[i - 3] != 0)
                    throw new Exception("Invalid alpha or transparent pixel");
            }
            frames++;
        }

        foreach (var place in Game.Places)
        {
            var first = StudioArt.Scene(place.Index, 0, 0, 0, "away", 0);
            bool changed = false;
            for (int i = 0; i < 40; i++)
            {
                var picture = StudioArt.Scene(place.Index, 0, 0, 0, "away", i);
                Check(picture);
                changed |= !first.SequenceEqual(picture);
            }
            if (!changed) throw new Exception($"Static landscape {place.Title}");
        }
        foreach (var outfit in Game.Outfits)
        foreach (var fur in Game.Furs)
        {
            int o = outfit.Index, f = fur.Index, place = (3 * o + f) % Game.Places.Count;
            int machine = (o + f) % Game.Machines.Count;
            foreach (var (pose, count) in new[] { ("idle", 32), ("type", 168), ("sleep", 36), ("whip", 32) })
            for (int i = 0; i < count; i++)
            {
                var room = StudioArt.Scene(place, o, f, machine, pose, i);
                Check(room);
                if (pose != "whip") continue;
                var mini = StudioArt.Scene(place, o, f, machine, pose, i, i / 6, compact: true);
                Check(mini);
                if (i == StudioArt.Contact && mini.SequenceEqual(room))
                    throw new Exception("Mini view must keep the tip of the whip inside the cropped artwork");
                if (i == 31 && !room.SequenceEqual(StudioArt.Scene(place, o, f, machine, pose, 500, i / 6)))
                    throw new Exception("Final pose must be held");
            }
            foreach (var (pose, count) in new[] { ("idle", 1), ("jump", 1), ("land", 1), ("strike", 32),
                ("rest", 1), ("blink", 1), ("nap", 1), ("walk", 8), ("write", 4) })
            for (int i = 0; i < count; i++)
            {
                var pixels = StudioArt.Desktop(o, f, pose, i);
                Check(pixels, true);
                if (pose == "strike" && (pixels[(42 * 220 + 209) * 4 + 3] > 0) != (i == StudioArt.Contact))
                    throw new Exception("Whip misses the tab close marker");
            }
        }
        Check(StudioArt.Scene(-1, 99, -1, int.MaxValue, "unknown", int.MinValue));
        Console.WriteLine($"Checked {frames} art frames");
    }
}
