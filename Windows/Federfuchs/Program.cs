using System.Runtime.InteropServices;
using Microsoft.UI.Dispatching;
using Microsoft.UI.Xaml;

namespace Federfuchs;

internal static class Program
{
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern nint FindWindow(string? className, string title);
    [DllImport("user32.dll")] private static extern bool ShowWindowAsync(nint window, int command);
    [DllImport("user32.dll")] private static extern bool SetForegroundWindow(nint window);

    [STAThread]
    static void Main()
    {
        // A second launch should restore the existing save owner.
        using var instance = new Mutex(true, @"Local\Federfuchs.Desktop", out bool first);
        if (!first)
        {
            var current = FindWindow(null, "Federfuchs");
            if (current != 0) { ShowWindowAsync(current, 9); SetForegroundWindow(current); }
            return;
        }
        WinRT.ComWrappersSupport.InitializeComWrappers();
        Application.Start(initialization =>
        {
            SynchronizationContext.SetSynchronizationContext(
                new DispatcherQueueSynchronizationContext(DispatcherQueue.GetForCurrentThread()));
            _ = new App();
        });
    }
}

public sealed partial class App : Application
{
    private Window? _window;
    protected override void OnLaunched(LaunchActivatedEventArgs args)
    {
        var resources = new ResourceDictionary();
        resources.MergedDictionaries.Add(new Microsoft.UI.Xaml.Controls.XamlControlsResources());
        Resources = resources;
        _window = new MainWindow();
        _window.Activate();
    }
}
