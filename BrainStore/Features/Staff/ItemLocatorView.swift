import SwiftUI

struct ItemLocatorView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @StateObject private var viewModel: ItemLocatorViewModel

    init() {
        _viewModel = StateObject(wrappedValue: ItemLocatorViewModel(firestoreService: FirestoreService()))
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    LoadingView(message: "Loading products…")
                } else {
                    productList
                }
            }
            .screenBackground()
            .navigationTitle("Item Locator")
            .roleSwitcher()
            .searchable(text: $viewModel.searchQuery, prompt: "Search for a product…")
            .onChange(of: viewModel.searchQuery) { _ in viewModel.search() }
            .task { await viewModel.loadProducts() }
        }
    }

    private var productList: some View {
        List {
            if viewModel.results.isEmpty {
                VStack(spacing: BrainStoreSpacing.medium) {
                    IconBadge(systemName: "magnifyingglass", color: BrainStoreColors.textSecondary, size: 56)
                    Text("No products found")
                        .font(.headline)
                    Text("Try a different search term")
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, BrainStoreSpacing.xLarge)
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            } else {
                ForEach(viewModel.results) { product in
                    productRow(product)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }

    private func productRow(_ product: Product) -> some View {
        HStack(spacing: BrainStoreSpacing.medium) {
            IconBadge(
                systemName: product.category.icon,
                color: BrainStoreColors.categoryColor(product.category),
                size: 44
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(BrainStoreColors.textPrimary)
                    .lineLimit(2)
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.caption)
                        .foregroundColor(AppRole.staff.color)
                    Text(product.locationDescription)
                        .font(.caption.weight(.medium))
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 4) {
                Text(product.formattedPrice)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(BrainStoreColors.primary)
                if product.stockCount == 0 {
                    StatusPill(text: "Out", icon: "xmark.circle.fill", color: BrainStoreColors.error)
                } else if product.stockCount <= product.reorderThreshold {
                    StatusPill(text: "\(product.stockCount) left", icon: "exclamationmark.triangle.fill", color: BrainStoreColors.warning)
                } else {
                    StatusPill(text: "\(product.stockCount) in stock", icon: "checkmark.circle.fill", color: BrainStoreColors.success)
                }
            }
        }
        .brandCard(padding: 12)
        .accessibilityElement(children: .combine)
    }
}
