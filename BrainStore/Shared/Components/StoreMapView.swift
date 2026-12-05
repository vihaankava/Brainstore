import SwiftUI

struct StoreMapView: View {
    let highlightedAisles: [String]      // aisles to highlight (orange)
    let routeOrder: [String]             // aisles in visit order (shows step numbers)
    var onAisleTap: ((String) -> Void)?  // optional tap callback

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Store entrance label
            entranceLabel

            // Aisle grid
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(StoreLayout.aisles) { aisle in
                    aisleCell(aisle)
                }
            }
            .padding(BrainStoreSpacing.medium)
            .background(Color(.systemGray6))
            .cornerRadius(BrainStoreSpacing.cornerRadius)

            // Entrance arrow
            Image(systemName: "arrow.down.circle.fill")
                .font(.title2)
                .foregroundColor(BrainStoreColors.primary)
                .padding(.top, 4)

            Text("Entrance")
                .font(.caption.weight(.semibold))
                .foregroundColor(BrainStoreColors.textSecondary)
        }
    }

    // MARK: - Entrance

    private var entranceLabel: some View {
        HStack {
            Image(systemName: "door.left.hand.open")
                .foregroundColor(BrainStoreColors.primary)
            Text("Store Map")
                .font(.caption.weight(.semibold))
                .foregroundColor(BrainStoreColors.textSecondary)
            Spacer()
            if !highlightedAisles.isEmpty {
                Text("\(highlightedAisles.count) aisle\(highlightedAisles.count == 1 ? "" : "s") highlighted")
                    .font(.caption2)
                    .foregroundColor(BrainStoreColors.accent)
            }
        }
        .padding(.horizontal, BrainStoreSpacing.medium)
        .padding(.bottom, 6)
    }

    // MARK: - Aisle Cell

    private func aisleCell(_ aisle: AisleInfo) -> some View {
        let isHighlighted = highlightedAisles.contains(aisle.number)
        let stepIndex = routeOrder.firstIndex(of: aisle.number)

        return Button {
            onAisleTap?(aisle.number)
        } label: {
            ZStack(alignment: .topTrailing) {
                VStack(spacing: 4) {
                    Image(systemName: aisle.icon)
                        .font(.system(size: 18))
                        .foregroundColor(isHighlighted ? .white : aisle.color)

                    Text(aisle.label)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(isHighlighted ? .white : BrainStoreColors.textPrimary)
                        .lineLimit(1)

                    Text(aisle.category)
                        .font(.system(size: 9))
                        .foregroundColor(isHighlighted ? .white.opacity(0.85) : BrainStoreColors.textSecondary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 72)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isHighlighted ? BrainStoreColors.accent : Color(.systemBackground))
                        .shadow(color: isHighlighted ? BrainStoreColors.accent.opacity(0.4) : .clear, radius: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(isHighlighted ? BrainStoreColors.accent : Color(.systemGray4), lineWidth: isHighlighted ? 2 : 1)
                )

                // Step number badge
                if let step = stepIndex {
                    Text("\(step + 1)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 20, height: 20)
                        .background(BrainStoreColors.primary)
                        .clipShape(Circle())
                        .offset(x: 4, y: -4)
                }
            }
        }
        .buttonStyle(.plain)
        .scaleEffect(isHighlighted ? 1.03 : 1.0)
        .animation(.spring(response: 0.3), value: isHighlighted)
    }
}

// MARK: - Preview

#Preview {
    StoreMapView(
        highlightedAisles: ["3", "7", "9"],
        routeOrder: ["3", "7", "9"]
    )
    .padding()
}
