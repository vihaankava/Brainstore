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

    func sendMessage() async {
        let query = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }

        messages.append(ConversationMessage(role: .user, content: query))
        inputText = ""
        isLoading = true
        errorMessage = nil

        do {
            let alerts = try await firestoreService.fetchAlerts(state: .open)
            let products = try await firestoreService.fetchProducts()
            let forecast = try? await weatherService.fetchForecast()

            let recommendation = try await geminiService.generateOrderRecommendation(
                alerts: alerts,
                products: products,
                forecast: forecast
            )

            currentRecommendation = recommendation

            let summary = """
            Here's your recommended order based on \(alerts.count) low-stock alert(s)\(forecast != nil ? " and this week's weather" : ""):

            \(recommendation.items.map { "• \($0.productName) — qty \($0.quantity): \($0.reasoning)" }.joined(separator: "\n"))

            \(recommendation.reasoning)
            """

            messages.append(ConversationMessage(role: .assistant, content: summary))
        } catch {
            errorMessage = "Could not generate order recommendation: \(error.localizedDescription)"
        }

        isLoading = false
    }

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
            orderSaved = true
        } catch {
            errorMessage = "Failed to save order: \(error.localizedDescription)"
        }
    }
}
