import SwiftUI

enum InventoryFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case low = "Low"
    case out = "Out"
    case healthy = "Healthy"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .all:     return "square.grid.2x2.fill"
        case .low:     return "exclamationmark.triangle.fill"
        case .out:     return "xmark.circle.fill"
        case .healthy: return "checkmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .all:     return BrainStoreColors.primary
        case .low:     return BrainStoreColors.warning
        case .out:     return BrainStoreColors.error
        case .healthy: return BrainStoreColors.success
        }
    }

    func matches(_ product: Product) -> Bool {
        switch self {
        case .all:     return true
        case .low:     return product.stockLevel == .low
        case .out:     return product.stockLevel == .out
        case .healthy: return product.stockLevel == .healthy
        }
    }
}

enum InventorySort: String, CaseIterable, Identifiable {
    case lowestStock = "Lowest stock first"
    case highestValue = "Highest value first"
    case name = "Name A to Z"
    case aisle = "Aisle order"

    var id: String { rawValue }
}

struct InventoryView: View {
    @EnvironmentObject var firestoreService: FirestoreService

    @State private var products: [Product] = []
    @State private var filter: InventoryFilter = .all
    @State private var sort: InventorySort = .lowestStock
    @State private var query = ""
    @State private var selected: Product?
    @State private var isLoading = false

    private var stats: InventoryStats { InventoryStats(products: products) }

    private var visible: [Product] {
        let base = products.filter { filter.matches($0) && (query.isEmpty || $0.name.localizedCaseInsensitiveContains(query)) }
        switch sort {
        case .lowestStock:
            return base.sorted { ($0.stockCount - $0.reorderThreshold) < ($1.stockCount - $1.reorderThreshold) }
        case .highestValue:
            return base.sorted { $0.stockValue > $1.stockValue }
        case .name:
            return base.sorted { $0.name < $1.name }
        case .aisle:
            return base.sorted {
                let a = Int($0.aisle) ?? 0, b = Int($1.aisle) ?? 0
                return a == b ? $0.bin < $1.bin : a < b
            }
        }
    }

