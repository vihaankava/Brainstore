import SwiftUI

struct StoreMapStaffView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @State private var products: [Product] = []
    @State private var selectedAisle: String? = nil
    @State private var isLoading = false
    @State private var searchQuery = ""

    // Products in the selected aisle
    private var aisleProducts: [Product] {
        guard let aisle = selectedAisle else { return [] }
        let inAisle = products.filter { $0.aisle == aisle }
        if searchQuery.isEmpty { return inAisle }
        return inAisle.filter { $0.name.localizedCaseInsensitiveContains(searchQuery) }
    }

    // All aisles that have products
    private var occupiedAisles: [String] {
        Array(Set(products.map(\.aisle)))
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    LoadingView(message: "Loading store map...")
                } else {
                    scrollContent
                }
            }
            .navigationTitle("Store Map")
            .screenBackground()
            .roleSwitcher()
            .navigationBarTitleDisplayMode(.inline)
            .task {
                isLoading = true
                products = (try? await firestoreService.fetchProducts()) ?? []
                isLoading = false
            }
        }
    }

    // MARK: - Main Scroll Content

    private var scrollContent: some View {
        ScrollView {
            VStack(spacing: BrainStoreSpacing.large) {

                // Store map — tap an aisle to see its products
                VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
                    Text("Tap an aisle to see its products")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                        .padding(.horizontal)

                    StoreMapView(
                        highlightedAisles: selectedAisle.map { [$0] } ?? [],
                        routeOrder: [],
                        onAisleTap: { aisle in
                            withAnimation(.spring(response: 0.3)) {
                                selectedAisle = selectedAisle == aisle ? nil : aisle
                            }
                        }
                    )
                    .padding(.horizontal)
                }

                // Aisle detail panel
                if let aisle = selectedAisle {
                    aisleDetailPanel(aisle: aisle)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                // All products list when no aisle selected
                if selectedAisle == nil {
                    allProductsSection
                }
            }
            .padding(.vertical)
        }
    }

    // MARK: - Aisle Detail Panel

    private func aisleDetailPanel(aisle: String) -> some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.medium) {

            // Header
            HStack {
                if let info = StoreLayout.aisle(for: aisle) {
                    Image(systemName: info.icon)
                        .foregroundColor(info.color)
                    Text("Aisle \(aisle) — \(info.category)")
                        .font(.headline)
                } else {
                    Text("Aisle \(aisle)")
                        .font(.headline)
                }
                Spacer()
                Button {
                    withAnimation { selectedAisle = nil }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }
            .padding(.horizontal)

            // Products in this aisle
            if aisleProducts.isEmpty {
                Text("No products in this aisle")
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                ForEach(aisleProducts.sorted(by: { $0.bin < $1.bin })) { product in
                    staffProductRow(product)
                }
            }
        }
        .padding(.vertical, BrainStoreSpacing.medium)
        .background(BrainStoreColors.secondaryBackground)
        .cornerRadius(BrainStoreSpacing.cornerRadius)
        .padding(.horizontal)
    }

    // MARK: - Staff Product Row

    private func staffProductRow(_ product: Product) -> some View {
        HStack(spacing: BrainStoreSpacing.medium) {
            // Bin badge
            Text("Bin \(product.bin)")
                .font(.caption.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(BrainStoreColors.primary)
                .cornerRadius(6)
                .frame(width: 56)

            VStack(alignment: .leading, spacing: 2) {
                Text(product.name)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(2)
                Text(product.formattedPrice)
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.primary)
            }

            Spacer()

            // Stock indicator
            VStack(alignment: .trailing, spacing: 2) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(BrainStoreColors.stockColor(
                            stockCount: product.stockCount,
                            threshold: product.reorderThreshold
                        ))
                        .frame(width: 8, height: 8)
                    Text("\(product.stockCount)")
                        .font(.caption.bold())
                        .foregroundColor(BrainStoreColors.stockColor(
                            stockCount: product.stockCount,
                            threshold: product.reorderThreshold
                        ))
                }
                Text("in stock")
                    .font(.system(size: 9))
                    .foregroundColor(BrainStoreColors.textSecondary)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 6)
    }

    // MARK: - All Products Section

    private var allProductsSection: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
            HStack {
                Text("All Products")
                    .font(.headline)
                    .padding(.horizontal)
                Spacer()
                Text("\(products.count) items")
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.textSecondary)
                    .padding(.horizontal)
            }

            // Group by aisle
            ForEach(occupiedAisles.sorted(by: { (Int($0) ?? 0) < (Int($1) ?? 0) }), id: \.self) { aisle in
                aisleSummaryRow(aisle: aisle)
            }
        }
    }

    private func aisleSummaryRow(aisle: String) -> some View {
        let aisleProducts = products.filter { $0.aisle == aisle }
        let info = StoreLayout.aisle(for: aisle)
        let lowStockCount = aisleProducts.filter { $0.stockCount <= $0.reorderThreshold }.count

        return Button {
            withAnimation(.spring(response: 0.3)) {
                selectedAisle = aisle
            }
        } label: {
            HStack(spacing: BrainStoreSpacing.medium) {
                Image(systemName: info?.icon ?? "square")
                    .foregroundColor(info?.color ?? .gray)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Aisle \(aisle) — \(info?.category ?? "Products")")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(BrainStoreColors.textPrimary)
                    Text("\(aisleProducts.count) products")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }

                Spacer()

                if lowStockCount > 0 {
                    Text("\(lowStockCount) low")
                        .font(.caption.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.orange)
                        .cornerRadius(8)
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.textSecondary)
            }
            .padding(.horizontal)
            .padding(.vertical, BrainStoreSpacing.small)
            .background(BrainStoreColors.secondaryBackground)
            .cornerRadius(BrainStoreSpacing.cornerRadius)
            .padding(.horizontal)
        }
        .buttonStyle(.plain)
    }
}
