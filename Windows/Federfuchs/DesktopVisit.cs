using System.Diagnostics;
using System.Runtime.InteropServices;

namespace Federfuchs;

/// One temporary, non-activating fox on the WinUI thread. A visit paints only.
/// The browser extension alone decides whether the real tab can be closed.
public sealed class DesktopVisit(Func<string, int, byte[]> frame) : IDisposable
{
    private const int Contact = 23;
    private static readonly int[] Delays =
    [
        44,44,44,44,44,44,44,44,44,44,44,44,44,44,
        36,36,36,36,50,43,36,29,22,60,34,36,38,42,44,48,52,56
    ];

    private CancellationTokenSource? trip;
    private Layer? actor, badge;
    private nint owner;
    private double scale;
    private Point feet;
    private bool facingRight, reduced, striking, disposed;
    private (string Name, int Index, bool Right)? previous;

    public async Task ApproachAsync(nint owner, BrowserTab? tab, CancellationToken token)
    {
        token.ThrowIfCancellationRequested();
        if (!Begin(owner, token, true, out var visit)) return;
        var ct = visit.Token;
        try
        {
            var aim = Aim(owner, tab);
            scale = aim.Dpi * 1.5;
            facingRight = aim.Right;
            if (aim.Marker)
            {
                badge = new Layer(owner, 152, 40, aim.Dpi);
                badge.Paint(Marker(aim.Right), false);
                badge.Move(new(aim.Target.X - Px(aim.Right ? 132 : 20, aim.Dpi), aim.Target.Y - Px(20, aim.Dpi)));
            }
            // Pivot (55,128), impact (209,42) in the original right-facing frame.
            var destination = new Point(aim.Target.X + Px(facingRight ? -154 : 154, scale),
                aim.Target.Y + Px(86, scale));
            await Travel(Home(), destination, ct);
            if (!reduced) await Strike(0, Contact, ct);
            ct.ThrowIfCancellationRequested();
            Draw("strike", Contact, feet, facingRight);
            // Keep contact visible while the caller verifies and closes this one tab.
        }
        catch
        {
            if (trip == visit) Stop();
            throw;
        }
    }

    public async Task RetreatAsync(CancellationToken token)
    {
        if (!striking || trip is not { } visit) return;
        using var motion = CancellationTokenSource.CreateLinkedTokenSource(token, visit.Token);
        try
        {
            await Task.Delay(Delays[Contact], motion.Token);
            motion.Token.ThrowIfCancellationRequested();
            badge?.Dispose();
            badge = null;
            if (!reduced) await Strike(Contact + 1, Delays.Length, motion.Token);
            await Travel(feet, Home(), motion.Token);
        }
        catch (OperationCanceledException) when (motion.IsCancellationRequested) { }
        finally { if (trip == visit) Stop(); }
    }

    public async Task PawAsync(nint owner, CancellationToken token)
    {
        if (striking || token.IsCancellationRequested) return;
        if (trip != null) { Stop(); return; }
        if (!Begin(owner, token, false, out var visit)) return;
        var ct = visit.Token;
        try
        {
            var area = WorkArea(owner);
            GetWindowRect(owner, out var room);
            var dpi = Dpi(owner);
            scale = dpi * 1.5;
            var start = Home();
            bool right = room.MidX < area.MidX;
            var side = right ? room.Right + Px(96, dpi) : room.Left - Px(96, dpi);
            var end = new Point(Fit(side, area.Left, area.Right, Px(92, dpi)),
                Math.Max(area.Top + Px(160, dpi), Math.Min(area.Bottom - Px(36, dpi), start.Y + Px(56, dpi))));
            await Travel(start, end, ct);
            Draw("idle", 0, end, !right);
            await Task.Delay(3000, ct);
            await Travel(end, Home(), ct);
        }
        catch (OperationCanceledException) when (ct.IsCancellationRequested) { }
        finally { if (trip == visit) Stop(); }
    }

