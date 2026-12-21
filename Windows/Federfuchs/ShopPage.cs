using System.Globalization;
using Federfuchs.Core;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Automation;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Media;

namespace Federfuchs;

internal sealed partial class MainWindow
{
    private ShopCategory shopCategory = ShopCategory.Places;
    private ShopItem? shopPreview;
    private int? shopFur;
    private readonly double[] shopOffsets = new double[Enum.GetValues<ShopCategory>().Length];
    private int shopRevision;

    private void ResetShop()
    {
        ++shopRevision;
        shopCategory = ShopCategory.Places;
        shopPreview = null;
        shopFur = null;
        Array.Clear(shopOffsets);
    }

    private static string ShopCoins(int amount) => amount == 1 ? "1 Münze"
        : amount.ToString("N0", CultureInfo.GetCultureInfo("de-DE")) + " Münzen";

    private static string StoreTitle(ShopCategory category) => category switch
    {
        ShopCategory.Places => "Reisebüro",
        ShopCategory.Outfits => "Hutladen",
        ShopCategory.Furs => "Fellstudio",
        ShopCategory.Machines => "Schreibmaschinen",
        _ => category.Title()
    };

    private UIElement ShopPage()
    {
        int revision = ++shopRevision;
        if (shopPreview is { } item) return ShopPreviewPage(item);

        var category = shopCategory;
        var page = new Grid { MaxWidth = 440, MaxHeight = 430, Padding = new(14, 8, 14, 8) };
        page.RowDefinitions.Add(new() { Height = new(40) });
        page.RowDefinitions.Add(new() { Height = new(36) });
        page.RowDefinitions.Add(new() { Height = GridLength.Auto });
        page.RowDefinitions.Add(new() { Height = new(1, GridUnitType.Star) });

        var balance = Row(12);
        if (category == ShopCategory.Places)
        {
            var places = category.Items();
            var count = Label($"{places.Count(Game.Owns)} von {places.Count}", 12, false, true);
            ToolTipService.SetToolTip(count, "Freigeschaltete Orte");
            balance.Children.Add(count);
        }
        balance.Children.Add(Label(ShopCoins(Game.Coins), 14, true));
        page.Children.Add(Pair(Label(StoreTitle(category), 21, true), balance));

        var tabs = new Grid { ColumnSpacing = 2, Padding = new(3), Background = Surface, CornerRadius = new(10) };
        foreach (var store in Enum.GetValues<ShopCategory>())
        {
            bool selected = store == category;
            var button = Btn(store.Title(), () =>
            {
                if (revision != shopRevision || store == shopCategory) return;
                shopCategory = store;
                if (store == ShopCategory.Furs) shopFur = Game.Fur;
                Refresh();
            }, selected);
            button.Padding = new(2, 0, 2, 0);
            button.HorizontalAlignment = HorizontalAlignment.Stretch;
            if (!selected) { button.Background = Surface; button.Foreground = Dim; }
            ToolTipService.SetToolTip(button, StoreTitle(store));
            AutomationProperties.SetName(button, selected ? $"{store.Title()}, ausgewählt" : store.Title());
            Grid.SetColumn(button, tabs.ColumnDefinitions.Count);
            tabs.ColumnDefinitions.Add(new() { Width = new(1, GridUnitType.Star) });
            tabs.Children.Add(button);
        }
        Grid.SetRow(tabs, 1);
        page.Children.Add(tabs);

        if (category == ShopCategory.Furs)
        {
            var studio = FurStudio(revision);
            Grid.SetRow((FrameworkElement)studio, 3);
            page.Children.Add(studio);
            return page;
        }

        var sections = category.Sections();
        // Two rows per destination group. All cards stay inside one continuous
        // ScrollViewer so the header, category tabs and jump links stay still.
        double rowHeight = sections.Count > 1 ? 153 : 167;
        double sectionHeight = rowHeight * 2;
        var products = new Grid { ColumnSpacing = 8, Padding = new(0, 0, 8, 0) };
        for (int i = 0; i < 2; i++) products.ColumnDefinitions.Add(new() { Width = new(1, GridUnitType.Star) });
        for (int section = 0; section < sections.Count; section++)
        {
            var items = category.Items(section);
            for (int i = 0; i < 2; i++) products.RowDefinitions.Add(new() { Height = new(rowHeight) });
            for (int i = 0; i < items.Count; i++)
            {
                var product = ShopTile(items[i], revision);
                Grid.SetRow(product, section * 2 + i / 2);
                Grid.SetColumn(product, i % 2);
                products.Children.Add(product);
            }
        }

        var scroll = Scroll(products);
        Grid.SetRow(scroll, 3);
        page.Children.Add(scroll);
        if (sections.Count == 1) return page;

        var links = new Grid { Height = 32, ColumnSpacing = 2 };
        var buttons = new List<Button>();
        var marks = new List<Border>();
        int highlighted = -1;
        void Highlight(double offset)
        {
            int current = Math.Clamp((int)(offset / sectionHeight + .5), 0, sections.Count - 1);
            if (highlighted == current) return;
            highlighted = current;
            for (int i = 0; i < buttons.Count; i++)
            {
                bool on = i == current;
                buttons[i].Foreground = on ? Accent : Dim;
                marks[i].Visibility = on ? Visibility.Visible : Visibility.Collapsed;
                AutomationProperties.SetName(buttons[i], on ? $"{sections[i]}, ausgewählt" : sections[i]);
            }
        }

        for (int i = 0; i < sections.Count; i++)
        {
            int target = i;
            var link = Btn(sections[i], () =>
            {
                if (revision != shopRevision) return;
                scroll.ChangeView(null, target * sectionHeight, null, true);
            });
            link.Padding = new(0);
            link.FontSize = 12;
            link.Background = Paper;
            link.HorizontalAlignment = HorizontalAlignment.Stretch;
            var mark = new Border
            {
                Height = 2, Background = Accent, CornerRadius = new(1), Margin = new(5, 0, 5, 0),
                VerticalAlignment = VerticalAlignment.Bottom, IsHitTestVisible = false
            };
            links.ColumnDefinitions.Add(new() { Width = new(1, GridUnitType.Star) });
            Grid.SetColumn(link, i);
            Grid.SetColumn(mark, i);
            links.Children.Add(link);
            links.Children.Add(mark);
            buttons.Add(link);
            marks.Add(mark);
        }
        Grid.SetRow(links, 2);
        page.Children.Add(links);

        // Ignore events from a detached shop. Only an explicit jump or the
        // initial restoration can reposition the list, never a scroll callback.
        double previous = shopOffsets[(int)category];
        Highlight(previous);
        bool restoring = previous > 0;
        scroll.ViewChanged += (_, _) =>
        {
            if (restoring || revision != shopRevision || !scroll.IsLoaded) return;
            double offset = Math.Max(0, scroll.VerticalOffset);
            shopOffsets[(int)category] = offset;
            Highlight(offset);
        };
        if (restoring)
        {
            void Restore()
            {
                if (revision != shopRevision || !restoring || !scroll.IsLoaded) return;
                scroll.ChangeView(null, previous, null, true);
                restoring = false;
            }
            scroll.Loaded += (_, _) =>
            {
                if (scroll.ScrollableHeight > 0) Restore();
                else scroll.DispatcherQueue.TryEnqueue(Restore);
            };
        }
        return page;
    }

