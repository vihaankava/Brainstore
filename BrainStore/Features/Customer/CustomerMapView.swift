import SwiftUI

/// Customer-facing store map: tap an aisle to see what is on its shelves.
struct CustomerMapView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @State private var products: [Product] = []
    @State private var selectedAisle: String?
    @State private var isLoading = false

    private var aisleProducts: [Product] {
        guard let aisle = selectedAisle else { return [] }
        return products.filter { $0.aisle == aisle }.sorted { $0.bin < $1.bin }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: BrainStoreSpacing.sectionSpacing) {
                    HeroBanner(
                        title: "Find anything fast",
                        subtitle: "Tap an aisle to see what is on its shelves. The entrance is at the bottom.",
                        icon: "map.fill",
                        gradient: AppRole.customer.gradient
                    )

                    StoreMapView(
                        highlightedAisles: selectedAisle.map { [$0] } ?? [],
                        routeOrder: [],
                        onAisleTap: { aisle in
                            withAnimation(.spring(response: 0.3)) {
                                selectedAisle = (selectedAisle == aisle) ? nil : aisle
                            }
                        }
                    )
                    .brandCard()

                    if let aisle = selectedAisle {
                        aisleCard(aisle)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }

                    if isLoading {
                        ProgressView("Loading store…")
                    }
                }
                .padding(BrainStoreSpacing.medium)
            }
            .screenBackground()
            .navigationTitle("Store Map")
            .roleSwitcher()
            .navigationBarTitleDisplayMode(.inline)
            .task {
                guard products.isEmpty else { return }
                isLoading = true
                products = (try? await firestoreService.fetchProducts()) ?? []
                isLoading = false
            }
        }
    }

    // MARK: - Aisle card

    private func aisleCard(_ aisle: String) -> some View {
        let info = StoreLayout.aisle(for: aisle)

        return VStack(alignment: .leading, spacing: BrainStoreSpacing.medium) {
            SectionTitle(
                title: "Aisle \(aisle) · \(info?.category ?? "Products")",
                icon: info?.icon ?? "square.grid.2x2.fill",
                color: AppRole.customer.color
            )

            if aisleProducts.isEmpty {
                Text("Nothing is shelved in this aisle yet.")
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.textSecondary)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(aisleProducts.enumerated()), id: \.element.id) { index, product in
                        productRow(product)
                        if index < aisleProducts.count - 1 {
                            Divider()
                        }
                    }
                }
            }
        }
        .brandCard(tint: AppRole.customer.color)
    }

    private func productRow(_ product: Product) -> some View {
        HStack(spacing: BrainStoreSpacing.medium) {
            Text("Bin \(product.bin)")
                .font(.caption.weight(.bold))
                .foregroundColor(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(BrainStoreColors.primary)
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(BrainStoreColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                availabilityPill(product)
            }

            Spacer(minLength: 4)

            Text(product.formattedPrice)
                .font(.subheadline.weight(.bold))
                .foregroundColor(BrainStoreColors.primary)
        }
        .padding(.vertical, 10)
        .frame(minHeight: BrainStoreSpacing.minTapTarget)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func availabilityPill(_ product: Product) -> some View {
        if product.stockCount == 0 {
            StatusPill(text: "Out of stock", icon: "xmark.circle.fill", color: BrainStoreColors.error)
        } else if product.stockCount <= product.reorderThreshold {
            StatusPill(text: "Low stock", icon: "exclamationmark.triangle.fill", color: BrainStoreColors.warning)
        } else {
            StatusPill(text: "In stock", icon: "checkmark.circle.fill", color: BrainStoreColors.success)
        }
    }
}