    private bool Begin(nint window, CancellationToken token, bool strike, out CancellationTokenSource visit)
    {
        visit = null!;
        if (disposed || window == 0 || !GetWindowRect(window, out _)) return false;
        Stop();
        owner = window;
        striking = strike;
        reduced = SystemParametersInfoW(0x1042, 0, out int animations, 0) && animations == 0;
        trip = visit = CancellationTokenSource.CreateLinkedTokenSource(token);
        return true;
    }

    private void Stop()
    {
        var active = trip;
        trip = null;
        active?.Cancel();
        active?.Dispose();
        actor?.Dispose();
        badge?.Dispose();
        actor = badge = null;
        previous = null;
        striking = false;
    }

    public void Dispose()
    {
        disposed = true;
        Stop();
    }

    private async Task Strike(int first, int limit, CancellationToken token)
    {
        for (int index = first; index < limit; index++)
        {
            token.ThrowIfCancellationRequested();
            Draw("strike", index, feet, facingRight);
            await Task.Delay(Delays[index], token);
        }
    }

    private async Task Travel(Point from, Point to, CancellationToken token)
    {
        var right = to.X >= from.X;
        if (!reduced)
        {
            double dx = to.X - from.X, dy = to.Y - from.Y;
            double distance = Math.Sqrt(dx * dx + dy * dy);
            var arc = Math.Clamp(distance * .16, 28, 112 * scale);
            var duration = Math.Min(.48, .21 + distance / 2400);
            var watch = Stopwatch.StartNew();
            while (watch.Elapsed.TotalSeconds < duration)
            {
                token.ThrowIfCancellationRequested();
                var t = Math.Min(1, watch.Elapsed.TotalSeconds / duration);
                Draw("jump", 0, new(from.X + (int)Math.Round(dx * t),
                    from.Y + (int)Math.Round(dy * t - 4 * arc * t * (1 - t))), right);
                await Task.Delay(16, token);
            }
        }
        token.ThrowIfCancellationRequested();
        Draw("land", 0, to, right);
        await Task.Delay(56, token);
        token.ThrowIfCancellationRequested();
    }

    private void Draw(string name, int index, Point position, bool right)
    {
        feet = position;
        actor ??= new Layer(owner, 220, 150, scale);
        if (previous != (name, index, right))
        {
            actor.Paint(frame(name, index), !right);
            previous = (name, index, right);
        }
        actor.Move(new(feet.X - Px(right ? 55 : 165, scale), feet.Y - Px(128, scale)));
    }

    private Point Home()
    {
        if (!GetWindowRect(owner, out var room)) return feet;
        return new(room.MidX, room.Top + (room.Bottom - room.Top) * 2 / 3);
    }

    private static int Fit(int position, int start, int end, int inset) =>
        end - start < inset * 2 ? (start + end) / 2 : Math.Clamp(position, start + inset, end - inset);
    private static int Px(double n, double factor) => (int)Math.Round(n * factor);
    private static double Dpi(nint window) => Math.Clamp(GetDpiForWindow(window) / 96.0, 1, 5);

    private static Rect WorkArea(nint window)
    {
        var info = new MonitorInfo { Size = (uint)Marshal.SizeOf<MonitorInfo>() };
        if (GetMonitorInfoW(MonitorFromWindow(window, 2), ref info)) return info.Work;
        GetWindowRect(window, out var room);
        return room;
    }

