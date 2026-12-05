import SwiftUI

struct ShoppingRouteView: View {
    let stops: [RouteStop]
    let onDismiss: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: BrainStoreSpacing.large) {

                    // Store map with route highlighted
                    VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
                        Label("Your Route", systemImage: "map.fill")
                            .font(.headline)
                            .padding(.horizontal)

                        StoreMapView(
                            highlightedAisles: stops.map(\.aisle),
                            routeOrder: stops.map(\.aisle)
                        )
                        .padding(.horizontal)
                    }

                    Divider()

                    // Step-by-step stop list
                    VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
                        Label("Step-by-Step", systemImage: "list.number")
                            .font(.headline)
                            .padding(.horizontal)

                        ForEach(stops) { stop in
                            stopCard(stop)
                        }
                    }

                    // Summary
                    summaryCard
                }
                .padding(.vertical)
            }
            .navigationTitle("Shopping Route")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { onDismiss() }
                }
            }
        }
    }

    // MARK: - Stop Card

    private func stopCard(_ stop: RouteStop) -> some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
            // Header
            HStack(spacing: BrainStoreSpacing.small) {
                // Step circle
                Text("\(stop.stepNumber)")
                    .font(.headline.bold())
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(BrainStoreColors.primary)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text("Aisle \(stop.aisle)")
                        .font(.headline)
                    if let aisleInfo = StoreLayout.aisle(for: stop.aisle) {
                        HStack(spacing: 4) {
                            Image(systemName: aisleInfo.icon)
                                .font(.caption)
                                .foregroundColor(aisleInfo.color)
                            Text(aisleInfo.category)
                                .font(.caption)
                                .foregroundColor(BrainStoreColors.textSecondary)
                        }
                    }
                }

                Spacer()

                Text("\(stop.items.count) item\(stop.items.count == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(BrainStoreColors.secondaryBackground)
                    .cornerRadius(8)
            }

            // Items in this stop
            VStack(spacing: 4) {
                ForEach(stop.items) { item in
                    HStack {
                        Image(systemName: "checkmark.circle")
                            .foregroundColor(BrainStoreColors.primary.opacity(0.6))
                            .font(.caption)
                        Text(item.name)
                            .font(.subheadline)
                            .lineLimit(2)
                        Spacer()
                        Text(String(format: "$%.2f", item.price))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(BrainStoreColors.primary)
                    }
                    .padding(.leading, 40)
                }
            }
        }
        .padding(BrainStoreSpacing.medium)
        .background(BrainStoreColors.secondaryBackground)
        .cornerRadius(BrainStoreSpacing.cornerRadius)
        .padding(.horizontal)
    }

    // MARK: - Summary

    private var summaryCard: some View {
        let totalPrice = stops.flatMap(\.items).reduce(0.0) { $0 + $1.price * Double($1.quantity) }
        let totalItems = stops.flatMap(\.items).count

        return HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Total Items")
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.textSecondary)
                Text("\(totalItems)")
                    .font(.title2.bold())
                    .foregroundColor(BrainStoreColors.primary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("Estimated Total")
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.textSecondary)
                Text(String(format: "$%.2f", totalPrice))
                    .font(.title2.bold())
                    .foregroundColor(BrainStoreColors.primary)
            }
        }
        .padding(BrainStoreSpacing.medium)
        .background(BrainStoreColors.primary.opacity(0.08))
        .cornerRadius(BrainStoreSpacing.cornerRadius)
        .padding(.horizontal)
    }
}
