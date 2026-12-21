using System.Buffers.Binary;
using System.IO.Pipes;
using System.Text.Json;

// Chrome/Edge start this single-purpose adapter after a toolbar click. Both
// protocols use a 32-bit little-endian length and a UTF-8 JSON object.
internal static class NativeHost
{
    internal static async Task<int> RunAsync(string[] args, string pipeName)
    {
        if (args.Length == 0 || !IsExtensionOrigin(args[0])) return 1;
        try
        {
            using var pipe = new NamedPipeClientStream(".", pipeName,
                PipeDirection.InOut, PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly);
            await pipe.ConnectAsync(3000);
            // Browser stdin may block synchronously on Windows. Either EOF ends
            // this process, including when only the app disconnects.
            var fromBrowser = Task.Run(() => ForwardAsync(Console.OpenStandardInput(), pipe, true));
            var fromGame = ForwardAsync(pipe, Console.OpenStandardOutput(), false);
            await (await Task.WhenAny(fromBrowser, fromGame));
            return 0;
        }
        catch (EndOfStreamException) { return 0; }
        catch (Exception e) when (e is IOException or UnauthorizedAccessException or TimeoutException
            or JsonException or InvalidDataException) { return 1; }
    }

    static bool IsExtensionOrigin(string origin)
    {
        const string prefix = "chrome-extension://";
        return origin.StartsWith(prefix, StringComparison.Ordinal) &&
            origin.Length == prefix.Length + 33 && origin.EndsWith('/') &&
            origin.AsSpan(prefix.Length, 32).IndexOfAnyExceptInRange('a','p') < 0;
    }

    static async Task ForwardAsync(Stream input, Stream output, bool fromBrowser)
    {
        var header = new byte[4];
        while (true)
        {
            await input.ReadExactlyAsync(header);
            var length = BinaryPrimitives.ReadInt32LittleEndian(header);
            if (length is < 1 or > 1024) throw new InvalidDataException();
            var bytes = new byte[length];
            await input.ReadExactlyAsync(bytes);
            using var message = JsonDocument.Parse(bytes);
            if (!Allowed(message.RootElement, fromBrowser)) throw new InvalidDataException();
            await output.WriteAsync(header);
            await output.WriteAsync(bytes);
            await output.FlushAsync();
        }
    }

    // Restrict the bridge to fixed commands, opaque per-scan identifiers,
    // booleans and integers. Neither side accepts arbitrary strings.
    static bool Allowed(JsonElement obj, bool fromBrowser)
    {
        if (obj.ValueKind != JsonValueKind.Object || !obj.TryGetProperty("type", out var tag)
            || tag.ValueKind != JsonValueKind.String) return false;
        string[]? names = (fromBrowser, tag.GetString()) switch
        {
            (false, "ready") => ["type"],
            (false, "scan" or "cancel") => ["type", "run"],
            (false, "hit") => ["type", "run", "serial"],
            (true, "done") => ["type", "run", "closed"],
            (true, "target") => ["type", "run", "closed", "serial", "index", "count",
                "left", "top", "width", "height", "focused"],
            _ => null
        };
        if (names is null) return false;
        var missing = new HashSet<string>(names);
        foreach (var field in obj.EnumerateObject())
        {
            if (!missing.Remove(field.Name)) return false;
            var value = field.Value;
            var valid = field.Name switch
            {
                "type" => true,
                "run" => value.ValueKind == JsonValueKind.String && value.GetString() is { Length: 32 } key
                    && Guid.TryParseExact(key, "N", out _),
                "focused" or "closed" => value.ValueKind is JsonValueKind.True or JsonValueKind.False,
                _ => value.ValueKind == JsonValueKind.Number && value.TryGetInt32(out _)
            };
            if (!valid) return false;
        }
        return missing.Count == 0;
    }
}
