import SwiftUI

struct LoadingView: View {
    var message: String = "Loading..."

    var body: some View {
        VStack(spacing: BrainStoreSpacing.medium) {
            ProgressView()
                .progressViewStyle(.circular)
                .scaleEffect(1.5)
            Text(message)
                .font(.subheadline)
                .foregroundColor(BrainStoreColors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
