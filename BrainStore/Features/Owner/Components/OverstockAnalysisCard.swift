import SwiftUI

struct OverstockAnalysisCard: View {
    let analysis: String
    let overstockCount: Int
    let cashTiedUp: Double
    @State private var isExpanded: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
            Button {
                withAnimation(.spring(response: 0.3)) { isExpanded.toggle() }
            } label: {
                HStack(spacing: BrainStoreSpacing.small) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.orange.opacity(0.12))
                            .frame(width: 36, height: 36)
                        Image(systemName: "arrow.up.circle.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 20))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Overstock & Dead Stock")
                            .font(.headline)
                            .foregroundColor(BrainStoreColors.textPrimary)
                        HStack(spacing: 6) {
                            Text("\(overstockCount) item\(overstockCount == 1 ? "" : "s")")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.orange)
                            if cashTiedUp > 0 {
                                Text("·")
                                    .font(.caption)
                                    .foregroundColor(BrainStoreColors.textSecondary)
                                Text("$\(String(format: "%.0f", cashTiedUp)) tied up")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }
            .buttonStyle(.plain)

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
        .padding(BrainStoreSpacing.cardPadding)
        .background(BrainStoreColors.cardBackground)
        .cornerRadius(BrainStoreSpacing.cornerRadius)
        .shadow(color: Color.black.opacity(0.05), radius: 6, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius)
                .stroke(Color.orange.opacity(0.25), lineWidth: 1)
        )
    }
}
