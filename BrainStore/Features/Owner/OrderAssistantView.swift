import SwiftUI

struct OrderAssistantView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @EnvironmentObject var authService: AuthService
    @StateObject private var viewModel: OrderAssistantViewModel
    @State private var showingEmailDraft = false

    init() {
        let fs = FirestoreService()
        _viewModel = StateObject(wrappedValue: OrderAssistantViewModel(
            geminiService: GeminiService(firestoreService: fs),
            firestoreService: fs,
            weatherService: WeatherService(),
            authService: AuthService()
        ))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if viewModel.messages.isEmpty {
                    welcomeView
                } else {
                    chatView
                }

                if let recommendation = viewModel.currentRecommendation {
                    actionBar(recommendation: recommendation)
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                inputBar
            }
            .navigationTitle("Order Assistant")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingEmailDraft) {
                if let recommendation = viewModel.currentRecommendation {
                    EmailDraftView(emailDraft: recommendation.emailDraft)
                }
            }
        }
    }

    private var welcomeView: some View {
        VStack(spacing: BrainStoreSpacing.large) {
            Spacer()
            Image(systemName: "cart.fill")
                .font(.system(size: 60))
                .foregroundColor(BrainStoreColors.primary)
            Text("Order Assistant")
                .font(.title2.bold())
            Text("Ask me what to order based on your low-stock alerts and this week's weather.")
                .font(.subheadline)
                .foregroundColor(BrainStoreColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            Button {
                viewModel.inputText = "What should I order this week?"
                Task { await viewModel.sendMessage() }
            } label: {
                Text("What should I order this week?")
                    .padding(.horizontal, BrainStoreSpacing.medium)
                    .padding(.vertical, BrainStoreSpacing.small)
                    .background(BrainStoreColors.primary.opacity(0.1))
                    .foregroundColor(BrainStoreColors.primary)
                    .cornerRadius(20)
            }
            Spacer()
        }
    }

    private var chatView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: BrainStoreSpacing.small) {
                    ForEach(viewModel.messages) { message in
                        ChatBubble(message: message).id(message.id)
                    }
                    if viewModel.isLoading {
                        HStack {
                            ProgressView()
                            Text("Analyzing your inventory and weather...")
                                .font(.caption)
                                .foregroundColor(BrainStoreColors.textSecondary)
                        }
                        .padding()
                        .id("loading")
                    }
                }
                .padding(.vertical)
            }
            .onChange(of: viewModel.messages.count) { _ in
                withAnimation { proxy.scrollTo(viewModel.messages.last?.id, anchor: .bottom) }
            }
        }
    }

    private func actionBar(recommendation: OrderRecommendation) -> some View {
        HStack(spacing: BrainStoreSpacing.small) {
            Button {
                showingEmailDraft = true
            } label: {
                Label("View Email Draft", systemImage: "envelope.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .tint(BrainStoreColors.primary)

            Button {
                Task { await viewModel.saveOrder() }
            } label: {
                Label(viewModel.orderSaved ? "Saved" : "Save Order", systemImage: viewModel.orderSaved ? "checkmark" : "square.and.arrow.down")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(viewModel.orderSaved ? .green : BrainStoreColors.primary)
            .disabled(viewModel.orderSaved)
        }
        .padding(.horizontal)
        .padding(.vertical, BrainStoreSpacing.small)
        .background(BrainStoreColors.secondaryBackground)
    }

    private var inputBar: some View {
        HStack(spacing: BrainStoreSpacing.small) {
            TextField("Ask about ordering...", text: $viewModel.inputText)
                .textFieldStyle(.roundedBorder)
            Button {
                Task { await viewModel.sendMessage() }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(viewModel.inputText.isEmpty || viewModel.isLoading ? .gray : BrainStoreColors.primary)
            }
            .disabled(viewModel.inputText.isEmpty || viewModel.isLoading)
        }
        .padding(BrainStoreSpacing.medium)
        .background(BrainStoreColors.background)
        .overlay(Divider(), alignment: .top)
    }
}
