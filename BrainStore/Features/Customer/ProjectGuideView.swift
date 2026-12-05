import SwiftUI

struct ProjectGuideView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @EnvironmentObject var listStore: ShoppingListStore
    @State private var justAdded = false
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

                if !viewModel.routeStops.isEmpty {
                    routeBanner
                }

                if let error = viewModel.errorMessage {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                        Text(error)
                    }
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.error)
                    .padding(.horizontal)
                    .padding(.vertical, 6)
                }

                inputBar
            }
            .screenBackground()
            .navigationTitle("Project Guide")
            .roleSwitcher()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !viewModel.messages.isEmpty {
                        Button {
                            withAnimation { viewModel.clearConversation() }
                        } label: {
                            Image(systemName: "square.and.pencil")
                        }
                        .accessibilityLabel("Start a new conversation")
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

    // MARK: - Welcome

    private var welcomeView: some View {
        ScrollView {
            VStack(spacing: BrainStoreSpacing.sectionSpacing) {
                HeroBanner(
                    title: "What are you working on?",
                    subtitle: "Describe your repair or project. I'll find the right parts that are in stock, with aisle and bin.",
                    icon: "wrench.and.screwdriver.fill",
                    gradient: AppRole.customer.gradient
                )

                VStack(alignment: .leading, spacing: BrainStoreSpacing.small + 2) {
                    Text("Popular projects")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(BrainStoreColors.textSecondary)
                        .accessibilityAddTraits(.isHeader)

                    suggestionChip("My bathroom faucet is leaking from the handle", icon: "drop.fill", color: BrainStoreColors.categoryColor(.plumbing))
                    suggestionChip("I need to replace a light switch", icon: "bolt.fill", color: BrainStoreColors.categoryColor(.electrical))
                    suggestionChip("How do I patch a hole in drywall?", icon: "hammer.fill", color: BrainStoreColors.categoryColor(.tools))
                    suggestionChip("I need to winterize my outdoor pipes", icon: "snowflake", color: BrainStoreColors.categoryColor(.seasonal))
                }

                howItWorks
            }
            .padding(BrainStoreSpacing.medium)
        }
    }

    private func suggestionChip(_ text: String, icon: String, color: Color) -> some View {
        Button {
            viewModel.inputText = text
            Task { await viewModel.sendMessage() }
        } label: {
            HStack(spacing: 12) {
                IconBadge(systemName: icon, color: color, size: 40)
                Text(text)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(BrainStoreColors.textPrimary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Image(systemName: "arrow.up.right")
                    .font(.caption.weight(.bold))
                    .foregroundColor(BrainStoreColors.textSecondary)
                    .accessibilityHidden(true)
            }
            .brandCard(padding: 12)
            .frame(minHeight: BrainStoreSpacing.minTapTarget)
        }
        .buttonStyle(.plain)
    }

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.medium) {
            SectionTitle(title: "How it works", icon: "lightbulb.fill", color: BrainStoreColors.amber)
            stepRow(number: 1, text: "Tell me what is broken or what you want to build.")
            stepRow(number: 2, text: "Get a parts list from what this store has in stock today.")
            stepRow(number: 3, text: "Follow the shopping route from aisle to aisle.")
        }
        .brandCard()
    }

    private func stepRow(number: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.footnote.weight(.bold))
                .foregroundColor(.white)
                .frame(width: 26, height: 26)
                .background(AppRole.customer.color)
                .clipShape(Circle())
                .accessibilityHidden(true)
            Text(text)
                .font(.subheadline)
                .foregroundColor(BrainStoreColors.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Step \(number). \(text)")
    }

    // MARK: - Chat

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

    // MARK: - Route banner

    private var routeBanner: some View {
        VStack(spacing: 0) {
            Button { viewModel.showRoute() } label: {
                HStack(spacing: BrainStoreSpacing.medium) {
                    Image(systemName: "map.fill")
                        .font(.title3)
                        .foregroundColor(.white)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Plan your shopping route")
                            .font(.subheadline.bold())
                            .foregroundColor(.white)
                        Text("\(viewModel.routeStops.count) stop\(viewModel.routeStops.count == 1 ? "" : "s") · \(viewModel.routeStops.flatMap(\.items).count) items")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.9))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(BrainStoreSpacing.medium)
                .frame(minHeight: BrainStoreSpacing.minTapTarget)
                .background(AppRole.customer.gradient)
            }

            if !viewModel.recommendedProducts.isEmpty {
                Button {
                    for product in viewModel.recommendedProducts { listStore.add(product) }
                    justAdded = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { justAdded = false }
                } label: {
                    Label(
                        justAdded ? "Added to your list" : "Add \(viewModel.recommendedProducts.count) parts to my list",
                        systemImage: justAdded ? "checkmark.circle.fill" : "list.bullet.clipboard"
                    )
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: BrainStoreSpacing.minTapTarget)
                    .background(justAdded ? BrainStoreColors.success : BrainStoreColors.primary)
                }
                .disabled(justAdded)
            }
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.spring(response: 0.4), value: viewModel.routeStops.count)
    }

    // MARK: - Input bar

    private var inputBar: some View {
        HStack(spacing: BrainStoreSpacing.small) {
            TextField("Describe your project…", text: $viewModel.inputText, axis: .vertical)
                .lineLimit(1...4)
                .padding(.horizontal, BrainStoreSpacing.medium)
                .padding(.vertical, BrainStoreSpacing.small + 2)
                .frame(minHeight: BrainStoreSpacing.minTapTarget)
                .background(BrainStoreColors.secondaryBackground)
                .clipShape(RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadiusLarge, style: .continuous))
                .focused($isInputFocused)
                .onSubmit { Task { await viewModel.sendMessage() } }

            Button {
                Task { await viewModel.sendMessage() }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 36))
                    .foregroundColor(
                        viewModel.inputText.isEmpty || viewModel.isLoading
                        ? Color(.systemGray3)
                        : AppRole.customer.color
                    )
            }
            .disabled(viewModel.inputText.isEmpty || viewModel.isLoading)
            .accessibilityLabel("Send message")
        }
        .padding(.horizontal, BrainStoreSpacing.medium)
        .padding(.vertical, BrainStoreSpacing.small)
        .background(BrainStoreColors.background)
        .overlay(
            Rectangle()
                .fill(BrainStoreColors.border)
                .frame(height: 0.5),
            alignment: .top
        )
    }
}

#Preview {
    ProjectGuideView()
        .environmentObject(FirestoreService())
        .environmentObject(RoleRouter())
        .environmentObject(ShoppingListStore())
}
