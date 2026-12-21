using System.Buffers.Binary;
using System.IO.Pipes;
using System.Text.Json;
using System.Threading.Channels;

namespace Federfuchs;

public sealed record BrowserTab(int Left, int Top, int Width, int Height, int Index, int TabCount, bool Focused);

/// The game owns the local pipe. It never launches a browser or a native host.
/// Enable only on user consent, and request a scan only after the warning period.
public sealed class BrowserBridge : IDisposable
{
    private readonly string pipeName;
    private readonly object gate = new();
    private readonly HashSet<Session> sessions = [];
    private CancellationTokenSource? listener;
    private bool busy;
    private bool disposed;

    public BrowserBridge() : this("Federfuchs.YouTube.v1") { }
    internal BrowserBridge(string pipeName) => this.pipeName = pipeName;

    public bool IsConnected { get { lock (gate) return sessions.Count != 0; } }

    public void SetEnabled(bool enabled)
    {
        CancellationTokenSource? previous;
        lock (gate)
        {
            if ((disposed && enabled) || enabled == (listener is not null)) return;
            previous = listener;
            listener = enabled ? new() : null;
            sessions.Clear();
            if (listener is not null)
            {
                var token = listener.Token;
                _ = Task.Run(() => ListenAsync(token));
            }
        }
        previous?.Cancel();
        previous?.Dispose();
    }

