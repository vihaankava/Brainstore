import Foundation

struct ListItem: Identifiable, Codable, Hashable {
    let id: String            // product id
    var name: String
    var price: Double
    var aisle: String
    var bin: String
    var category: ProductCategory
    var quantity: Int
    var isChecked: Bool
}

/// The customer's shopping list. Saved on the device so it survives app restarts.
final class ShoppingListStore: ObservableObject {
    @Published private(set) var items: [ListItem] = [] {
        didSet { save() }
    }

    private let storageKey = "brainstore.shoppingList.v1"

    init() { load() }

    // MARK: - Derived values

    var itemCount: Int { items.reduce(0) { $0 + $1.quantity } }
    var total: Double { items.reduce(0) { $0 + $1.price * Double($1.quantity) } }
    var pendingCount: Int { items.filter { !$0.isChecked }.count }
    var aisleCount: Int { Set(items.map(\.aisle)).count }

    func quantity(of product: Product) -> Int {
        guard let id = product.id else { return 0 }
        return items.first(where: { $0.id == id })?.quantity ?? 0
    }

    // MARK: - Changes

    func add(_ product: Product) {
        guard let id = product.id else { return }
        if let index = items.firstIndex(where: { $0.id == id }) {
            items[index].quantity += 1
        } else {
            items.append(ListItem(
                id: id,
                name: product.name,
                price: product.price,
                aisle: product.aisle,
                bin: product.bin,
                category: product.category,
                quantity: 1,
                isChecked: false
            ))
        }
    }

    func setQuantity(id: String, to quantity: Int) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        if quantity <= 0 {
            items.remove(at: index)
        } else {
            items[index].quantity = quantity
        }
    }

    func toggleChecked(id: String) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        items[index].isChecked.toggle()
    }

    func remove(id: String) {
        items.removeAll { $0.id == id }
    }

    func clearChecked() { items.removeAll { $0.isChecked } }
    func clearAll() { items.removeAll() }

    // MARK: - Route

    /// One stop per aisle, in walking order. Checked items are skipped.
    func buildRouteStops() -> [RouteStop] {
        let pending = items.filter { !$0.isChecked }
        let grouped = Dictionary(grouping: pending, by: \.aisle)
        let order = StoreLayout.optimizedRoute(for: Array(grouped.keys))
        return order.enumerated().compactMap { index, aisle in
            guard let group = grouped[aisle] else { return nil }
            let routeItems = group.map { RouteItem(name: $0.name, price: $0.price, quantity: $0.quantity) }
            return RouteStop(stepNumber: index + 1, aisle: aisle, bin: group.first?.bin ?? "A", items: routeItems)
        }
    }

    // MARK: - Persistence

    private func save() {
        guard let data = try? JSONEncoder().encode(items) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode([ListItem].self, from: data) else { return }
        items = saved
    }
}
