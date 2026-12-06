import SwiftUI

struct EmailDraftView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var recipient: String
    @State private var subject: String
    @State private var message: String
    @State private var copied = false

    init(subject: String, body: String, to: String = Constants.Store.supplierEmail) {
        _recipient = State(initialValue: to)
        _subject = State(initialValue: subject)
        _message = State(initialValue: body)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: BrainStoreSpacing.medium) {

                    // Header fields
                    VStack(spacing: 0) {
                        headerField(label: "To", icon: "person.fill") {
                            TextField("supplier@example.com", text: $recipient)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                        }
                        Divider()
                        headerField(label: "Subject", icon: "text.alignleft") {
                            TextField("Subject", text: $subject)
                        }
                    }
                    .background(BrainStoreColors.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius, style: .continuous)
                            .stroke(BrainStoreColors.border, lineWidth: 1)
                    )

                    // Message body
                    TextEditor(text: $message)
                        .font(.body)
                        .scrollContentBackground(.hidden)
                        .padding(12)
                        .frame(minHeight: 340)
                        .background(BrainStoreColors.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius, style: .continuous)
                                .stroke(BrainStoreColors.border, lineWidth: 1)
                        )
                        .accessibilityLabel("Email message")

                    // Actions
                    HStack(spacing: BrainStoreSpacing.medium) {
                        Button {
                            UIPasteboard.general.string = "Subject: \(subject)\n\n\(message)"
                            copied = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { copied = false }
                        } label: {
                            Label(copied ? "Copied" : "Copy", systemImage: copied ? "checkmark" : "doc.on.doc")
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 50)
                                .background((copied ? BrainStoreColors.success : BrainStoreColors.primary).opacity(0.12))
                                .foregroundColor(copied ? BrainStoreColors.success : BrainStoreColors.primary)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }

                        Button {
                            if let url = mailtoURL() { UIApplication.shared.open(url) }
                        } label: {
                            Label("Open in Mail", systemImage: "paperplane.fill")
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 50)
                                .background(AppRole.owner.gradient)
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                }
                .padding(BrainStoreSpacing.medium)
            }
            .screenBackground()
            .navigationTitle("Supplier Email")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func headerField<Content: View>(label: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(BrainStoreColors.textSecondary)
                .frame(width: 20)
                .accessibilityHidden(true)
            Text(label)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(BrainStoreColors.textSecondary)
                .frame(width: 62, alignment: .leading)
            content()
        }
        .padding(.horizontal, 14)
        .frame(minHeight: BrainStoreSpacing.minTapTarget)
    }

    /// Builds a mailto link. Everything except letters, digits and - . _ ~ is percent-encoded,
    /// so line breaks, '&', '#' and '+' reach the Mail app intact.
    private func mailtoURL() -> URL? {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        let encodedSubject = subject.addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
        let encodedBody = message.addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
        let encodedTo = recipient.trimmingCharacters(in: .whitespaces)
            .addingPercentEncoding(withAllowedCharacters: allowed.union(CharacterSet(charactersIn: "@,"))) ?? ""
        return URL(string: "mailto:\(encodedTo)?subject=\(encodedSubject)&body=\(encodedBody)")
    }
}