    private async Task ListenAsync(CancellationToken token)
    {
        while (!token.IsCancellationRequested)
        {
            NamedPipeServerStream? stream = null;
            try
            {
                stream = new NamedPipeServerStream(pipeName, PipeDirection.InOut,
                    NamedPipeServerStream.MaxAllowedServerInstances, PipeTransmissionMode.Byte,
                    PipeOptions.Asynchronous | PipeOptions.CurrentUserOnly);
                await stream.WaitForConnectionAsync(token);
                _ = HandleAsync(new Session(stream, token));
                stream = null;
            }
            catch (OperationCanceledException) { break; }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException)
            {
                try { await Task.Delay(1000, token); }
                catch (OperationCanceledException) { break; }
            }
            finally { stream?.Dispose(); }
        }
    }

    private async Task HandleAsync(Session session)
    {
        try
        {
            await session.SendAsync("ready", "", 0, session.Token);
            lock (gate)
            {
                if (session.Token.IsCancellationRequested || listener?.Token != session.Token) return;
                sessions.Add(session);
            }
            await session.ReceiveAsync();
        }
        catch (Exception e) when (TransportError(e) || e is OperationCanceledException) { }
        finally
        {
            lock (gate) sessions.Remove(session);
            session.Dispose();
        }
    }

    /// Runs approaches one at a time on the caller's synchronization context.
    /// New browser sessions wait until the next invocation. A cancelled approach
    /// never sends a hit. A hit already sent to a browser cannot be undone.
    public async Task<int> CloseYouTubeAsync(Func<BrowserTab, Task> approach, Func<Task> retreat,
        CancellationToken cancellationToken)
    {
        Session[] snapshot;
        lock (gate)
        {
            if (busy || listener is null || sessions.Count == 0) return 0;
            snapshot = [.. sessions];
            busy = true;
        }
        var closed = 0;
        try
        {
            foreach (var session in snapshot)
            {
                using var source = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken, session.Token);
                var token = source.Token;
                var key = Guid.NewGuid().ToString("N");
                var complete = false;
                try
                {
                    token.ThrowIfCancellationRequested();
                    await session.SendAsync("scan", key, 0, token);
                    var reply = await session.NextAsync(key, token);
                    while (reply.Tab is { } target)
                    {
                        token.ThrowIfCancellationRequested();
                        try
                        {
                            await approach(target);
                            token.ThrowIfCancellationRequested();
                            await session.SendAsync("hit", key, reply.Serial, token);
                            reply = await session.NextAsync(key, token);
                            if (reply.Closed) closed++;
                        }
                        finally { await retreat(); }
                    }
                    complete = true;
                }
                catch (Exception e) when (TransportError(e)) { session.Dispose(); }
                catch (OperationCanceledException) when (!token.IsCancellationRequested) { session.Dispose(); }
                finally
                {
                    if (!complete) await session.CancelAsync(key);
                }
            }
            return closed;
        }
        finally { lock (gate) busy = false; }
    }

    private static bool TransportError(Exception e) => e is IOException or JsonException
        or InvalidDataException or ObjectDisposedException or ChannelClosedException;

    public void Dispose()
    {
        lock (gate) disposed = true;
        SetEnabled(false);
    }

    private sealed record Reply(string Key, int Serial, bool Closed, BrowserTab? Tab);

    private sealed class Session(NamedPipeServerStream stream, CancellationToken token) : IDisposable
    {
        private readonly Channel<Reply> replies = Channel.CreateBounded<Reply>(8);
        public CancellationToken Token => token;

        public async Task SendAsync(string type, string key, int serial, CancellationToken ct)
        {
            using var timeout = CancellationTokenSource.CreateLinkedTokenSource(ct);
            timeout.CancelAfter(TimeSpan.FromSeconds(2));
            using var output = new MemoryStream(128);
            output.Position = 4;
            using (var json = new Utf8JsonWriter(output))
            {
                json.WriteStartObject();
                json.WriteString("type", type);
                if (key.Length != 0) json.WriteString("run", key);
                if (serial > 0) json.WriteNumber("serial", serial);
                json.WriteEndObject();
            }
            var bytes = output.ToArray();
            BinaryPrimitives.WriteInt32LittleEndian(bytes, bytes.Length-4);
            await stream.WriteAsync(bytes, timeout.Token).ConfigureAwait(false);
        }

        public async Task CancelAsync(string key)
        {
            try { await SendAsync("cancel", key, 0, token).ConfigureAwait(false); }
            catch (Exception e) when (TransportError(e) || e is OperationCanceledException) { Dispose(); }
        }

        public async Task ReceiveAsync()
        {
            byte[] header = new byte[4];
            while (true)
            {
                await stream.ReadExactlyAsync(header, token);
                int length = BinaryPrimitives.ReadInt32LittleEndian(header);
                if (length is < 1 or > 1024) throw new InvalidDataException();
                byte[] bytes = new byte[length];
                await stream.ReadExactlyAsync(bytes, token);
                using var document = JsonDocument.Parse(bytes);
                var data = document.RootElement;
                if (data.ValueKind != JsonValueKind.Object) throw new InvalidDataException();
                JsonElement Field(string name, JsonValueKind kind) =>
                    data.TryGetProperty(name, out var value) && value.ValueKind == kind
                        ? value : throw new InvalidDataException();
                int Number(string name) => Field(name, JsonValueKind.Number).TryGetInt32(out var n)
                    ? n : throw new InvalidDataException();
                bool Flag(string name) => data.TryGetProperty(name, out var value)
                    && value.ValueKind is JsonValueKind.True or JsonValueKind.False
                        ? value.GetBoolean() : throw new InvalidDataException();
                var key = Field("run", JsonValueKind.String).GetString()!;
                if (!Guid.TryParseExact(key, "N", out _)) throw new InvalidDataException();
                var type = Field("type", JsonValueKind.String).GetString();
                BrowserTab? tab = null;
                int serial = 0;
                if (type == "target")
                {
                    serial = Number("serial");
                    tab = new(Number("left"), Number("top"), Number("width"), Number("height"),
                        Number("index"), Number("count"), Flag("focused"));
                    if (serial < 1 || tab.Width is < 1 or > 100000 || tab.Height is < 1 or > 100000 ||
                        tab.Left is < -100000 or > 100000 || tab.Top is < -100000 or > 100000 ||
                        tab.Index < 0 || tab.Index >= tab.TabCount) throw new InvalidDataException();
                }
                else if (type != "done") throw new InvalidDataException();
                if (!replies.Writer.TryWrite(new(key, serial, Flag("closed"), tab))) throw new InvalidDataException();
            }
        }

        public async Task<Reply> NextAsync(string key, CancellationToken ct)
        {
            using var timeout = CancellationTokenSource.CreateLinkedTokenSource(ct);
            timeout.CancelAfter(TimeSpan.FromSeconds(7));
            while (true)
            {
                var reply = await replies.Reader.ReadAsync(timeout.Token);
                if (reply.Key == key) return reply;
            }
        }

        public void Dispose()
        {
            replies.Writer.TryComplete();
            stream.Dispose();
        }
    }
}
