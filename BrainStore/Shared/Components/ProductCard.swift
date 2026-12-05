import SwiftUI

struct ProductCard: View {
    let product: Product

    var body: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
            HStack {
                Image(systemName: product.category.icon)
                    .foregroundColor(BrainStoreColors.primary)
                Text(product.name)
                    .font(.headline)
                    .lineLimit(2)
                Spacer()
                Text(product.formattedPrice)
                    .font(.headline)
                    .foregroundColor(BrainStoreColors.primary)
            }

            HStack {
                Label(product.locationDescription, systemImage: "mappin.circle.fill")
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.textSecondary)

                Spacer()

                HStack(spacing: 4) {
                    Circle()
                        .fill(BrainStoreColors.stockColor(stockCount: product.stockCount, threshold: product.reorderThreshold))
                        .frame(width: 8, height: 8)
                    Text("\(product.stockCount) in stock")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }
        }
        .padding(BrainStoreSpacing.medium)
        .background(BrainStoreColors.secondaryBackground)
        .cornerRadius(BrainStoreSpacing.cornerRadius)
    }
}
