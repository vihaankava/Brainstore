import SwiftUI

struct BusinessHealthCard: View {
    let summary: String
    let isLoading: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.medium) {
            HStack(spacing: BrainStoreSpacing.small) {
                ZStack {
                    Circle()
                        .fill(Color.green.opacity(0.12))
                        .frame(width: 36, height: 36)
                    Image(systemName: "heart.text.square.fill")
                        .foregroundColor(.green)
                        .font(.system(size: 18))
                }
                Text("Business Health Summary")
                    .font(.headline)
                Spacer()
                if isLoading {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }

            if isLoading {
                Text("Analyzing your store data...")
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.textSecondary)
            } else if summary.isEmpty {
                Text("Not enough data yet. Data builds up as staff scan stock and customers use the AI guide.")
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.textSecondary)
            } else {
                Text(summary)
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(BrainStoreSpacing.medium)
        .background(
            LinearGradient(
                colors: [Color.green.opacity(0.08), BrainStoreColors.secondaryBackground],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .cornerRadius(BrainStoreSpacing.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius)
                .stroke(Color.green.opacity(0.25), lineWidth: 1)
        )
    }
}
