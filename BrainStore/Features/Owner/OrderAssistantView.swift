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

                // Order action bar
                if let recommendation = viewModel.currentRecommendation, !recommendation.items.isEmpty {
                    orderActionBar(recommendation: recommendation)
                }

                errorBar

                inputBar
            }
            .navigationTitle("Order Assistant")
            .screenBackground()
            .roleSwitcher()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !viewModel.messages.isEmpty {
                        Button {
                            withAnimation { viewModel.startNewChat() }
                        } label: {
                            Image(systemName: "square.and.pencil")
                        }
                        .accessibilityLabel("Start a new chat")
                    }
                }
            }
            .sheet(isPresented: $showingEmailDraft) {
                if let recommendation = viewModel.currentRecommendation {
                    EmailDraftView(subject: recommendation.emailSubject, body: recommendation.emailDraft)
                }
            }
        }
    }

    // MARK: - Welcome

    private var welcomeView: some View {
        ScrollView {
            VStack(spacing: BrainStoreSpacing.large) {
                Spacer(minLength: BrainStoreSpacing.xLarge)

                VStack(spacing: BrainStoreSpacing.small) {
                    Image(systemName: "cart.fill")
                        .font(.system(size: 48))
                        .foregroundColor(BrainStoreColors.primary)
                    Text("Order Assistant")
                        .font(.title2.bold())
                    Text("Ask me anything about your stock, orders, overstock or what customers want. I use your live inventory, staff alerts and the weather forecast.")
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                // Weather explanation card (#3)
                weatherExplanationCard

                VStack(spacing: BrainStoreSpacing.small) {
                    suggestionButton("What should I order this week?", icon: "sparkles")
                    suggestionButton("Which items are running low right now?", icon: "exclamationmark.triangle.fill")
                    suggestionButton("What is overstocked and how do I clear it?", icon: "tag.fill")
                    suggestionButton("How is my store doing this week?", icon: "chart.bar.fill")
                    suggestionButton("Draft an email to my supplier", icon: "envelope.fill")
                }
                .padding(.horizontal)

                Spacer(minLength: BrainStoreSpacing.xxLarge)
            }
        }
    }

    private var weatherExplanationCard: some View {
        HStack(spacing: BrainStoreSpacing.medium) {
            Image(systemName: "cloud.sun.rain.fill")
                .font(.title2)
                .foregroundColor(BrainStoreColors.info)
            VStack(alignment: .leading, spacing: 3) {
                Text("Why weather matters")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(BrainStoreColors.textPrimary)
                Text("Rain and snow drive spikes in demand for tarps, ice melt, shovels, and weatherproofing. I factor the 7-day forecast into every order recommendation.")
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(BrainStoreSpacing.medium)
        .background(BrainStoreColors.info.opacity(0.08))
        .cornerRadius(BrainStoreSpacing.cornerRadius)
        .padding(.horizontal)
    }

    private func suggestionButton(_ text: String, icon: String) -> some View {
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
            .padding(BrainStoreSpacing.medium)
            .background(BrainStoreColors.secondaryBackground)
            .cornerRadius(BrainStoreSpacing.cornerRadius)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Chat

    private var chatView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: BrainStoreSpacing.medium) {
                    ForEach(viewModel.messages) { message in
                        ChatBubble(message: message).id(message.id)
                    }
                    if let recommendation = viewModel.currentRecommendation, !recommendation.items.isEmpty {
                        orderCard(recommendation)
                            .id("order")
                    }
                    if viewModel.isLoading {
                        HStack(spacing: BrainStoreSpacing.small) {
                            ProgressView()
                            Text("Analyzing inventory and weather…")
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
                withAnimation { proxy.scrollTo(viewModel.messages.last?.id ?? "loading", anchor: .bottom) }
            }
            .onChange(of: viewModel.isLoading) { loading in
                if loading { withAnimation { proxy.scrollTo("loading", anchor: .bottom) } }
            }
            .onChange(of: viewModel.currentRecommendation?.items.count) { count in
                if count != nil { withAnimation { proxy.scrollTo("order", anchor: .bottom) } }
            }
        }
    }

    // MARK: - Order card

    private func orderCard(_ recommendation: OrderRecommendation) -> some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.medium) {
            SectionTitle(
                title: "Suggested order",
                icon: "cart.fill",
                color: AppRole.owner.color,
                badge: recommendation.items.count
            )

            ForEach(Array(recommendation.items.enumerated()), id: \.offset) { _, item in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(item.quantity)")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.white)
                        .frame(minWidth: 40, minHeight: 28)
                        .background(AppRole.owner.color)
                        .clipShape(Capsule())
                        .accessibilityLabel("Quantity \(item.quantity)")

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.productName)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(BrainStoreColors.textPrimary)
                        if !item.reasoning.isEmpty {
                            Text(item.reasoning)
                                .font(.caption)
                                .foregroundColor(BrainStoreColors.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .accessibilityElement(children: .combine)
            }

            if !recommendation.reasoning.isEmpty {
                Divider()
                Text(recommendation.reasoning)
                    .font(.footnote)
                    .foregroundColor(BrainStoreColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .brandCard(tint: AppRole.owner.color)
        .padding(.horizontal)
    }

    // MARK: - Order Action Bar

    private func orderActionBar(recommendation: OrderRecommendation) -> some View {
        HStack(spacing: BrainStoreSpacing.small) {
            Button { showingEmailDraft = true } label: {
                Label("Email Draft", systemImage: "envelope.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
            }
            .buttonStyle(.bordered)
            .tint(BrainStoreColors.primary)

            Button {
                Task { await viewModel.saveOrder() }
            } label: {
                Label(
                    viewModel.orderSaved ? "Order Saved" : "Save Order",
                    systemImage: viewModel.orderSaved ? "checkmark.circle.fill" : "square.and.arrow.down"
                )
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
            }
            .buttonStyle(.borderedProminent)
            .tint(viewModel.orderSaved ? BrainStoreColors.success : BrainStoreColors.primary)
            .disabled(viewModel.orderSaved)
        }
        .padding(.horizontal)
        .padding(.vertical, BrainStoreSpacing.small)
        .background(BrainStoreColors.secondaryBackground)
        .overlay(Rectangle().fill(Color(.systemGray5)).frame(height: 0.5), alignment: .top)
    }

    // MARK: - Error Bar

    @ViewBuilder
    private var errorBar: some View {
        if let error = viewModel.errorMessage {
            HStack(spacing: BrainStoreSpacing.small) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(BrainStoreColors.error)
                    .font(.caption)
                Text(error)
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.error)
                Spacer()
                Button("Dismiss") { viewModel.errorMessage = nil }
                    .font(.caption.weight(.semibold))
                    .foregroundColor(BrainStoreColors.error)
            }
            .padding(.horizontal)
            .padding(.vertical, 6)
            .background(BrainStoreColors.error.opacity(0.08))
        }
    }

    // MARK: - Input Bar

    private var inputBar: some View {
        HStack(spacing: BrainStoreSpacing.small) {
            TextField("Ask about ordering…", text: $viewModel.inputText, axis: .vertical)
                .lineLimit(1...3)
                .padding(.horizontal, BrainStoreSpacing.medium)
                .padding(.vertical, BrainStoreSpacing.small + 2)
                .background(BrainStoreColors.secondaryBackground)
                .cornerRadius(BrainStoreSpacing.cornerRadiusLarge)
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
        .overlay(Rectangle().fill(Color(.systemGray5)).frame(height: 0.5), alignment: .top)
    }
}
