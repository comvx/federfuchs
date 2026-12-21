using System.Runtime.InteropServices;

namespace Federfuchs;

/// Opt-in, keyboard-only event counter on the existing WinUI window.
/// Call on its UI thread. No keyboard hook, device polling or text translation.
public sealed class InputCounter : IDisposable
{
    private const uint WmInput = 0x00FF, WmNcDestroy = 0x0082;
    private const uint InputSink = 0x100, Remove = 1, RidInput = 0x10000003;
    private readonly nint hwnd;
    private readonly SubclassProc callback;
    private bool enabled, disposed;
    private int count;

    public InputCounter(nint hwnd)
    {
        this.hwnd = hwnd;
        callback = Receive;
    }

    public int TakeCount() => Interlocked.Exchange(ref count, 0);

    public bool SetEnabled(bool value)
    {
        if (disposed || hwnd == 0) return false;
        if (enabled == value) return true;
        TakeCount();
        if (value && !SetWindowSubclass(hwnd, callback, 1, 0)) return false;

        // Generic desktop usage page, keyboard usage. Keep normal input delivery intact.
        var device = new Device { Page = 1, Usage = 6, Flags = value ? InputSink : Remove, Target = value ? hwnd : 0 };
        var registered = RegisterRawInputDevices(ref device, 1, (uint)Marshal.SizeOf<Device>());
        enabled = value && registered;
        if (!enabled) RemoveWindowSubclass(hwnd, callback, 1);
        return registered;
    }

    private nint Receive(nint window, uint message, nuint wParam, nint lParam, nuint id, nuint data)
    {
        if (message == WmInput && enabled) CountPress(lParam);
        if (message == WmNcDestroy) Dispose();
        return DefSubclassProc(window, message, wParam, lParam);
    }

    private void CountPress(nint input)
    {
        // RAWINPUTHEADER = two DWORDs and two pointers. RAWKEYBOARD.Flags follows
        // its first USHORT. Read only packet type and the make/break bit.
        int header = 8 + 2 * IntPtr.Size;
        Span<byte> packet = stackalloc byte[48];
        uint size = (uint)packet.Length;
        uint length = GetRawInputData(input, RidInput, ref packet[0], ref size, (uint)header);
        if (length == header + 16 && MemoryMarshal.Read<uint>(packet) == 1 &&
            (packet[header + 2] & 1) == 0) Interlocked.Increment(ref count);
        packet.Clear();
    }

    public void Dispose()
    {
        if (disposed) return;
        SetEnabled(false);
        disposed = true;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct Device { public ushort Page, Usage; public uint Flags; public nint Target; }
    private delegate nint SubclassProc(nint hwnd, uint msg, nuint wParam, nint lParam, nuint id, nuint data);
    [DllImport("comctl32.dll")]
    private static extern bool SetWindowSubclass(nint hwnd, SubclassProc callback, nuint id, nuint data);
    [DllImport("comctl32.dll")]
    private static extern bool RemoveWindowSubclass(nint hwnd, SubclassProc callback, nuint id);
    [DllImport("comctl32.dll")]
    private static extern nint DefSubclassProc(nint hwnd, uint msg, nuint wParam, nint lParam);
    [DllImport("user32.dll")]
    private static extern bool RegisterRawInputDevices(ref Device device, uint count, uint size);
    [DllImport("user32.dll")]
    private static extern uint GetRawInputData(nint input, uint command, ref byte packet, ref uint size, uint header);
}
