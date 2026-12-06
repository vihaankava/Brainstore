import Foundation

@MainActor
class OrderAssistantViewModel: ObservableObject {
    @Published var messages: [ConversationMessage] = []
    @Published var inputText: String = ""
    @Published var isLoading: Bool = false
    @Published var currentRecommendation: OrderRecommendation?
    @Published var errorMessage: String?
    @Published var orderSaved: Bool = false

    private let geminiService: GeminiService
    private let firestoreService: FirestoreService
    private let weatherService: WeatherService
    private let authService: AuthService

    init(geminiService: GeminiService, firestoreService: FirestoreService,
         weatherService: WeatherService, authService: AuthService) {
        self.geminiService = geminiService
        self.firestoreService = firestoreService
        self.weatherService = weatherService
        self.authService = authService
    }

    // MARK: - Chat

    func sendMessage() async {
        let question = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !question.isEmpty, !isLoading else { return }

        let priorMessages = messages
        messages.append(ConversationMessage(role: .user, content: question))
        inputText = ""
        isLoading = true
        errorMessage = nil

        do {
            // Inventory is required. Everything else is best effort so one failing
            // query can never stop the conversation.
            let products = try await firestoreService.fetchProducts()
            let alerts = (try? await firestoreService.fetchAlerts(state: .open)) ?? []
            let overstock = (try? await firestoreService.fetchOverstockReports()) ?? []
            let conversations = (try? await firestoreService.fetchRecentConversations(days: 7)) ?? []
            let forecast = try? await weatherService.fetchForecast()

            let context = OwnerChatContext(
                products: products,
                openAlerts: alerts,
                overstockReports: overstock,
                conversations: conversations,
                forecast: forecast
            )

            let reply = try await geminiService.ownerChat(
                question: question,
                history: Array(priorMessages.suffix(10)),
                context: context
            )

            messages.append(ConversationMessage(role: .assistant, content: reply.text))

            if let order = reply.order {
                currentRecommendation = order
                orderSaved = false
            }
        } catch {
            print("Owner chat error: \(error)")
            // Put the question back so the owner can simply tap send again.
            if messages.last?.role == .user { messages.removeLast() }
            inputText = question
            errorMessage = "I couldn't reach the assistant. Check your connection and tap send to try again."
        }

        isLoading = false
    }

    func startNewChat() {
        messages = []
        currentRecommendation = nil
        orderSaved = false
        errorMessage = nil
        inputText = ""
    }

    // MARK: - Orders

    func saveOrder() async {
        guard let recommendation = currentRecommendation else { return }

        let order = Order(
            supplierId: Constants.Store.defaultSupplierId,
            items: recommendation.items,
            emailDraft: recommendation.emailDraft,
            state: .draft,
            createdBy: authService.userDisplayName,
            createdAt: Date()
        )

        do {
            try await firestoreService.createOrder(order)

            // Close the loop: alerts for ordered products move to "ordered".
            let orderedIds = Set(recommendation.items.map(\.productId))
            if let openAlerts = try? await firestoreService.fetchAlerts(state: .open) {
                for alert in openAlerts where orderedIds.contains(alert.productId) {
                    if let id = alert.id {
                        try? await firestoreService.updateAlertState(alertId: id, newState: .ordered)
                    }
                }
            }
            orderSaved = true
        } catch {
            errorMessage = "Failed to save order: \(error.localizedDescription)"
        }
    }
}
