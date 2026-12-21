import SwiftUI
import FederfuchsKit

private extension ShopCategory {
    var storefront: String {
        switch self {
        case .places: "Reisebüro"
        case .outfits: "Hutladen"
        case .furs: "Fellstudio"
        case .machines: "Schreibmaschinen"
        }
    }
}

struct Shop: View {
    @Bindable var desk: Desk

    private var themes: some View {
        HStack(spacing: 4) {
            // SwiftUI can update an outgoing row after a different shop is
            // selected. Each row owns its label, independent of the live shop.
            ForEach(Array(ShopCategory.places.sections.enumerated()), id: \.offset) { i, title in
                let selected = desk.shelf == i
                Button { desk.openStore(.places, shelf: i) } label: {
                    Text(title)
                        .font(Ink.small.bold())
                        .lineLimit(1)
                        .foregroundStyle(selected ? Ink.green : Ink.dim)
                        .frame(maxWidth: .infinity).frame(height: 28)
                        .overlay(alignment: .bottom) {
                            if selected { Capsule().fill(Ink.green).frame(height: 2) }
                        }
                }
                .buttonStyle(SoftButton(quiet: true))
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 20).padding(.top, 4)
    }

    var body: some View {
        if let item = desk.previewItem {
            ShopPreview(desk: desk, item: item)
        } else {
            storefront
        }
    }

    private var storefront: some View {
        let category = desk.category
        let locations = category == .places
        return VStack(alignment: .leading, spacing: 0) {
            Rule()
            HStack(spacing: 8) {
                Text(category.storefront).font(Ink.title)
                Spacer(minLength: 0)
                if locations {
                    let unlocked = Game.places.filter(desk.game.owns).count
                    Label("\(unlocked) von \(Game.places.count)", systemImage: "map.fill")
                        .font(Ink.small).foregroundStyle(Ink.dim)
                        .help("Freigeschaltete Orte").padding(.trailing, 8)
                } else if category.sections.count == 2 {
                    let next = desk.shelf == 0 ? 1 : 0
                    let title = category.sections[next]
                    Button { desk.openStore(category, shelf: next) } label: {
                        HStack(spacing: 4) {
                            if next == 0 { Image(systemName: "chevron.left") }
                            Text(title)
                            if next == 1 { Image(systemName: "chevron.right") }
                        }.font(Ink.small.bold())
                    }
                }
                Money(value: desk.game.coins)
            }
            .padding(.horizontal, 20).frame(height: 52)
            HStack(spacing: 0) {
                ForEach(ShopCategory.allCases) { store in
                    let selected = category == store
                    Button { desk.openStore(store) } label: {
                        Text(store.title)
                            .font(Ink.small.bold())
                            .foregroundStyle(selected ? Ink.onAction : Ink.dim)
                            .frame(maxWidth: .infinity).frame(height: 28)
                            .background(selected ? Ink.action : Color.clear,
                                        in: RoundedRectangle(cornerRadius: Ink.radius))
                    }
                    .buttonStyle(SoftButton(quiet: true))
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .help(store.storefront)
                }
            }
            .padding(.vertical, 4)
            .background(Ink.bar, in: RoundedRectangle(cornerRadius: Ink.radius))
            .padding(.horizontal, 20)
            if locations { themes }
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 8) {
                    ForEach(category.items(in: desk.shelf)) { item in
                        ShopCard(desk: desk, item: item)
                    }
                }
                .padding(.horizontal, 20).padding(.vertical, locations ? 8 : 12)
            }
            .id("\(category.rawValue)-\(desk.shelf)")
        }
    }
}

private struct ShopCard: View {
    let desk: Desk
    let item: ShopItem
    private var game: Game { desk.game }
    @State private var hovered = false
    private var zoom: CGFloat { item.category == .places ? 1 : item.category == .machines ? 1.93 : 1.32 }
    private var anchor: UnitPoint {
        item.category == .machines ? UnitPoint(x: 0.56, y: 0.8) : UnitPoint(x: 0.06, y: 0)
    }

