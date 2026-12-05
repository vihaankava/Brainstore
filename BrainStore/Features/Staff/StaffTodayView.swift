import SwiftUI

extension StockStatus {
    /// Colour used for status pills (always paired with an icon and label).
    var tint: Color {
        switch self {
        case .low:       return BrainStoreColors.error
        case .overstock: return BrainStoreColors.warning
        case .notMoving: return BrainStoreColors.info
        case .damaged:   return BrainStoreColors.error
        case .misplaced: return BrainStoreColors.amber
        }
    }
}

private struct RestockAisleGroup: Identifiable {
    let aisle: String
    let items: [Product]
    var id: String { aisle }
}

/// Staff home: today's restock route and recent floor activity.
struct StaffTodayView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @EnvironmentObject var authService: AuthService

    @State private var products: [Product] = []
    @State private var reports: [StockReport] = []
    @State private var isLoading = false

    private var restock: [Product] {
        products.filter { $0.stockLevel != .healthy }
    }

    private var groups: [RestockAisleGroup] {
        Dictionary(grouping: restock, by: \.aisle)
            .map { RestockAisleGroup(aisle: $0.key, items: $0.value.sorted { $0.bin < $1.bin }) }
            .sorted { (Int($0.aisle) ?? 0) < (Int($1.aisle) ?? 0) }
    }

    private var reportsToday: Int {
        reports.filter { Calendar.current.isDateInToday($0.timestamp) }.count
    }

    private var firstName: String {
        let name = authService.userDisplayName.split(separator: "@").first.map(String.init) ?? "there"
        return name.prefix(1).uppercased() + name.dropFirst()
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 17 { return "Good afternoon" }
        return "Good evening"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: BrainStoreSpacing.sectionSpacing) {
                    HeroBanner(
                        title: "\(greeting), \(firstName)",
                        subtitle: restock.isEmpty
                            ? "Everything is stocked. Nice work."
                            : "\(restock.count) item\(restock.count == 1 ? "" : "s") to restock across \(groups.count) aisle\(groups.count == 1 ? "" : "s").",
                        icon: "checklist",
                        gradient: AppRole.staff.gradient
                    )

                    HStack(spacing: 12) {
                        KPICard(title: "To restock", value: "\(restock.count)", icon: "arrow.triangle.2.circlepath", gradient: BrainStoreColors.customerGradient)
                        KPICard(title: "Reports today", value: "\(reportsToday)", icon: "square.and.pencil", gradient: BrainStoreColors.infoGradient)
                    }

                    restockRoute
                    activityFeed
                }
                .padding(BrainStoreSpacing.medium)
            }
            .refreshable { await load() }
            .screenBackground()
            .navigationTitle("Today")
            .roleSwitcher()
            .navigationBarTitleDisplayMode(.inline)
            .task { await load() }
        }
    }

    // MARK: - Restock route

    private var restockRoute: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.medium) {
            SectionTitle(title: "Restock route", icon: "figure.walk", color: BrainStoreColors.error, badge: restock.count)

            if groups.isEmpty {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(BrainStoreColors.success)
                    Text("No items below their reorder level.")
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            } else {
                Text("Walk order: " + groups.map { "Aisle \($0.aisle)" }.joined(separator: " → "))
                    .font(.footnote.weight(.medium))
                    .foregroundColor(BrainStoreColors.textSecondary)

                ForEach(Array(groups.enumerated()), id: \.element.id) { index, group in
                    VStack(alignment: .leading, spacing: 8) {
                        aisleHeader(step: index + 1, aisle: group.aisle)
                        ForEach(group.items) { product in
                            restockRow(product)
                        }
                    }
                }
            }
        }
        .brandCard()
    }

    private func aisleHeader(step: Int, aisle: String) -> some View {
        let info = StoreLayout.aisle(for: aisle)
        return HStack(spacing: 8) {
            Text("\(step)")
                .font(.caption.weight(.bold))
                .foregroundColor(.white)
                .frame(width: 24, height: 24)
                .background(AppRole.staff.color)
                .clipShape(Circle())
                .accessibilityHidden(true)
            Image(systemName: info?.icon ?? "square.grid.2x2.fill")
                .foregroundColor(info?.color ?? BrainStoreColors.primary)
            Text("Aisle \(aisle) · \(info?.category ?? "Products")")
                .font(.subheadline.weight(.semibold))
        }
        .padding(.top, 4)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func restockRow(_ product: Product) -> some View {
        let level = product.stockLevel
        let needed = max(product.reorderThreshold * 2 - product.stockCount, 1)

        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Text("Bin \(product.bin)")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(BrainStoreColors.primary)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                Text(product.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(BrainStoreColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
            }

            StockBar(stock: product.stockCount, threshold: product.reorderThreshold, color: level.color)

            HStack {
                StatusPill(text: "\(product.stockCount) left", icon: level.icon, color: level.color)
                Spacer()
                Text("Bring about \(needed) more")
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.textSecondary)
            }
        }
        .padding(12)
        .background(level.color.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    // MARK: - Activity feed

    private var activityFeed: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.medium) {
            SectionTitle(title: "Recent activity", icon: "clock.fill", color: BrainStoreColors.info)

            if reports.isEmpty {
                Text("No stock reports yet. Scan a bin to file the first one.")
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.textSecondary)
            } else {
                ForEach(Array(reports.prefix(8).enumerated()), id: \.element.id) { index, report in
                    HStack(alignment: .top, spacing: 12) {
                        IconBadge(systemName: report.status.icon, color: report.status.tint, size: 36)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(productName(for: report))
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(BrainStoreColors.textPrimary)
                            Text("\(report.status.displayName) · \(report.reportedBy)")
                                .font(.caption)
                                .foregroundColor(BrainStoreColors.textSecondary)
                        }
                        Spacer(minLength: 4)
                        Text(report.timestamp.formatted(.relative(presentation: .named)))
                            .font(.caption2)
                            .foregroundColor(BrainStoreColors.textSecondary)
                    }
                    .accessibilityElement(children: .combine)

                    if index < min(reports.count, 8) - 1 { Divider() }
                }
            }
        }
        .brandCard()
    }

    private func productName(for report: StockReport) -> String {
        products.first { $0.id == report.productId }?.name ?? "Unknown item"
    }

    private func load() async {
        isLoading = true
        products = (try? await firestoreService.fetchProducts()) ?? products
        reports = (try? await firestoreService.fetchRecentStockReports(limit: 20)) ?? reports
        isLoading = false
    }
}