    // Coordinates only guide the drawing. Use the foreground window's physical
    // bounds to handle mixed-DPI monitors without reading its title or contents.
    private static (Point Target, double Dpi, bool Right, bool Marker) Aim(nint room, BrowserTab? tab)
    {
        nint front = GetForegroundWindow();
        var dpi = Dpi(front);
        if (tab is { Focused: true, TabCount: > 0 } && front != 0 && front != room &&
            GetWindowRect(front, out var browser) &&
            Math.Min(Math.Abs(browser.Left - tab.Left), Math.Abs(browser.Left / dpi - tab.Left)) < 30 &&
            Math.Min(Math.Abs(browser.Top - tab.Top), Math.Abs(browser.Top / dpi - tab.Top)) < 30 &&
            Math.Abs((browser.Right - browser.Left) / dpi - tab.Width) < 30 &&
            Math.Abs((browser.Bottom - browser.Top) / dpi - tab.Height) < 30)
        {
            var screen = WorkArea(front);
            var width = Math.Clamp((tab.Width - 220.0) / tab.TabCount, 1, 244);
            var point = new Point(browser.Left + Px(45 + width * (tab.Index + 1) - Math.Min(18, width / 2), dpi),
                browser.Top + Px(23, dpi));
            if (point.X >= screen.Left && point.X < screen.Right && point.Y >= screen.Top && point.Y < screen.Bottom)
                return (point, dpi, point.X >= screen.MidX, false);
        }

        dpi = Dpi(room);
        GetWindowRect(room, out var panel);
        var area = WorkArea(room);
        bool right = panel.MidX < area.MidX;
        int x = right ? panel.Right + Px(408, dpi) : panel.Left - Px(408, dpi);
        int y = Math.Min(panel.Top - Px(40, dpi), (area.Top + area.Bottom) / 2 - Px(100, dpi));
        return (new(Fit(x, area.Left, area.Right, Px(84, dpi)), Fit(y, area.Top, area.Bottom, Px(64, dpi))),
            dpi, right, true);
    }

    // Small pixel-art tab for a demo or background window. Its X is inert.
    private static byte[] Marker(bool right)
    {
        const uint ink = 0xff422b26;
        var bytes = new byte[152 * 40 * 4];
        var pixels = MemoryMarshal.Cast<byte, uint>(bytes.AsSpan());
        int icon = right ? 24 : 48;
        int cross = right ? 132 : 20;
        for (int y = 0; y < 40; y++)
        for (int x = 0; x < 152; x++)
        {
            int dx = Math.Max(0, Math.Abs(x - 76) - 66), dy = Math.Max(0, Math.Abs(y - 20) - 10);
            int d = dx * dx + dy * dy;
            if (d > 81) continue;
            uint color = d > 49 ? ink : 0xfffff7e8;
            int u = x - icon, v = Math.Abs(y - 20);
            if (Math.Abs(u) < 12 && v < 8 && Math.Abs(u) + v < 17)
                color = u >= -3 && u + 2 * v <= 4 ? 0xffffffff : 0xffda3f38;
            if (v <= 6 && Math.Abs(Math.Abs(x - cross) - v) <= 1) color = ink;
            pixels[y * 152 + x] = color;
        }
        // Y O U T U B E in a five-by-seven dot alphabet.
        int[][] glyphs = [[17,17,10,4,4,4,4],[14,17,17,17,17,17,14],[17,17,17,17,17,17,14],
            [31,4,4,4,4,4,4],[17,17,17,17,17,17,14],[30,17,17,30,17,17,30],[31,16,16,30,16,16,31]];
        for (int letter = 0; letter < glyphs.Length; letter++)
        for (int y = 0; y < 14; y++)
        for (int x = 0; x < 10; x++)
            if ((glyphs[letter][y / 2] & (16 >> (x / 2))) != 0)
                pixels[(13 + y) * 152 + icon + 16 + letter * 11 + x] = ink;
        return bytes;
    }

    // A top-down 32-bit DIB retained throughout a single visit. Resample with
    // nearest neighbour so the sprite stays crisp when mirrored or DPI scaled.
    private sealed class Layer : IDisposable
    {
        private readonly nint hwnd, dc, bitmap, original, bits;
        private readonly int width, height;
        private readonly int[] scaled;
        private Point size;
        private bool visible;

        public Layer(nint owner, int width, int height, double scale)
        {
            this.width = width;
            this.height = height;
            size = new(Px(width, scale), Px(height, scale));
            scaled = new int[size.X * size.Y];
            const uint layered = 0x80000, transparent = 0x20, topmost = 8, toolWindow = 0x80, noActivate = 0x08000000;
            hwnd = CreateWindowExW(layered | transparent | topmost | toolWindow | noActivate, "STATIC", "",
                0x80000000, 0, 0, size.X, size.Y, owner, 0, 0, 0);
            if (hwnd == 0) return;
            dc = CreateCompatibleDC(0);
            if (dc == 0) return;
            var info = new BitmapInfo { Size = 40, Width = size.X, Height = -size.Y, Planes = 1, Depth = 32 };
            bitmap = CreateDIBSection(dc, ref info, 0, out bits, 0, 0);
            if (bitmap != 0) original = SelectObject(dc, bitmap);
        }