    var body: some View {
        VStack(spacing: 4) {
            Button { desk.preview(item) } label: {
                ItemScene(game: game, item: item)
                    .scaleEffect(zoom, anchor: anchor)
                    .frame(height: item.category == .places ? 88 : item.detail == nil ? 92 : 76)
                    .overlay(alignment: .topTrailing) {
                        if hovered {
                            Image(systemName: "plus.magnifyingglass")
                                .foregroundStyle(Ink.green).padding(4)
                                .background(Ink.paper, in: Circle()).padding(4)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: Ink.radius))
                    .contentShape(Rectangle())
            }
            .onHover { hovered = $0 }
            .buttonStyle(.plain)
            .help("Große Vorschau öffnen")
            .accessibilityLabel("\(item.title) in der Vorschau öffnen")
            Text(item.title).lineLimit(1)
            if let detail = item.detail {
                Text(detail).font(Ink.small).foregroundStyle(Ink.dim)
            }
            ShopAction(desk: desk, item: item)
        }
    }
}

private struct ItemScene: View {
    let game: Game
    let item: ShopItem
    var typing = false

    var body: some View {
        StudioScene(place: item.category == .places ? item.index : game.place,
                    outfit: item.category == .outfits ? item.index : game.outfit,
                    sleeping: false, typing: typing,
                    fur: item.category == .furs ? item.index : game.fur,
                    machine: item.category == .machines ? item.index : game.machine)
    }
}

private struct ShopPreview: View {
    let desk: Desk
    let item: ShopItem
    private var items: [ShopItem] { item.category.items }

    var body: some View {
        VStack(spacing: 0) {
            Rule()
            HStack {
                Button { desk.closePreview() } label: {
                    Label("Zurück", systemImage: "chevron.left")
                }.keyboardShortcut(.cancelAction)
                Spacer()
                Text("Vorschau").font(Ink.heading)
                Spacer()
                Money(value: desk.game.coins).frame(minWidth: 80, alignment: .trailing)
            }
            .padding(.horizontal, 20).frame(height: 52)
            ItemScene(game: desk.game, item: item, typing: true)
                .frame(width: 440, height: 222) // grid: ok exact 2x pixel art preview
            HStack {
                Button { move(-1) } label: {
                    Image(systemName: "chevron.left").frame(width: 16, height: 32)
                }.accessibilityLabel("Vorherige Vorschau")
                VStack(spacing: 4) {
                    Text(item.title).font(Ink.title).lineLimit(1).minimumScaleFactor(0.8)
                    Text(item.detail ?? "\(item.category.title) · \(item.index + 1) von \(items.count)")
                        .font(Ink.small).foregroundStyle(Ink.dim)
                }.frame(maxWidth: .infinity)
                Button { move(1) } label: {
                    Image(systemName: "chevron.right").frame(width: 16, height: 32)
                }.accessibilityLabel("Nächste Vorschau")
            }
            .frame(height: 76).padding(.horizontal, 20)
            HStack(spacing: 8) {
                if let price = item.price, !desk.game.owns(item), price > desk.game.coins {
                    Text("Noch \(price - desk.game.coins) Münzen").font(Ink.small).foregroundStyle(Ink.dim)
                }
                ShopAction(desk: desk, item: item)
                if desk.game.equipped(item) {
                    Button("Zum Atelier") { desk.navigate(.home) }.buttonStyle(SoftButton(primary: true))
                }
            }.frame(height: 48)
            Spacer(minLength: 0)
        }
    }

    private func move(_ direction: Int) {
        let index = (item.index + direction + items.count) % items.count
        desk.preview(items[index])
    }
}

private struct ShopAction: View {
    let desk: Desk
    let item: ShopItem
    private var game: Game { desk.game }

    var body: some View {
        if game.equipped(item) {
            Label("Aktiv", systemImage: "checkmark.circle.fill")
                .frame(height: 28).foregroundStyle(Ink.green)
        } else if game.owns(item) {
            Button("Auswählen") { equip() }.accessibilityLabel("\(item.title) auswählen")
        } else if let price = item.price {
            Button { equip() } label: {
                HStack { Text("Kaufen"); Money(value: price) }
            }
            .disabled(game.coins < price)
            .accessibilityLabel("\(item.title) für \(price) Münzen kaufen")
        } else {
            Label("Briefgeschenk", systemImage: "lock.fill").font(Ink.small)
                .frame(height: 28).foregroundStyle(Ink.dim)
                .help("Wird über die Post im Auftragsmodus freigeschaltet.")
        }
    }

    private func equip() {
        if desk.game.select(item) { desk.flush() }
    }
}
