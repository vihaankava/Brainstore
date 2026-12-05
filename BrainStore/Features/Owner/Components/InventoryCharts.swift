import SwiftUI
import Charts

// MARK: - Health score card

struct InventoryHealthCard: View {
    let stats: InventoryStats

    var body: some View {
        HStack(spacing: BrainStoreSpacing.large) {
            HealthRing(score: stats.healthScore, color: stats.healthColor)

            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Stock health")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(BrainStoreColors.textSecondary)
                    Text(stats.healthLabel)
                        .font(.title3.bold())
                        .foregroundColor(stats.healthColor)
                }

                legendRow(color: BrainStoreColors.success, label: "Healthy", count: stats.healthyCount)
                legendRow(color: BrainStoreColors.warning, label: "Low", count: stats.lowCount)
                legendRow(color: BrainStoreColors.error, label: "Out", count: stats.outCount)
            }
            Spacer(minLength: 0)
        }
        .brandCard(tint: stats.healthColor)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Stock health \(stats.healthScore) out of 100, \(stats.healthLabel). \(stats.healthyCount) healthy, \(stats.lowCount) low, \(stats.outCount) out of stock.")
    }

    private func legendRow(color: Color, label: String, count: Int) -> some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text(label)
                .font(.subheadline)
                .foregroundColor(BrainStoreColors.textSecondary)
            Spacer(minLength: 8)
            Text("\(count)")
                .font(.subheadline.weight(.bold))
                .foregroundColor(BrainStoreColors.textPrimary)
        }
    }
}

struct HealthRing: View {
    let score: Int
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.15), lineWidth: 14)
            Circle()
                .trim(from: 0, to: CGFloat(score) / 100)
                .stroke(color, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeOut(duration: 0.8), value: score)
            VStack(spacing: 0) {
                Text("\(score)")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(BrainStoreColors.textPrimary)
                Text("of 100")
                    .font(.caption2)
                    .foregroundColor(BrainStoreColors.textSecondary)
            }
        }
        .frame(width: 112, height: 112)
    }
}

// MARK: - KPI grid

struct KPICard: View {
    let title: String
    let value: String
    let icon: String
    let gradient: LinearGradient

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                ZStack {
                    Circle().fill(Color.white.opacity(0.2)).frame(width: 34, height: 34)
                    Image(systemName: icon).font(.system(size: 16, weight: .semibold))
                }
                Spacer()
            }
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(title)
                .font(.footnote.weight(.medium))
                .opacity(0.92)
        }
        .foregroundColor(.white)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(gradient)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.black.opacity(0.12), radius: 8, y: 3)
        .accessibilityElement(children: .combine)
    }
}

struct KPIGrid: View {
    let stats: InventoryStats

    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            KPICard(
                title: "Inventory value",
                value: stats.totalValue.formatted(.currency(code: "USD").precision(.fractionLength(0))),
                icon: "dollarsign.circle.fill",
                gradient: BrainStoreColors.ownerGradient
            )
            KPICard(
                title: "Products · \(stats.totalUnits) units",
                value: "\(stats.skuCount)",
                icon: "shippingbox.fill",
                gradient: BrainStoreColors.staffGradient
            )
            KPICard(
                title: "Low stock",
                value: "\(stats.lowCount)",
                icon: "exclamationmark.triangle.fill",
                gradient: BrainStoreColors.customerGradient
            )
            KPICard(
                title: "Out of stock",
                value: "\(stats.outCount)",
                icon: "xmark.octagon.fill",
                gradient: BrainStoreColors.errorGradient
            )
        }
    }
}

// MARK: - Charts

private struct HealthBar: Identifiable {
    let id = UUID()
    let category: String
    let status: String
    let count: Int
}

struct InventoryChartsCard: View {
    let stats: InventoryStats

    private var healthBars: [HealthBar] {
        stats.byCategory.flatMap { stat in
            [
                HealthBar(category: stat.category.displayName, status: "Healthy", count: stat.healthy),
                HealthBar(category: stat.category.displayName, status: "Low", count: stat.low),
                HealthBar(category: stat.category.displayName, status: "Out", count: stat.out)
            ]
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.sectionSpacing) {

            // Stock health by category (stacked)
            VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
                SectionTitle(title: "Stock health by category", icon: "chart.bar.fill", color: BrainStoreColors.info)

                Chart(healthBars) { bar in
                    BarMark(
                        x: .value("Products", bar.count),
                        y: .value("Category", bar.category)
                    )
                    .foregroundStyle(by: .value("Status", bar.status))
                    .cornerRadius(4)
                }
                .chartForegroundStyleScale([
                    "Healthy": BrainStoreColors.success,
                    "Low": BrainStoreColors.warning,
                    "Out": BrainStoreColors.error
                ])
                .chartLegend(position: .bottom, alignment: .leading)
                .frame(height: CGFloat(max(stats.byCategory.count, 1)) * 34 + 56)
            }

            Divider()

            // Inventory value by category
            VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
                SectionTitle(title: "Inventory value by category", icon: "dollarsign.circle.fill", color: BrainStoreColors.roleOwner)

                Chart(stats.byCategory) { stat in
                    BarMark(
                        x: .value("Value", stat.value),
                        y: .value("Category", stat.category.displayName)
                    )
                    .foregroundStyle(BrainStoreColors.categoryColor(stat.category))
                    .cornerRadius(4)
                    .annotation(position: .trailing, alignment: .leading) {
                        Text(stat.value.formatted(.currency(code: "USD").precision(.fractionLength(0))))
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(BrainStoreColors.textSecondary)
                    }
                }
                .chartXAxis(.hidden)
                .frame(height: CGFloat(max(stats.byCategory.count, 1)) * 34 + 8)
            }
        }
        .brandCard()
    }
}
