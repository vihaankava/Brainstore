import SwiftUI

struct ProjectGuideView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @StateObject private var viewModel: ProjectGuideViewModel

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

                // Route banner — appears after AI finds items
                if !viewModel.routeStops.isEmpty {
                    routeBanner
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
            .sheet(isPresented: $viewModel.showingRoute) {
                ShoppingRouteView(stops: viewModel.routeStops) {
                    viewModel.showingRoute = false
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

    // MARK: - Route Banner

    private var routeBanner: some View {
        Button {
            viewModel.showRoute()
        } label: {
            HStack(spacing: BrainStoreSpacing.small) {
                Image(systemName: "map.fill")
                    .foregroundColor(.white)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Plan Your Route")
                        .font(.subheadline.bold())
                        .foregroundColor(.white)
                    Text("\(viewModel.routeStops.count) stop\(viewModel.routeStops.count == 1 ? "" : "s") • \(viewModel.routeStops.flatMap(\.items).count) items")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.85))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(BrainStoreSpacing.medium)
            .background(BrainStoreColors.accent)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.spring(response: 0.4), value: viewModel.routeStops.count)
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(spacing: BrainStoreSpacing.small) {
            TextField("Describe your project...", text: $viewModel.inputText, axis: .vertical)
                .lineLimit(1...4)
                .textFieldStyle(.roundedBorder)
                .onSubmit {
                    Task { await viewModel.sendMessage() }
                }

            Button {
                Task { await viewModel.sendMessage() }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(
                        viewModel.inputText.isEmpty || viewModel.isLoading ? .gray : BrainStoreColors.primary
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