        public void Paint(byte[] bgra, bool mirror)
        {
            if (bits == 0 || bgra.Length != width * height * 4) return;
            var pixels = MemoryMarshal.Cast<byte, int>(bgra);
            for (int y = 0; y < size.Y; y++)
            {
                int row = (y * height / size.Y) * width;
                for (int x = 0; x < size.X; x++)
                {
                    int u = x * width / size.X;
                    scaled[y * size.X + x] = pixels[row + (mirror ? width - 1 - u : u)];
                }
            }
            Marshal.Copy(scaled, 0, bits, scaled.Length);
        }

        public void Move(Point position)
        {
            if (original == 0) return;
            var origin = new Point(0, 0);
            var blend = new Blend { Alpha = 255, Format = 1 };
            if (UpdateLayeredWindow(hwnd, 0, ref position, ref size, dc, ref origin, 0, ref blend, 2) && !visible)
            {
                ShowWindow(hwnd, 8); // SW_SHOWNA
                visible = true;
            }
        }

        public void Dispose()
        {
            if (hwnd != 0) DestroyWindow(hwnd);
            if (original != 0) SelectObject(dc, original);
            if (bitmap != 0) DeleteObject(bitmap);
            if (dc != 0) DeleteDC(dc);
        }
    }

    [StructLayout(LayoutKind.Sequential)] private record struct Point(int X, int Y);
    [StructLayout(LayoutKind.Sequential)] private struct Rect
    {
        public int Left, Top, Right, Bottom;
        public readonly int MidX => (Left + Right) / 2;
    }
    [StructLayout(LayoutKind.Sequential)] private struct MonitorInfo { public uint Size; public Rect Monitor, Work; public uint Flags; }
    [StructLayout(LayoutKind.Sequential)] private struct Blend { public byte Op, Flags, Alpha, Format; }
    [StructLayout(LayoutKind.Sequential)] private struct BitmapInfo
    {
        public uint Size;
        public int Width, Height;
        public ushort Planes, Depth;
        public uint Compression, SizeImage;
        public int XPels, YPels;
        public uint Used, Important, Color;
    }
    [DllImport("user32.dll")] private static extern bool GetWindowRect(nint window, out Rect rect);
    [DllImport("user32.dll")] private static extern uint GetDpiForWindow(nint window);
    [DllImport("user32.dll")] private static extern nint GetForegroundWindow();
    [DllImport("user32.dll")] private static extern nint MonitorFromWindow(nint window, uint flags);
    [DllImport("user32.dll")] private static extern bool GetMonitorInfoW(nint monitor, ref MonitorInfo info);
    [DllImport("user32.dll")] private static extern bool SystemParametersInfoW(uint action, uint param, out int result, uint flags);
    [DllImport("user32.dll", CharSet = CharSet.Unicode, ExactSpelling = true)]
    private static extern nint CreateWindowExW(uint exStyle, string cls, string title, uint style,
        int x, int y, int w, int h, nint owner, nint menu, nint instance, nint data);
    [DllImport("user32.dll")] private static extern bool ShowWindow(nint hwnd, int show);
    [DllImport("user32.dll")] private static extern bool DestroyWindow(nint hwnd);
    [DllImport("user32.dll")] private static extern bool UpdateLayeredWindow(nint hwnd, nint screen, ref Point at,
        ref Point size, nint source, ref Point from, uint key, ref Blend blend, uint flags);
    [DllImport("gdi32.dll")] private static extern nint CreateCompatibleDC(nint dc);
    [DllImport("gdi32.dll")] private static extern nint CreateDIBSection(nint dc, ref BitmapInfo info, uint usage,
        out nint bits, nint section, uint offset);
    [DllImport("gdi32.dll")] private static extern nint SelectObject(nint dc, nint value);
    [DllImport("gdi32.dll")] private static extern bool DeleteObject(nint value);
    [DllImport("gdi32.dll")] private static extern bool DeleteDC(nint dc);
}
