import SwiftUI

struct DemandTrendsCard: View {
    let summary: String
    let conversationCount: Int
    @State private var isExpanded: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {

            // Header row
            Button {
                withAnimation(.spring(response: 0.3)) { isExpanded.toggle() }
            } label: {
                HStack(spacing: BrainStoreSpacing.small) {
                    ZStack {
                        Circle()
                            .fill(BrainStoreColors.primary.opacity(0.12))
                            .frame(width: 36, height: 36)
                        Image(systemName: "chart.line.uptrend.xyaxis")
                            .foregroundColor(BrainStoreColors.primary)
                            .font(.system(size: 18))
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Customer Demand Trends")
                            .font(.headline)
                            .foregroundColor(BrainStoreColors.textPrimary)
                        Text("Based on \(conversationCount) recent conversation\(conversationCount == 1 ? "" : "s")")
                            .font(.caption)
                            .foregroundColor(BrainStoreColors.textSecondary)
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }
            .buttonStyle(.plain)

            // Expandable summary
            if isExpanded {
                Divider()

                Text(summary)
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .padding(BrainStoreSpacing.medium)
        .background(BrainStoreColors.secondaryBackground)
        .cornerRadius(BrainStoreSpacing.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius)
                .stroke(BrainStoreColors.primary.opacity(0.2), lineWidth: 1)
        )
    }
}
