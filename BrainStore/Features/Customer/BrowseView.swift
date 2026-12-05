import SwiftUI

/// Customer catalog: search, filter by category and add items to the shopping list.
struct BrowseView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @EnvironmentObject var listStore: ShoppingListStore

    @State private var products: [Product] = []
    @State private var query = ""
    @State private var category: ProductCategory?
    @State private var isLoading = false

    private let columns = [GridItem(.adaptive(minimum: 165), spacing: 12)]

    private var filtered: [Product] {
        products
            .filter { ($0.category == category || category == nil)
                && (query.isEmpty || $0.name.localizedCaseInsensitiveContains(query)) }
            .sorted { $0.name < $1.name }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: BrainStoreSpacing.medium) {
                    categoryChips

                    if isLoading && products.isEmpty {
                        ProgressView("Loading products…")
                            .padding(.top, 40)
                    } else if filtered.isEmpty {
                        VStack(spacing: 8) {
                            IconBadge(systemName: "magnifyingglass", color: BrainStoreColors.textSecondary, size: 56)
                            Text("No products found").font(.headline)
                            Text("Try another category or search term.")
                                .font(.subheadline)
                                .foregroundColor(BrainStoreColors.textSecondary)
                        }
                        .padding(.top, 40)
                    } else {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(filtered) { product in
                                tile(product)
                            }
                        }
                    }
                }
                .padding(BrainStoreSpacing.medium)
            }
            .screenBackground()
            .navigationTitle("Browse")
            .roleSwitcher()
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "Search products…")
            .task {
                guard products.isEmpty else { return }
                isLoading = true
                products = (try? await firestoreService.fetchProducts()) ?? []
                isLoading = false
            }
        }
    }

    // MARK: - Category chips

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(title: "All", icon: "square.grid.2x2.fill", color: BrainStoreColors.primary, isOn: category == nil) {
                    category = nil
                }
                ForEach(ProductCategory.allCases, id: \.self) { cat in
                    chip(
                        title: cat.displayName,
                        icon: cat.icon,
                        color: BrainStoreColors.categoryColor(cat),
                        isOn: category == cat
                    ) {
                        category = (category == cat) ? nil : cat
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }

    private func chip(title: String, icon: String, color: Color, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                    .foregroundColor(isOn ? .white : color)
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundColor(isOn ? .white : BrainStoreColors.textPrimary)
            .padding(.horizontal, 14)
            .frame(minHeight: BrainStoreSpacing.minTapTarget)
            .background(isOn ? BrainStoreColors.primary : BrainStoreColors.cardBackground)
            .clipShape(Capsule())
            .overlay(Capsule().stroke(isOn ? Color.clear : BrainStoreColors.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    // MARK: - Product tile

    private func tile(_ product: Product) -> some View {
        let level = product.stockLevel
        let color = BrainStoreColors.categoryColor(product.category)

        return VStack(alignment: .leading, spacing: 8) {
            IconBadge(systemName: product.category.icon, color: color, size: 40)

            Text(product.name)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(BrainStoreColors.textPrimary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, minHeight: 56, alignment: .topLeading)

            HStack(spacing: 4) {
                Image(systemName: "mappin.circle.fill")
                    .font(.caption)
                    .foregroundColor(AppRole.customer.color)
                Text(product.locationDescription)
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.textSecondary)
            }

            StatusPill(text: level.label, icon: level.icon, color: level.color)

            HStack {
                Text(product.formattedPrice)
                    .font(.headline)
                    .foregroundColor(BrainStoreColors.primary)
                Spacer(minLength: 4)
                addControl(product)
            }
        }
        .brandCard(tint: color, padding: 12)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private func addControl(_ product: Product) -> some View {
        let qty = listStore.quantity(of: product)

        if product.stockCount == 0 {
            EmptyView()
        } else if qty == 0 {
            Button {
                listStore.add(product)
            } label: {
                Image(systemName: "plus")
                    .font(.body.weight(.bold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(AppRole.customer.color)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Add \(product.name) to my list")
        } else {
            HStack(spacing: 2) {
                Button {
                    if let id = product.id { listStore.setQuantity(id: id, to: qty - 1) }
                } label: {
                    Image(systemName: "minus")
                        .font(.footnote.weight(.bold))
                        .frame(width: 32, height: 44)
                }
                .accessibilityLabel("Remove one \(product.name)")

                Text("\(qty)")
                    .font(.subheadline.weight(.bold))
                    .frame(minWidth: 18)
                    .accessibilityLabel("\(qty) in list")

                Button {
                    listStore.add(product)
                } label: {
                    Image(systemName: "plus")
                        .font(.footnote.weight(.bold))
                        .frame(width: 32, height: 44)
                }
                .accessibilityLabel("Add one more \(product.name)")
            }
            .foregroundColor(AppRole.customer.color)
            .padding(.horizontal, 4)
            .background(AppRole.customer.color.opacity(0.12))
            .clipShape(Capsule())
        }
    }
}