    private UIElement ShopPicture(ShopItem item, double width, double height, double zoom = 1)
    {
        var image = SceneImage(item, width, height);
        if (zoom > 1)
        {
            bool machine = item.Category == ShopCategory.Machines;
            image.RenderTransform = new ScaleTransform
            {
                ScaleX = zoom, ScaleY = zoom,
                CenterX = width * (machine ? .38 : item.Category == ShopCategory.Furs ? .12 : .06),
                CenterY = height * (machine ? .88 : item.Category == ShopCategory.Furs ? .30 : 0)
            };
        }
        var crop = new Grid
        {
            Width = width, Height = height,
            Clip = new RectangleGeometry { Rect = new Windows.Foundation.Rect(0, 0, width, height) }
        };
        crop.Children.Add(image);
        return new Border { Child = crop, CornerRadius = new(8), HorizontalAlignment = HorizontalAlignment.Center };
    }

    private FrameworkElement ShopTile(ShopItem item, int revision)
    {
        var tile = Column(3);
        tile.VerticalAlignment = VerticalAlignment.Center;
        tile.HorizontalAlignment = HorizontalAlignment.Center;
        var open = Btn("", () =>
        {
            if (revision != shopRevision) return;
            shopPreview = item;
            Refresh();
        });
        open.Content = ShopPicture(item, 180, item.Detail == null ? 90 : 80,
            item.Category switch { ShopCategory.Outfits => 1.32, ShopCategory.Machines => 1.93, _ => 1 });
        open.Padding = new(0);
        open.HorizontalAlignment = HorizontalAlignment.Center;
        open.Background = Surface;
        AutomationProperties.SetName(open, $"{item.Title} in der Vorschau öffnen");
        ToolTipService.SetToolTip(open, "Große Vorschau öffnen");
        tile.Children.Add(open);
        var title = Label(item.Title, 14, true);
        title.HorizontalAlignment = HorizontalAlignment.Center;
        tile.Children.Add(title);
        if (item.Detail is { } detail)
        {
            var info = Label(detail, 12, false, true);
            info.HorizontalAlignment = HorizontalAlignment.Center;
            tile.Children.Add(info);
        }
        tile.Children.Add(ShopAction(item, revision));
        return tile;
    }

