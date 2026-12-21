using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Runtime.InteropServices;

namespace Federfuchs;

/// <summary>Composes the original Swift pixel layers in premultiplied BGRA8 on the CPU.</summary>
internal static class StudioArt
{
    public const int Width = 220;
    public const int Height = 111;
    public const int DesktopHeight = 150;
    public const int StrikeCount = 32;
    public const int Contact = 23;

    // Portrait clocks run at 4 fps resting, 12 fps typing and 24 fps striking.
    // A caller with a separate landscape clock can supply it in the second overload.
    public static byte[] Scene(int place, int outfit, int fur, int machine, string pose, int frame) =>
        Scene(place, outfit, fur, machine, pose, frame, frame / (pose switch
        {
            "type" => 3,
            "whip" => 6,
            _ => 1
        }));

    public static byte[] Scene(int place, int outfit, int fur, int machine, string pose, int frame, int ambient, bool compact = false)
    {
        var output = new byte[Width * Height * 4];
        var pixels = MemoryMarshal.Cast<byte, uint>(output.AsSpan());
        place = Index(place, 20);
        outfit = Index(outfit, 8);
        fur = Index(fur, 6);
        machine = Index(machine, 4);
        pose = pose is "sleep" or "type" or "whip" or "away" ? pose : "idle";
        frame = Math.Max(0, frame);
        if (pose == "whip") frame = Math.Min(StrikeCount - 1, frame);

        Paint(pixels, $"room.{place}", 0);
        Paint(pixels, $"light.{place}", Math.Max(0, ambient));
        var actor = compact && pose == "whip" ? "miniWhip" : pose;
        if (pose != "away") Paint(pixels, $"{actor}.{outfit}.{fur}", frame);
        Paint(pixels, $"keys.{machine}", pose == "type" ? frame : 0);
        if (pose == "whip") Paint(pixels, compact ? $"miniGrip.{fur}" : $"grip.{fur}", frame);
        else if (pose != "away") Paint(pixels, $"paws.{fur}", pose == "type" ? frame : 0);
        return output;
    }

    public static byte[] Desktop(int outfit, int fur, string pose, int frame)
    {
        var output = new byte[Width * DesktopHeight * 4];
        var pixels = MemoryMarshal.Cast<byte, uint>(output.AsSpan());
        pose = pose switch
        {
            "jump" or "land" or "strike" or "rest" or "write" or "blink" or "nap" or "walk" => pose,
            "run" => "walk",
            _ => "idle"
        };
        frame = Math.Max(0, frame);
        if (pose == "strike") frame = Math.Min(StrikeCount - 1, frame);
        Paint(pixels, $"pet.{pose}.{Index(outfit, 8)}.{Index(fur, 6)}", frame);
        return output;
    }

    private static int Index(int value, int count) => (uint)value < (uint)count ? value : 0;

    // Each frame indexes a series of (offset | length << 16, BGRA) pairs.
    // A skipped pixel preserves the underlying layer or the transparent desktop.
    private static void Paint(Span<uint> pixels, string name, int frame)
    {
        var clip = Art.Get(name);
        int table = 1 + 2 * (frame % (int)clip[0]);
        int end = (int)clip[table + 1];
        for (int i = (int)clip[table]; i < end; i += 2)
        {
            uint run = clip[i];
            pixels.Slice((int)(run & 65535), (int)(run >> 16)).Fill(clip[i + 1]);
        }
    }

    private static class Art
    {
        private const int CacheLimit = 32;
        private static readonly byte[] Archive = File.ReadAllBytes(
            Path.Combine(AppContext.BaseDirectory, "Assets", "Art", "Studio.ffart"));
        private static readonly Dictionary<string, (int Offset, int Size, int Bytes)> Clips = new();
        private static readonly Dictionary<string, uint[]> Cache = new();
        private static readonly Queue<string> Order = new();

        static Art()
        {
            using var stream = new MemoryStream(Archive, writable: false);
            using var reader = new BinaryReader(stream);
            if (!reader.ReadBytes(8).AsSpan().SequenceEqual("FFART002"u8))
                throw new InvalidDataException("Unbekannte Version des Grafikarchivs.");
            while (stream.Position < stream.Length)
            {
                string key = reader.ReadString();
                int bytes = reader.ReadInt32();
                int size = reader.ReadInt32();
                if (bytes < 16 || bytes > 16 * 1024 * 1024 || bytes % 2 != 0 ||
                    size < 1 || size > stream.Length - stream.Position)
                    throw new InvalidDataException($"Ungültige Grafikdaten für {key}.");
                Clips.Add(key, ((int)stream.Position, size, bytes));
                stream.Position += size;
            }
        }

        // The exporter groups the low/high bytes of gaps, run lengths and
        // palette indices into six planes. Decode each clip only on cache miss.
        private static uint[] Decode(ReadOnlySpan<byte> data)
        {
            var table = MemoryMarshal.Cast<byte, uint>(data);
            int frames = checked((int)table[0]);
            if (frames < 1 || frames > (table.Length - 2) / 2)
                throw new InvalidDataException("Ungültige Bildfolge.");
            int header = 1 + frames * 2;
            int colors = checked((int)table[header]);
            var palette = table.Slice(header + 1, colors);
            var planes = data[((header + 1 + colors) * 4)..];
            if (planes.Length % 6 != 0) throw new InvalidDataException("Ungültige Farbdaten.");
            int runs = planes.Length / 6;
            var words = new uint[header + runs * 2];
            table[..header].CopyTo(words);
            int previous = 0;
            for (int n = 0; n < runs; n++)
            {
                int gap = planes[n] | (planes[n + runs] << 8);
                int length = planes[n + 2 * runs] | (planes[n + 3 * runs] << 8);
                int color = planes[n + 4 * runs] | (planes[n + 5 * runs] << 8);
                int start = (previous + gap) & 65535;
                words[header + n * 2] = (uint)start | ((uint)length << 16);
                words[header + n * 2 + 1] = palette[color];
                previous = start + length;
            }
            return words;
        }

        public static uint[] Get(string name)
        {
            // Keep only a small working set inflated when browsing the shop.
            lock (Cache)
            {
                if (Cache.TryGetValue(name, out var words)) return words;
                var entry = Clips[name];
                using var input = new MemoryStream(Archive, entry.Offset, entry.Size, writable: false);
                using var inflate = new ZLibStream(input, CompressionMode.Decompress);
                var data = new byte[entry.Bytes];
                inflate.ReadExactly(data);
                if (inflate.ReadByte() != -1)
                    throw new InvalidDataException($"Ungültige Bildfolge für {name}.");
                words = Decode(data);
                if (Cache.Count == CacheLimit) Cache.Remove(Order.Dequeue());
                Cache.Add(name, words);
                Order.Enqueue(name);
                return words;
            }
        }
    }
}
