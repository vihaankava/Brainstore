import SwiftUI

struct EmailDraftView: View {
    @Environment(\.dismiss) var dismiss
    @State private var editableEmail: String
    @State private var copied = false

    init(emailDraft: String) {
        _editableEmail = State(initialValue: emailDraft)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: BrainStoreSpacing.medium) {
                VStack(alignment: .leading, spacing: 4) {
                    Label("To: \(Constants.Store.supplierEmail)", systemImage: "envelope")
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                    Label("Supplier: \(Constants.Store.supplierName)", systemImage: "building.2")
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
                .padding(.horizontal)

                Divider()

                TextEditor(text: $editableEmail)
                    .font(.body)
                    .padding(.horizontal)

                HStack(spacing: BrainStoreSpacing.medium) {
                    Button {
                        UIPasteboard.general.string = editableEmail
                        copied = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { copied = false }
                    } label: {
                        Label(copied ? "Copied!" : "Copy to Clipboard", systemImage: copied ? "checkmark" : "doc.on.doc")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(copied ? .green : BrainStoreColors.primary)

                    Button {
                        let subject = "Weekly Order - \(Date().formatted(date: .abbreviated, time: .omitted))"
                        let body = editableEmail.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                        let emailTo = Constants.Store.supplierEmail
                        if let url = URL(string: "mailto:\(emailTo)?subject=\(subject)&body=\(body)") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Open in Mail", systemImage: "paperplane.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(BrainStoreColors.primary)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
            .navigationTitle("Supplier Email Draft")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