    private FrameworkElement ShopAction(ShopItem item, int revision)
    {
        bool active = Game.Equipped(item);
        bool owned = Game.Owns(item);
        if (active || (!owned && item.Price == null))
        {
            var status = Label(active ? "✓  Aktiv" : "Briefgeschenk", 13, active, !active);
            status.Foreground = active ? Accent : Dim;
            status.HorizontalAlignment = HorizontalAlignment.Center;
            var slot = new Border { Height = 30, Child = status };
            if (!active) ToolTipService.SetToolTip(slot, "Wird über die Post im Auftragsmodus freigeschaltet.");
            return slot;
        }

        int cost = item.Price ?? 0;
        var action = Btn(owned ? "Auswählen" : $"Kaufen · {ShopCoins(cost)}", () =>
        {
            if (revision != shopRevision || !Game.Select(item)) return;
            Changed();
            Refresh();
        }, false, owned || Game.Coins >= cost);
        action.HorizontalAlignment = HorizontalAlignment.Center;
        AutomationProperties.SetName(action, owned ? $"{item.Title} auswählen" : $"{item.Title} für {ShopCoins(cost)} kaufen");
        return action;
    }

    private UIElement FurStudio(int revision)
    {
        int[] colors = [0xf97930, 0xf1f6ff, 0x5a6074, 0x995734, 0xfb7fac, 0x5098ed];
        var furs = ShopCategory.Furs.Items();
        var item = furs[shopFur ?? Game.Fur];
        var studio = Column(10);
        studio.Padding = new(0, 12, 0, 6);
        studio.Children.Add(ShopPicture(item, 400, 184, 1.12));
        var choices = Row(12);
        choices.HorizontalAlignment = HorizontalAlignment.Center;
        foreach (var fur in furs)
        {
            bool active = Game.Equipped(fur);
            var swatch = Btn("", () =>
            {
                if (revision != shopRevision || shopFur == fur.Index) return;
                shopFur = fur.Index;
                Refresh();
            });
            swatch.Width = swatch.Height = 46;
            swatch.Padding = new(0);
            swatch.CornerRadius = new(23);
            swatch.Background = Paper;
            swatch.BorderThickness = new(2);
            swatch.BorderBrush = fur == item ? Accent : Paper;
            var circle = new Grid { Width = 38, Height = 38 };
            circle.Children.Add(new Border
            {
                Background = Paint(colors[fur.Index]), CornerRadius = new(19),
                BorderBrush = Dim, BorderThickness = new(1)
            });
            if (active)
            {
                var check = Label("✓", 12, true);
                check.Foreground = Paper;
                check.HorizontalAlignment = HorizontalAlignment.Center;
                circle.Children.Add(new Border
                {
                    Background = Ink, Width = 17, Height = 17, CornerRadius = new(9), Child = check,
                    HorizontalAlignment = HorizontalAlignment.Right, VerticalAlignment = VerticalAlignment.Bottom
                });
            }
            swatch.Content = circle;
            string state = active ? "Aktiv" : Game.Owns(fur) ? "Gekauft" : "Vorschau";
            AutomationProperties.SetName(swatch, $"{fur.Title}, {state}");
            ToolTipService.SetToolTip(swatch, fur.Title);
            choices.Children.Add(swatch);
        }
        studio.Children.Add(choices);
        var info = Column(2);
        info.Children.Add(Label(item.Title, 16, true));
        info.Children.Add(Label(Game.Equipped(item) ? "Deine Fellfarbe" : "Vorschau", 12, false, true));
        var details = Pair(info, ShopAction(item, revision));
        details.Margin = new(8, 0, 8, 0);
        studio.Children.Add(details);
        return studio;
    }

