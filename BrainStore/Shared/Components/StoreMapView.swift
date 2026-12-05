import SwiftUI

struct StoreMapView: View {
    let highlightedAisles: [String]
    let routeOrder: [String]
    var onAisleTap: ((String) -> Void)?

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Map header
            mapHeader

            // Aisle grid — aisles 12 down to 1 so low numbers are near entrance at bottom
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(StoreLayout.aisles.reversed()) { aisle in
                    aisleCell(aisle)
                }
            }
            .padding(BrainStoreSpacing.medium)
            .background(Color(.systemGray6))
            .cornerRadius(BrainStoreSpacing.cornerRadius)

            // Entrance at bottom — arrow pointing UP into the store
            entranceBar
        }
    }

    // MARK: - Map Header

    private var mapHeader: some View {
        HStack {
            Image(systemName: "map.fill")
                .foregroundColor(BrainStoreColors.primary)
                .font(.caption)
            Text("Store Map")
                .font(.caption.weight(.semibold))
                .foregroundColor(BrainStoreColors.textSecondary)
            Spacer()
            if !highlightedAisles.isEmpty {
                HStack(spacing: 4) {
                    Circle()
                        .fill(BrainStoreColors.accent)
                        .frame(width: 7, height: 7)
                    Text("\(highlightedAisles.count) stop\(highlightedAisles.count == 1 ? "" : "s")")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(BrainStoreColors.accent)
                }
            }
        }
        .padding(.horizontal, BrainStoreSpacing.medium)
        .padding(.bottom, 8)
    }

    // MARK: - Entrance Bar

    private var entranceBar: some View {
        HStack(spacing: BrainStoreSpacing.small) {
            Rectangle()
                .fill(BrainStoreColors.primary.opacity(0.2))
                .frame(height: 1)

            VStack(spacing: 2) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.title3)
                    .foregroundColor(BrainStoreColors.primary)
                Text("ENTRANCE")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.5)
                    .foregroundColor(BrainStoreColors.primary)
            }
            .padding(.horizontal, BrainStoreSpacing.medium)
            .padding(.vertical, BrainStoreSpacing.small)
            .background(BrainStoreColors.primary.opacity(0.08))
            .cornerRadius(BrainStoreSpacing.cornerRadiusSmall)

            Rectangle()
                .fill(BrainStoreColors.primary.opacity(0.2))
                .frame(height: 1)
        }
        .padding(.horizontal, BrainStoreSpacing.medium)
        .padding(.top, 8)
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
                        .font(.system(size: 16))
                        .foregroundColor(isHighlighted ? .white : aisle.color)

                    Text(aisle.label)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(isHighlighted ? .white : BrainStoreColors.textPrimary)
                        .lineLimit(1)

                    Text(aisle.category)
                        .font(.system(size: 9))
                        .foregroundColor(isHighlighted ? .white.opacity(0.85) : BrainStoreColors.textSecondary)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 68)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isHighlighted
                              ? LinearGradient(colors: [BrainStoreColors.accent, BrainStoreColors.accent.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                              : LinearGradient(colors: [aisle.color.opacity(0.14)], startPoint: .top, endPoint: .bottom))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(isHighlighted ? BrainStoreColors.accent : aisle.color.opacity(0.40), lineWidth: isHighlighted ? 2 : 1)
                )
                .shadow(color: isHighlighted ? BrainStoreColors.accent.opacity(0.3) : Color.black.opacity(0.04), radius: isHighlighted ? 6 : 2)

                // Step badge
                if let step = stepIndex {
                    Text("\(step + 1)")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(.white)
                        .frame(width: 18, height: 18)
                        .background(BrainStoreColors.primary)
                        .clipShape(Circle())
                        .offset(x: 5, y: -5)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(aisle.label), \(aisle.category)\(isHighlighted ? ", selected" : "")")
        .scaleEffect(isHighlighted ? 1.04 : 1.0)
        .animation(.spring(response: 0.3), value: isHighlighted)
    }
}

#Preview {
    StoreMapView(highlightedAisles: ["3", "7", "9"], routeOrder: ["3", "7", "9"])
        .padding()
}
