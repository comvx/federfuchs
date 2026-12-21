using Microsoft.UI;
using Microsoft.UI.Text;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;
using Microsoft.UI.Xaml.Media.Imaging;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.WindowsRuntime;
using Federfuchs.Core;

namespace Federfuchs;

internal sealed partial class MainWindow
{
    private static SolidColorBrush Paint(int rgb) =>
        new(ColorHelper.FromArgb(255, (byte)(rgb >> 16), (byte)(rgb >> 8), (byte)rgb));
    private bool Dark => root.ActualTheme == ElementTheme.Dark;
    private SolidColorBrush Paper => Paint(Dark ? 0x221f20 : 0xfffbf6);
    private SolidColorBrush Surface => Paint(Dark ? 0x302c2c : 0xf6efe8);
    private SolidColorBrush Ink => Paint(Dark ? 0xfff7ee : 0x302321);
    private SolidColorBrush Dim => Paint(Dark ? 0xd1bdb1 : 0x715c52);
    private SolidColorBrush Accent => Paint(Dark ? 0xffad78 : 0xa83c12);
    private SolidColorBrush Tint => Paint(Dark ? 0x4b3024 : 0xfce8d9);
    private SolidColorBrush ActionColor => Paint(Dark ? 0xffa268 : 0xb83f10);
    private SolidColorBrush OnAction => Paint(Dark ? 0x361506 : 0xfffcf6);

    private TextBlock Label(string text, double size = 14, bool bold = false, bool muted = false) => new()
    {
        Text = text, FontSize = size,
        FontFamily = new FontFamily(size >= 19 ? "Georgia" : "Segoe UI"),
        FontWeight = bold ? FontWeights.Bold : FontWeights.Normal,
        TextWrapping = TextWrapping.Wrap, Foreground = muted ? Dim : Ink,
        VerticalAlignment = VerticalAlignment.Center
    };

    private Button Btn(string text, Action onTap, bool primary = false, bool enabled = true)
    {
        var button = new Button
        {
            Content = text, Padding = new(10, 4, 10, 5), MinHeight = 30, MinWidth = 0,
            Background = primary ? ActionColor : Tint, Foreground = primary ? OnAction : Accent,
            FontWeight = FontWeights.SemiBold, FontSize = 13, CornerRadius = new(8),
            HorizontalContentAlignment = HorizontalAlignment.Center,
            VerticalContentAlignment = VerticalAlignment.Center, IsEnabled = enabled,
            BorderThickness = new(0)
        };
        button.Click += (_, _) => onTap();
        return button;
    }

    private Button Glyph(string glyph, string hint, Action tap, bool active = false)
    {
        var button = Btn(glyph, tap);
        button.FontFamily = new FontFamily(glyph == "🐾" ? "Segoe UI Emoji" : "Segoe Fluent Icons, Segoe MDL2 Assets");
        button.FontSize = 16;
        button.Width = 34;
        button.Padding = new(0);
        button.Background = active ? Tint : Paper;
        button.Foreground = active ? Accent : Dim;
        ToolTipService.SetToolTip(button, hint);
        AutomationProperties.SetName(button, hint);
        return button;
    }
    private static StackPanel Column(double spacing = 10) => new() { Spacing = spacing };
    private static StackPanel Row(double spacing = 8) =>
        new() { Spacing = spacing, Orientation = Orientation.Horizontal };
    private static Grid Pair(UIElement left, UIElement right)
    {
        var grid = new Grid { ColumnSpacing = 8 };
        grid.ColumnDefinitions.Add(new() { Width = new(1, GridUnitType.Star) });
        grid.ColumnDefinitions.Add(new() { Width = GridLength.Auto });
        Grid.SetColumn((FrameworkElement)right, 1);
        grid.Children.Add(left);
        grid.Children.Add(right);
        return grid;
    }
    private Border Card(UIElement content) => new()
    {
        Background = Surface, CornerRadius = new(10), Padding = new(12), Child = content
    };
    private static ScrollViewer Scroll(UIElement content) => new()
    {
        Content = content, HorizontalContentAlignment = HorizontalAlignment.Stretch,
        VerticalScrollBarVisibility = ScrollBarVisibility.Auto,
        HorizontalScrollBarVisibility = ScrollBarVisibility.Disabled,
        HorizontalScrollMode = ScrollMode.Disabled, VerticalScrollMode = ScrollMode.Enabled
    };

