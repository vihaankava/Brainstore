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
                    LoadingView(message: "Loading products...")
                } else {
                    productList
                }
            }
            .navigationTitle("Item Locator")
            .searchable(text: $viewModel.searchQuery, prompt: "Search for a product...")
            .onChange(of: viewModel.searchQuery) { _ in viewModel.search() }
            .task { await viewModel.loadProducts() }
        }
    }

    private var productList: some View {
        List {
            if viewModel.results.isEmpty {
                VStack(spacing: BrainStoreSpacing.medium) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 48))
                        .foregroundColor(BrainStoreColors.textSecondary)
                    Text("No products found")
                        .font(.headline)
                    Text("Try a different search term")
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, BrainStoreSpacing.xLarge)
                .listRowSeparator(.hidden)
            } else {
                ForEach(viewModel.results) { product in
                    productRow(product)
                }
            }
        }
        .listStyle(.plain)
    }

    private func productRow(_ product: Product) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.headline)
                    .lineLimit(2)
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle")
                        .foregroundColor(BrainStoreColors.textSecondary)
                    Text(product.locationDescription)
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(product.formattedPrice)
                    .font(.headline)
                    .foregroundColor(BrainStoreColors.primary)
                HStack(spacing: 4) {
                    Circle()
                        .fill(BrainStoreColors.stockColor(stockCount: product.stockCount, threshold: product.reorderThreshold))
                        .frame(width: 8, height: 8)
                    Text("\(product.stockCount)")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