    private static Grid ShopNavigationRow(FrameworkElement left, FrameworkElement center,
        FrameworkElement right, double sideWidth)
    {
        var row = new Grid { Margin = new(14, 0, 14, 0) };
        row.ColumnDefinitions.Add(new() { Width = new(sideWidth) });
        row.ColumnDefinitions.Add(new() { Width = new(1, GridUnitType.Star) });
        row.ColumnDefinitions.Add(new() { Width = new(sideWidth) });
        left.HorizontalAlignment = HorizontalAlignment.Left;
        center.HorizontalAlignment = HorizontalAlignment.Center;
        right.HorizontalAlignment = HorizontalAlignment.Right;
        Grid.SetColumn(center, 1);
        Grid.SetColumn(right, 2);
        row.Children.Add(left);
        row.Children.Add(center);
        row.Children.Add(right);
        return row;
    }

    private UIElement ShopPreviewPage(ShopItem item)
    {
        int revision = shopRevision;
        var items = item.Category.Items();
        void Move(int step)
        {
            if (revision != shopRevision) return;
            shopPreview = items[(item.Index + step + items.Count) % items.Count];
            Refresh();
        }
        var page = Column(10);
        page.MaxWidth = 440;
        page.MaxHeight = 430;
        page.Padding = new(0, 10, 0, 10);
        void ClosePreview()
        {
            if (revision != shopRevision) return;
            shopPreview = null;
            Refresh();
        }
        var back = Btn("‹  Zurück", ClosePreview);
        back.KeyboardAccelerators.Add(new Microsoft.UI.Xaml.Input.KeyboardAccelerator
        {
            Key = Windows.System.VirtualKey.Escape
        });
        page.Children.Add(ShopNavigationRow(back, Label("Vorschau", 17, true),
            Label(ShopCoins(Game.Coins), 14, true), 134));
        page.Children.Add(SceneImage(item, 440, 222, true));

        var previous = Btn("‹", () => Move(-1));
        var next = Btn("›", () => Move(1));
        foreach (var button in new[] { previous, next })
        {
            button.Width = 40;
            button.FontSize = 18;
            button.Padding = new(0);
        }
        AutomationProperties.SetName(previous, "Vorherige Vorschau");
        AutomationProperties.SetName(next, "Nächste Vorschau");
        var summary = Column(2);
        var name = Label(item.Title, 20, true);
        name.HorizontalAlignment = HorizontalAlignment.Center;
        summary.Children.Add(name);
        var subtitle = Label(item.Detail ?? $"{item.Category.Title()} · {item.Index + 1} von {items.Count}", 13, false, true);
        subtitle.HorizontalAlignment = HorizontalAlignment.Center;
        summary.Children.Add(subtitle);
        page.Children.Add(ShopNavigationRow(previous, summary, next, 46));
        var actions = Row(10);
        actions.HorizontalAlignment = HorizontalAlignment.Center;
        if (!Game.Owns(item) && item.Price is int cost && cost > Game.Coins)
            actions.Children.Add(Label($"Noch {ShopCoins(cost - Game.Coins)}", 13, false, true));
        actions.Children.Add(ShopAction(item, revision));
        if (Game.Equipped(item)) actions.Children.Add(Btn("Zum Atelier", () =>
        {
            shopPreview = null;
            Go(Route.Home);
        }, true));
        page.Children.Add(actions);
        return page;
    }
}
