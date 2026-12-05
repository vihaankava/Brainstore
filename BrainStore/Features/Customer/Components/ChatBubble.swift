import SwiftUI

struct ChatBubble: View {
    let message: ConversationMessage
    var onThumbsUp: (() -> Void)? = nil
    var onThumbsDown: (() -> Void)? = nil

    private var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .bottom, spacing: BrainStoreSpacing.small) {
            if isUser { Spacer(minLength: 48) }

            if !isUser {
                Image(systemName: "building.2.fill")
                    .font(.caption)
                    .foregroundColor(.white)
                    .frame(width: 28, height: 28)
                    .background(BrainStoreColors.primary)
                    .clipShape(Circle())
            }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 6) {
                Text(message.content)
                    .font(.body)
                    .foregroundColor(isUser ? .white : BrainStoreColors.textPrimary)
                    .padding(.horizontal, BrainStoreSpacing.medium)
                    .padding(.vertical, BrainStoreSpacing.small + 2)
                    .background(
                        isUser
                        ? BrainStoreColors.primary
                        : BrainStoreColors.secondaryBackground
                    )
                    .cornerRadius(BrainStoreSpacing.cornerRadius)
                    .shadow(color: Color.black.opacity(isUser ? 0 : 0.04), radius: 4, y: 1)

                // Feedback row for assistant messages
                if !isUser, let thumbsUp = onThumbsUp, let thumbsDown = onThumbsDown {
                    FeedbackRow(onThumbsUp: thumbsUp, onThumbsDown: thumbsDown)
                        .padding(.leading, 4)
                } else {
                    Text(message.timestamp.formatted(date: .omitted, time: .shortened))
                        .font(.caption2)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }

            if !isUser { Spacer(minLength: 48) }
        }
        .padding(.horizontal, BrainStoreSpacing.small)
    }
}

// MARK: - Feedback Row

struct FeedbackRow: View {
    let onThumbsUp: () -> Void
    let onThumbsDown: () -> Void
    @State private var voted: Bool? = nil   // nil = not voted, true = up, false = down

    var body: some View {
        HStack(spacing: BrainStoreSpacing.small) {
            if voted == nil {
                Text("Helpful?")
                    .font(.caption2)
                    .foregroundColor(BrainStoreColors.textSecondary)

                Button {
                    voted = true
                    onThumbsUp()
                } label: {
                    Image(systemName: "hand.thumbsup")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }

                Button {
                    voted = false
                    onThumbsDown()
                } label: {
                    Image(systemName: "hand.thumbsdown")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            } else {
                HStack(spacing: 4) {
                    Image(systemName: voted == true ? "hand.thumbsup.fill" : "hand.thumbsdown.fill")
                        .font(.caption)
                        .foregroundColor(voted == true ? BrainStoreColors.success : BrainStoreColors.textSecondary)
                    Text(voted == true ? "Thanks!" : "Got it")
                        .font(.caption2)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }
        }
        .animation(.easeInOut(duration: 0.2), value: voted)
    }
}
