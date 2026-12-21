using System.Diagnostics;
using System.Text.Json;
using System.Buffers.Binary;
using Federfuchs;

// Synthetic browser endpoints only. No browser, profiles or registration.
if (args is ["test-host", var instance]) {
    return await NativeHost.RunAsync(["chrome-extension://aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa/"],
        "FF.Mock." + Guid.ParseExact(instance,"N").ToString("N"));
}
var id = Guid.NewGuid().ToString("N");
using var lifetime = new CancellationTokenSource(TimeSpan.FromSeconds(20));
var token = lifetime.Token;
using var bridge = new BrowserBridge("FF.Mock." + id);
int visits = 0, retreats = 0;
Task Approach(BrowserTab tab)
{
    Assert(tab == new BrowserTab(-10,20,1024,768,1,3,true));
    visits++;
    return Task.CompletedTask;
}
Task Retreat()
{
    retreats++;
    return Task.CompletedTask;
}
static void Assert(bool ok)
{
    if (!ok) throw new InvalidOperationException("Unexpected bridge state.");
}

async Task<Process> Connect()
{
    var p = Process.Start(new ProcessStartInfo("dotnet")
    {
        ArgumentList = { typeof(Program).Assembly.Location, "test-host", id },
        UseShellExecute = false, RedirectStandardInput = true, RedirectStandardOutput = true
    })!;
    Assert((await Read(p, "ready")).GetProperty("type").GetString() == "ready");
    return p;
}
async Task<JsonElement> Read(Process p, string type)
{
    var source = p.StandardOutput.BaseStream;
    var header = new byte[4];
    await source.ReadExactlyAsync(header,token);
    var length = BinaryPrimitives.ReadInt32LittleEndian(header);
    Assert(length is > 0 and <= 1024);
    var body = new byte[length];
    await source.ReadExactlyAsync(body,token);
    var obj = JsonSerializer.Deserialize<JsonElement>(body);
    Assert(obj.GetProperty("type").GetString() == type);
    return obj;
}
async Task Post(Process p, object message)
{
    var data = JsonSerializer.SerializeToUtf8Bytes(message);
    var output = p.StandardInput.BaseStream;
    await output.WriteAsync(BitConverter.GetBytes(data.Length), token);
    await output.WriteAsync(data, token);
    await output.FlushAsync(token);
}
async Task Reply(Process p, bool cancel = false)
{
    var run = (await Read(p,"scan")).GetProperty("run").GetString();
    await Post(p, new { type="target", run, serial=1, closed=false, index=1, count=3,
        left=-10, top=20, width=1024, height=768, focused=true });
    var next = await Read(p,cancel ? "cancel" : "hit");
    Assert(next.GetProperty("run").GetString() == run);
    if (cancel) return;
    Assert(next.GetProperty("serial").GetInt32() == 1);
    await Post(p, new { type="done", run, closed=true });
}

Assert(!bridge.IsConnected && await bridge.CloseYouTubeAsync(Approach,Retreat,token) == 0);
bridge.SetEnabled(true);
using var one = await Connect();
using var two = await Connect();
Assert(bridge.IsConnected);
var replies = Task.WhenAll(Reply(one), Reply(two));
Assert(await bridge.CloseYouTubeAsync(Approach,Retreat,token) == 2);
await replies;
Assert(visits == 2 && retreats == 2);
two.StandardInput.Close();
await two.WaitForExitAsync(token);
await Task.Delay(100, token);
using var cancel = CancellationTokenSource.CreateLinkedTokenSource(token);
var cancelled = Reply(one,true);
try
{
    await bridge.CloseYouTubeAsync(_ => { cancel.Cancel(); return Task.CompletedTask; }, Retreat, cancel.Token);
    throw new InvalidOperationException("Cancellation was ignored.");
}
catch (OperationCanceledException) when (cancel.IsCancellationRequested) { }
await cancelled;
Assert(visits == 2 && retreats == 3);
var again = Reply(one);
Assert(await bridge.CloseYouTubeAsync(Approach,Retreat,token) == 1);
await again;
using var bad = await Connect();
await Post(bad, new { type="done", run=Guid.NewGuid().ToString("N"), closed=false, extra="rejected" });
await bad.WaitForExitAsync(token);
Assert(bad.ExitCode == 1);
// Turning off the feature at the last moment must still run retreat.
var disabling = Task.Run(async () =>
{
    var run = (await Read(one, "scan")).GetProperty("run").GetString();
    await Post(one, new { type="target", run, serial=1, closed=false, index=1, count=3,
        left=-10, top=20, width=1024, height=768, focused=true });
    await one.WaitForExitAsync(token);
});
try
{
    await bridge.CloseYouTubeAsync(_ => { bridge.SetEnabled(false); return Task.CompletedTask; }, Retreat, token);
    throw new InvalidOperationException("Disabling the bridge did not cancel the visit.");
}
catch (OperationCanceledException) when (!token.IsCancellationRequested) { }
await disabling;
Assert(retreats == 5);

Assert(!bridge.IsConnected && await bridge.CloseYouTubeAsync(Approach,Retreat,token) == 0);
Console.WriteLine("PASS opt-in, two hosts, local framing, metadata, cancellation, retry, schema, disconnect");
return 0;
