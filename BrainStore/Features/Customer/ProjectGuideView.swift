import SwiftUI

struct ProjectGuideView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @StateObject private var viewModel: ProjectGuideViewModel
    @FocusState private var isInputFocused: Bool

    init() {
        // ViewModel initialized in body via environmentObject — placeholder
        _viewModel = StateObject(wrappedValue: ProjectGuideViewModel(
            geminiService: GeminiService(firestoreService: FirestoreService()),
            firestoreService: FirestoreService()
        ))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if viewModel.messages.isEmpty {
                    welcomeView
                } else {
                    chatListView
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                inputBar
            }
            .navigationTitle("Project Guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !viewModel.messages.isEmpty {
                        Button("Clear") { viewModel.clearConversation() }
                    }
                }
            }
        }
    }

    // MARK: - Welcome View

    private var welcomeView: some View {
        VStack(spacing: BrainStoreSpacing.large) {
            Spacer()

            Image(systemName: "building.2.fill")
                .font(.system(size: 60))
                .foregroundColor(BrainStoreColors.primary)

            Text(Constants.Store.name)
                .font(.title2.bold())
                .foregroundColor(BrainStoreColors.primary)

            Text("What can I help you build or fix today?")
                .font(.headline)
                .foregroundColor(BrainStoreColors.textSecondary)
                .multilineTextAlignment(.center)

            VStack(spacing: BrainStoreSpacing.small) {
                suggestionChip("My bathroom faucet is leaking")
                suggestionChip("I need to fix a light switch")
                suggestionChip("How do I patch a drywall hole?")
            }
            .padding(.horizontal)

            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private func suggestionChip(_ text: String) -> some View {
        Button {
            viewModel.inputText = text
            Task { await viewModel.sendMessage() }
        } label: {
            Text(text)
                .font(.subheadline)
                .foregroundColor(BrainStoreColors.primary)
                .padding(.horizontal, BrainStoreSpacing.medium)
                .padding(.vertical, BrainStoreSpacing.small)
                .background(BrainStoreColors.primary.opacity(0.1))
                .cornerRadius(20)
        }
    }

    // MARK: - Chat List

    private var chatListView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: BrainStoreSpacing.small) {
                    ForEach(viewModel.messages) { message in
                        ChatBubble(message: message)
                            .id(message.id)
                    }

                    if viewModel.isLoading {
                        HStack {
                            ProgressView()
                            Text("BrainStore is thinking...")
                                .font(.caption)
                                .foregroundColor(BrainStoreColors.textSecondary)
                        }
                        .padding()
                        .id("loading")
                    }
                }
                .padding(.vertical, BrainStoreSpacing.medium)
            }
            .onChange(of: viewModel.messages.count) { _ in
                withAnimation {
                    proxy.scrollTo(viewModel.messages.last?.id ?? "loading", anchor: .bottom)
                }
            }
            .onChange(of: viewModel.isLoading) { loading in
                if loading {
                    withAnimation { proxy.scrollTo("loading", anchor: .bottom) }
                }
            }
        }
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(spacing: BrainStoreSpacing.small) {
            TextField("Describe your project...", text: $viewModel.inputText, axis: .vertical)
                .lineLimit(1...4)
                .textFieldStyle(.roundedBorder)
                .focused($isInputFocused)
                .onSubmit {
                    Task { await viewModel.sendMessage() }
                }

            Button {
                Task { await viewModel.sendMessage() }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(
                        viewModel.inputText.isEmpty || viewModel.isLoading
                        ? .gray
                        : BrainStoreColors.primary
                    )
            }
            .disabled(viewModel.inputText.isEmpty || viewModel.isLoading)
        }
        .padding(BrainStoreSpacing.medium)
        .background(BrainStoreColors.background)
        .overlay(Divider(), alignment: .top)
    }
}

#Preview {
    ProjectGuideView()
        .environmentObject(FirestoreService())
}
