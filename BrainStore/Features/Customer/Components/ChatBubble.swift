import SwiftUI

struct ChatBubble: View {
    let message: ConversationMessage

    private var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .bottom, spacing: BrainStoreSpacing.small) {
            if isUser { Spacer(minLength: 60) }

            if !isUser {
                Image(systemName: "building.2.fill")
                    .font(.caption)
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(BrainStoreColors.primary)
                    .clipShape(Circle())
            }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                Text(message.content)
                    .font(.body)
                    .foregroundColor(isUser ? .white : BrainStoreColors.textPrimary)
                    .padding(.horizontal, BrainStoreSpacing.medium)
                    .padding(.vertical, BrainStoreSpacing.small)
                    .background(isUser ? BrainStoreColors.primary : BrainStoreColors.secondaryBackground)
                    .cornerRadius(BrainStoreSpacing.cornerRadius)

                Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                    .font(.caption2)
                    .foregroundColor(BrainStoreColors.textSecondary)
            }

            if !isUser { Spacer(minLength: 60) }
        }
        .padding(.horizontal, BrainStoreSpacing.small)
    }
}
