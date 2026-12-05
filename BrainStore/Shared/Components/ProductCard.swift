import SwiftUI

struct ProductCard: View {
    let product: Product

    var body: some View {
        HStack(spacing: BrainStoreSpacing.medium) {
            // Category icon badge
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(BrainStoreColors.categoryColor(product.category).opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: product.category.icon)
                    .font(.system(size: 20))
                    .foregroundColor(BrainStoreColors.categoryColor(product.category))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(BrainStoreColors.textPrimary)
                    .lineLimit(2)

                HStack(spacing: 6) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.caption2)
                        .foregroundColor(BrainStoreColors.primary.opacity(0.7))
                    Text(product.locationDescription)
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(product.formattedPrice)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(BrainStoreColors.primary)

                HStack(spacing: 4) {
                    Circle()
                        .fill(BrainStoreColors.stockColor(
                            stockCount: product.stockCount,
                            threshold: product.reorderThreshold
                        ))
                        .frame(width: 7, height: 7)
                    Text("\(product.stockCount) left")
                        .font(.caption2)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }
        }
        .padding(BrainStoreSpacing.medium)
        .background(BrainStoreColors.cardBackground)
        .cornerRadius(BrainStoreSpacing.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius)
                .stroke(BrainStoreColors.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 6, y: 2)
    }
}
