import SwiftUI

struct AlertRow: View {
    let alert: StoreAlert
    var onMarkOrdered: () -> Void
    var onMarkResolved: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {

            // Header
            HStack(alignment: .top, spacing: BrainStoreSpacing.small) {
                // Priority bar
                RoundedRectangle(cornerRadius: 2)
                    .fill(BrainStoreColors.priorityColor(alert.priority))
                    .frame(width: 4)
                    .frame(minHeight: 44)

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(alert.productName)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(2)
                        Spacer()
                        alertTypeBadge
                    }

                    HStack(spacing: BrainStoreSpacing.small) {
                        if let count = alert.stockCount, let threshold = alert.reorderThreshold {
                            Label("\(count) left (need \(threshold))", systemImage: "cube.box")
                                .font(.caption)
                                .foregroundColor(BrainStoreColors.textSecondary)
                        }
                    }

                    HStack {
                        if let reporter = alert.reportedBy {
                            Label(reporter, systemImage: "person.fill")
                                .font(.caption2)
                                .foregroundColor(BrainStoreColors.textSecondary)
                        }
                        Spacer()
                        Text(timeAgo(from: alert.createdAt))
                            .font(.caption2)
                            .foregroundColor(BrainStoreColors.textSecondary)
                    }
                }
            }

            // Actions
            HStack(spacing: BrainStoreSpacing.small) {
                Button(action: onMarkOrdered) {
                    Label("Place Order", systemImage: "cart.badge.plus")
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                }
                .buttonStyle(.borderedProminent)
                .tint(BrainStoreColors.primary)

                Button(action: onMarkResolved) {
                    Label("Resolve", systemImage: "checkmark.circle")
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                }
                .buttonStyle(.bordered)
                .tint(BrainStoreColors.success)
            }
        }
        .padding(BrainStoreSpacing.cardPadding)
        .background(BrainStoreColors.cardBackground)
        .cornerRadius(BrainStoreSpacing.cornerRadius)
        .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
    }

    private var alertTypeBadge: some View {
        Text(alert.type.displayName)
            .font(.caption2.weight(.bold))
            .foregroundColor(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                alert.type == .lowStock
                ? BrainStoreColors.error
                : BrainStoreColors.warning
            )
            .cornerRadius(BrainStoreSpacing.cornerRadiusSmall)
    }

    private func timeAgo(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)
        if interval < 60 { return "Just now" }
        if interval < 3600 { return "\(Int(interval/60))m ago" }
        if interval < 86400 { return "\(Int(interval/3600))h ago" }
        return "\(Int(interval/86400))d ago"
    }
}