    private Image SceneImage(ShopItem item, double width, double height, bool animate = false)
    {
        var image = new Image { Width = width, Height = height, Stretch = Stretch.UniformToFill };
        AutomationProperties.SetName(image, item.Title);
        if (animate)
        {
            scene = image;
            preview = item;
            DrawScene(true);
        }
        else
        {
            var data = Pixels(item, "idle", 0, 0);
            var bitmap = new WriteableBitmap(220, 111);
            CopyBitmap(bitmap, data);
            image.Source = bitmap;
        }
        return image;
    }
    private byte[] Pixels(ShopItem? item, string pose, int frame, int ambient) =>
        StudioArt.Scene(item?.Category == ShopCategory.Places ? item.Index : Game.Place,
            item?.Category == ShopCategory.Outfits ? item.Index : Game.Outfit,
            item?.Category == ShopCategory.Furs ? item.Index : Game.Fur,
            item?.Category == ShopCategory.Machines ? item.Index : Game.Machine, pose, frame, ambient, compact);

    private static void CopyBitmap(WriteableBitmap bitmap, byte[] data)
    {
        using (var pixels = bitmap.PixelBuffer.AsStream()) pixels.Write(data.AsSpan());
        bitmap.Invalidate();
    }

    private Image? scene;
    private ShopItem? preview;
    private byte[]? magnified;
    private (string Pose, int Frame, int Ambient) lastFrame;
    private long whipStart;
    private void DrawScene(bool force = false)
    {
        if (scene == null || closed) return;
        long ms = Environment.TickCount64;
        var now = DateTimeOffset.Now;
        bool warning = reminder.Visible && preview == null;
        string pose = preview != null ? "type" : outside ? "away" : warning ? "whip" :
            !state.Paused && now < typingUntil ? "type" : now >= sleepAt ? "sleep" : "idle";
        int ambient = (int)(ms / 250 % 1000000);
        int frame = pose switch
        {
            "type" => (int)(ms * 12 / 1000 % 840),
            "whip" => (int)Math.Clamp((ms - whipStart) * 24 / 1000, 0L, 31L),
            _ => ambient
        };
        if (!motion.AnimationsEnabled) { frame = pose == "whip" ? 31 : 0; ambient = 0; }
        if (!force && lastFrame == (pose, frame, ambient)) return;
        lastFrame = (pose, frame, ambient);
        int width = compact ? 320 : 440;
        int first = compact ? 18 : 0;
        if (scene.Source is not WriteableBitmap bitmap || bitmap.PixelWidth != width)
        {
            bitmap = new WriteableBitmap(width, 222);
            scene.Source = bitmap;
        }
        if (magnified?.Length != width * 222 * 4) magnified = new byte[width * 222 * 4];
        var input = MemoryMarshal.Cast<byte, uint>(Pixels(preview, pose, frame, ambient).AsSpan());
        var result = MemoryMarshal.Cast<byte, uint>(magnified.AsSpan());
        // Double every source pixel exactly and keep the fox in the mini crop.
        for (int y = 0; y < 111; y++)
        {
            var line = result.Slice(y * width * 2, width);
            for (int x = 0; x < width / 2; x++)
                line[x * 2] = line[x * 2 + 1] = input[y * 220 + first + x];
            line.CopyTo(result.Slice((2 * y + 1) * width, width));
        }
        CopyBitmap(bitmap, magnified);
    }
}
