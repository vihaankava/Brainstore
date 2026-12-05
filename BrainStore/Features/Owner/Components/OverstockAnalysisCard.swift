import SwiftUI

struct OverstockAnalysisCard: View {
    let analysis: String
    let overstockCount: Int
    let cashTiedUp: Double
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
                            .fill(Color.orange.opacity(0.15))
                            .frame(width: 36, height: 36)
                        Image(systemName: "arrow.up.circle.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 20))
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Overstock & Dead Stock")
                            .font(.headline)
                            .foregroundColor(BrainStoreColors.textPrimary)
                        HStack(spacing: BrainStoreSpacing.small) {
                            Text("\(overstockCount) items")
                                .font(.caption)
                                .foregroundColor(.orange)
                            Text("•")
                                .font(.caption)
                                .foregroundColor(BrainStoreColors.textSecondary)
                            Text("$\(String(format: "%.0f", cashTiedUp)) tied up")
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                    }

                    Spacer()

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }
            .buttonStyle(.plain)

            // Expandable AI analysis
            if isExpanded {
                Divider()

                Text(analysis)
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
                .stroke(Color.orange.opacity(0.3), lineWidth: 1)
        )
    }
}
