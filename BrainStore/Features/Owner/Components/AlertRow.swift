import SwiftUI

struct AlertRow: View {
    let alert: StoreAlert
    var onMarkOrdered: () -> Void
    var onMarkResolved: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
            HStack {
                Circle()
                    .fill(BrainStoreColors.priorityColor(alert.priority))
                    .frame(width: 10, height: 10)

                Text(alert.productName)
                    .font(.headline)
                    .lineLimit(2)

                Spacer()

                Text(alert.type.displayName)
                    .font(.caption)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(alert.type == .lowStock ? Color.red : Color.orange)
                    .cornerRadius(8)
            }

            if let count = alert.stockCount, let threshold = alert.reorderThreshold {
                HStack {
                    Label("\(count) in stock (threshold: \(threshold))", systemImage: "cube.box")
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }

            HStack {
                if let reporter = alert.reportedBy {
                    Label(reporter, systemImage: "person.fill")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
                Spacer()
                Text(alert.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.textSecondary)
            }

            HStack(spacing: BrainStoreSpacing.small) {
                Button(action: onMarkOrdered) {
                    Label("Mark Ordered", systemImage: "cart.badge.plus")
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.bordered)
                .tint(BrainStoreColors.primary)

                Button(action: onMarkResolved) {
                    Label("Resolve", systemImage: "checkmark.circle")
                        .font(.caption.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                }
                .buttonStyle(.bordered)
                .tint(.green)
            }
        }
        .padding(BrainStoreSpacing.medium)
        .background(BrainStoreColors.secondaryBackground)
        .cornerRadius(BrainStoreSpacing.cornerRadius)
    }
}
