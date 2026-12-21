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

    func nextPage(showingSecond: Bool) -> String {
        switch self {
        case .places: showingSecond ? "Drinnen" : "Draußen"
        case .outfits: showingSecond ? "Accessoires" : "Neue Hüte"
        case .furs: showingSecond ? "Naturtöne" : "Bunte Farben"
        case .machines: ""
        }
    }
}

struct Shop: View {
    @Bindable var desk: Desk
    private var category: ShopCategory { desk.category }
    private var items: [ShopItem] {
        let all = category.items
        return desk.secondShelf ? Array(all.dropFirst(4)) : Array(all.prefix(4))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rule()
            HStack(spacing: 8) {
                Text(category.storefront).font(Ink.title)
                Spacer(minLength: 0)
                if category.items.count > 4 {
                    Button { desk.secondShelf.toggle() } label: {
                        HStack(spacing: 4) {
                            if desk.secondShelf { Image(systemName: "chevron.left") }
                            Text(category.nextPage(showingSecond: desk.secondShelf))
                            if !desk.secondShelf { Image(systemName: "chevron.right") }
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
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 8) {
                    ForEach(items) { item in
                        ShopCard(desk: desk, item: item)
                    }
                }
                .padding(.horizontal, 20).padding(.vertical, 12)
            }
        }
    }
}

private struct ShopCard: View {
    let desk: Desk
    let item: ShopItem
    private var game: Game { desk.game }
    private var zoom: CGFloat { item.category == .places ? 1 : item.category == .machines ? 1.93 : 1.32 }
    private var anchor: UnitPoint {
        item.category == .machines ? UnitPoint(x: 0.56, y: 0.8) : UnitPoint(x: 0.06, y: 0)
    }

    var body: some View {
        VStack(spacing: 4) {
            StudioScene(place: item.category == .places ? item.index : game.place,
                        outfit: item.category == .outfits ? item.index : game.outfit,
                        sleeping: false, typing: false,
                        fur: item.category == .furs ? item.index : game.fur,
                        machine: item.category == .machines ? item.index : game.machine)
                .scaleEffect(zoom, anchor: anchor)
                .frame(height: item.detail == nil ? 92 : 76)
                .clipShape(RoundedRectangle(cornerRadius: Ink.radius))
                .accessibilityHidden(true)
            Text(item.title).lineLimit(1)
            if let detail = item.detail {
                Text(detail).font(Ink.small).foregroundStyle(Ink.dim)
            }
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
    }

    private func equip() {
        if desk.game.select(item) { desk.flush() }
    }
}
