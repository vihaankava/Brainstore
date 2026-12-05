import SwiftUI

struct ProjectGuideView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @StateObject private var viewModel: ProjectGuideViewModel
    @FocusState private var isInputFocused: Bool

    init() {
        let fs = FirestoreService()
        _viewModel = StateObject(wrappedValue: ProjectGuideViewModel(
            geminiService: GeminiService(firestoreService: fs),
            firestoreService: fs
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

                // Route banner
                if !viewModel.routeStops.isEmpty {
                    routeBanner
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.error)
                        .padding(.horizontal)
                        .padding(.bottom, 4)
                }

                inputBar
            }
            .navigationTitle("Project Guide")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !viewModel.messages.isEmpty {
                        Button {
                            withAnimation { viewModel.clearConversation() }
                        } label: {
                            Image(systemName: "square.and.pencil")
                                .foregroundColor(BrainStoreColors.primary)
                        }
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingRoute) {
                ShoppingRouteView(stops: viewModel.routeStops) {
                    viewModel.showingRoute = false
                }
            }
        }
    }

    // MARK: - Welcome View

    private var welcomeView: some View {
        ScrollView {
            VStack(spacing: BrainStoreSpacing.large) {
                Spacer(minLength: BrainStoreSpacing.xxLarge)

                VStack(spacing: BrainStoreSpacing.small) {
                    Image(systemName: "building.2.fill")
                        .font(.system(size: 52))
                        .foregroundColor(BrainStoreColors.primary)
                    Text(Constants.Store.name)
                        .font(.title2.bold())
                        .foregroundColor(BrainStoreColors.primary)
                    Text("Describe your project and I'll find\nthe right parts in this store.")
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                        .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
                    Text("Popular projects")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(BrainStoreColors.textSecondary)
                        .padding(.horizontal)

                    suggestionChip("My bathroom faucet is leaking from the handle", icon: "drop.fill")
                    suggestionChip("I need to replace a light switch", icon: "bolt.fill")
                    suggestionChip("How do I patch a hole in drywall?", icon: "hammer.fill")
                    suggestionChip("I need to winterize my outdoor pipes", icon: "snowflake")
                }
                .padding(.horizontal)

                Spacer(minLength: BrainStoreSpacing.large)
            }
            .padding(.bottom, BrainStoreSpacing.xxLarge)
        }
    }

    private func suggestionChip(_ text: String, icon: String) -> some View {
        Button {
            viewModel.inputText = text
            Task { await viewModel.sendMessage() }
        } label: {
            HStack(spacing: BrainStoreSpacing.small) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.primary)
                    .frame(width: 20)
                Text(text)
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.textPrimary)
                    .multilineTextAlignment(.leading)
                Spacer()
                Image(systemName: "arrow.right")
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.textSecondary)
            }
            .padding(.horizontal, BrainStoreSpacing.medium)
            .padding(.vertical, BrainStoreSpacing.small + 2)
            .background(BrainStoreColors.secondaryBackground)
            .cornerRadius(BrainStoreSpacing.cornerRadius)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Chat List

    private var chatListView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: BrainStoreSpacing.medium) {
                    ForEach(viewModel.messages) { message in
                        ChatBubble(
                            message: message,
                            onThumbsUp: message.role == .assistant ? { viewModel.recordFeedback(messageId: message.id, helpful: true) } : nil,
                            onThumbsDown: message.role == .assistant ? { viewModel.recordFeedback(messageId: message.id, helpful: false) } : nil
                        )
                        .id(message.id)
                    }

                    if viewModel.isLoading {
                        HStack(spacing: BrainStoreSpacing.small) {
                            ProgressView()
                            Text("BrainStore is thinking…")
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
                withAnimation { proxy.scrollTo(viewModel.messages.last?.id ?? "loading", anchor: .bottom) }
            }
            .onChange(of: viewModel.isLoading) { loading in
                if loading { withAnimation { proxy.scrollTo("loading", anchor: .bottom) } }
            }
        }
    }

    // MARK: - Route Banner

    private var routeBanner: some View {
        Button { viewModel.showRoute() } label: {
            HStack(spacing: BrainStoreSpacing.medium) {
                Image(systemName: "map.fill")
                    .font(.title3)
                    .foregroundColor(.white)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Plan Your Shopping Route")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                    Text("\(viewModel.routeStops.count) stop\(viewModel.routeStops.count == 1 ? "" : "s") · \(viewModel.routeStops.flatMap(\.items).count) items")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.85))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(BrainStoreSpacing.medium)
            .background(
                LinearGradient(colors: [BrainStoreColors.accent, BrainStoreColors.accent.opacity(0.85)],
                               startPoint: .leading, endPoint: .trailing)
            )
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.spring(response: 0.4), value: viewModel.routeStops.count)
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(spacing: BrainStoreSpacing.small) {
            TextField("Describe your project…", text: $viewModel.inputText, axis: .vertical)
                .lineLimit(1...4)
                .padding(.horizontal, BrainStoreSpacing.medium)
                .padding(.vertical, BrainStoreSpacing.small + 2)
                .background(BrainStoreColors.secondaryBackground)
                .cornerRadius(BrainStoreSpacing.cornerRadiusLarge)
                .focused($isInputFocused)
                .onSubmit { Task { await viewModel.sendMessage() } }

            Button {
                Task { await viewModel.sendMessage() }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 34))
                    .foregroundColor(
                        viewModel.inputText.isEmpty || viewModel.isLoading
                        ? Color(.systemGray4)
                        : BrainStoreColors.primary
                    )
            }
            .disabled(viewModel.inputText.isEmpty || viewModel.isLoading)
        }
        .padding(.horizontal, BrainStoreSpacing.medium)
        .padding(.vertical, BrainStoreSpacing.small)
        .background(BrainStoreColors.background)
        .overlay(
            Rectangle()
                .fill(Color(.systemGray5))
                .frame(height: 0.5),
            alignment: .top
        )
    }
}