    private func count(for filter: InventoryFilter) -> Int {
        products.filter { filter.matches($0) }.count
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterBar

                if isLoading && products.isEmpty {
                    LoadingView(message: "Loading inventory…")
                } else if visible.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            summaryLine
                            ForEach(visible) { product in
                                Button { selected = product } label: {
                                    row(product)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(BrainStoreSpacing.medium)
                    }
                    .refreshable { await load() }
                }
            }
            .screenBackground()
            .navigationTitle("Inventory")
            .roleSwitcher()
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "Search inventory…")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort by", selection: $sort) {
                            ForEach(InventorySort.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        Image(systemName: "arrow.up.arrow.down.circle")
                    }
                    .accessibilityLabel("Sort inventory")
                }
            }
            .sheet(item: $selected) { product in
                InventoryDetailSheet(product: product) {
                    Task { await load() }
                }
            }
            .task { await load() }
        }
    }

    // MARK: - Pieces

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(InventoryFilter.allCases) { option in
                    let isOn = filter == option
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { filter = option }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: option.icon)
                                .font(.caption.weight(.bold))
                                .foregroundColor(isOn ? .white : option.color)
                            Text(option.rawValue)
                                .font(.subheadline.weight(.semibold))
                            Text("\(count(for: option))")
                                .font(.caption.weight(.bold))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(isOn ? Color.white.opacity(0.25) : option.color.opacity(0.15))
                                .clipShape(Capsule())
                        }
                        .foregroundColor(isOn ? .white : BrainStoreColors.textPrimary)
                        .padding(.horizontal, 14)
                        .frame(minHeight: BrainStoreSpacing.minTapTarget)
                        .background(isOn ? option.color : BrainStoreColors.cardBackground)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(isOn ? Color.clear : BrainStoreColors.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                }
            }
            .padding(.horizontal, BrainStoreSpacing.medium)
            .padding(.vertical, 8)
        }
    }

    private var summaryLine: some View {
        HStack {
            Text("\(visible.count) product\(visible.count == 1 ? "" : "s")")
                .font(.footnote.weight(.semibold))
                .foregroundColor(BrainStoreColors.textSecondary)
            Spacer()
            Text(sort.rawValue)
                .font(.footnote)
                .foregroundColor(BrainStoreColors.textSecondary)
        }
        .padding(.horizontal, 4)
    }

    private var emptyState: some View {
        VStack(spacing: BrainStoreSpacing.medium) {
            Spacer()
            IconBadge(systemName: "tray.fill", color: BrainStoreColors.textSecondary, size: 64)
            Text("Nothing matches")
                .font(.headline)
            Text("Try another filter or search term.")
                .font(.subheadline)
                .foregroundColor(BrainStoreColors.textSecondary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private func row(_ product: Product) -> some View {
        let level = product.stockLevel

        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: BrainStoreSpacing.medium) {
                IconBadge(
                    systemName: product.category.icon,
                    color: BrainStoreColors.categoryColor(product.category),
                    size: 44
                )

                VStack(alignment: .leading, spacing: 3) {
                    Text(product.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(BrainStoreColors.textPrimary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    Text("\(product.locationDescription) · \(product.formattedPrice)")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }

                Spacer(minLength: 4)

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(product.stockCount)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundColor(level.color)
                    Text("reorder at \(product.reorderThreshold)")
                        .font(.caption2)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }

            StockBar(stock: product.stockCount, threshold: product.reorderThreshold, color: level.color)

            HStack {
                StatusPill(text: level.label, icon: level.icon, color: level.color)
                Spacer()
                Text("Value \(product.stockValue.formatted(.currency(code: "USD").precision(.fractionLength(0))))")
                    .font(.caption.weight(.medium))
                    .foregroundColor(BrainStoreColors.textSecondary)
            }
        }
        .brandCard(tint: level == .healthy ? nil : level.color, padding: 14)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens stock adjustment")
    }

    private func load() async {
        isLoading = true
        products = (try? await firestoreService.fetchProducts()) ?? products
        isLoading = false
    }
}

// MARK: - Detail / adjust sheet

struct InventoryDetailSheet: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @Environment(\.dismiss) private var dismiss

    let product: Product
    var onSaved: () -> Void

    @State private var stock: Int
    @State private var threshold: Int
    @State private var isSaving = false
    @State private var errorMessage: String?

    init(product: Product, onSaved: @escaping () -> Void) {
        self.product = product
        self.onSaved = onSaved
        _stock = State(initialValue: product.stockCount)
        _threshold = State(initialValue: product.reorderThreshold)
    }

    private var hasChanges: Bool {
        stock != product.stockCount || threshold != product.reorderThreshold
    }

    private var previewLevel: StockLevel {
        if stock <= 0 { return .out }
        if stock <= threshold { return .low }
        return .healthy
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: BrainStoreSpacing.sectionSpacing) {
                    header
                    stockCard
                    thresholdCard

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(BrainStoreColors.error)
                    }
                }
                .padding(BrainStoreSpacing.medium)
            }
            .screenBackground()
            .navigationTitle("Adjust Stock")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await save() }
                    } label: {
                        if isSaving { ProgressView() } else { Text("Save").fontWeight(.semibold) }
                    }
                    .disabled(!hasChanges || isSaving)
                }
            }
        }
        .presentationDetents([.large])
    }

    private var header: some View {
        HStack(spacing: BrainStoreSpacing.medium) {
            IconBadge(
                systemName: product.category.icon,
                color: BrainStoreColors.categoryColor(product.category),
                size: 52
            )
            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(product.locationDescription) · \(product.formattedPrice)")
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.textSecondary)
            }
            Spacer()
        }
        .brandCard()
    }

    private var stockCard: some View {
        VStack(spacing: BrainStoreSpacing.medium) {
            SectionTitle(title: "Units on hand", icon: "shippingbox.fill", color: AppRole.owner.color)

            Text("\(stock)")
                .font(.system(size: 56, weight: .bold, design: .rounded))
                .foregroundColor(previewLevel.color)
                .contentTransition(.numericText())
                .accessibilityLabel("\(stock) units")

            StockBar(stock: stock, threshold: threshold, color: previewLevel.color)
            StatusPill(text: previewLevel.label, icon: previewLevel.icon, color: previewLevel.color)

            HStack(spacing: 10) {
                adjustButton("-10", delta: -10)
                adjustButton("-1", delta: -1)
                adjustButton("+1", delta: 1)
                adjustButton("+10", delta: 10)
            }

            Text("Use +10 when a shipment arrives. Saving above the reorder level closes the open alert.")
                .font(.caption)
                .foregroundColor(BrainStoreColors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .brandCard()
    }

    private func adjustButton(_ title: String, delta: Int) -> some View {
        Button {
            withAnimation { stock = max(0, stock + delta) }
        } label: {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(delta > 0 ? AppRole.owner.color.opacity(0.14) : BrainStoreColors.error.opacity(0.12))
                .foregroundColor(delta > 0 ? AppRole.owner.color : BrainStoreColors.error)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .accessibilityLabel(delta > 0 ? "Add \(delta)" : "Remove \(-delta)")
    }

    private var thresholdCard: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
            SectionTitle(title: "Reorder level", icon: "slider.horizontal.3", color: BrainStoreColors.info)
            Stepper(value: $threshold, in: 0...500) {
                Text("Alert when stock is **\(threshold)** or fewer")
                    .font(.subheadline)
            }
            .frame(minHeight: BrainStoreSpacing.minTapTarget)
        }
        .brandCard()
    }

    private func save() async {
        guard let id = product.id else { return }
        isSaving = true
        errorMessage = nil
        do {
            if threshold != product.reorderThreshold {
                try await firestoreService.updateProductThreshold(productId: id, threshold: threshold)
            }
            if stock != product.stockCount {
                try await firestoreService.updateProductStock(productId: id, stock: stock)
            }
            if stock > threshold {
                try await firestoreService.resolveOpenAlerts(forProduct: id)
            }
            onSaved()
            dismiss()
        } catch {
            errorMessage = "Could not save: \(error.localizedDescription)"
        }
        isSaving = false
    }
}
