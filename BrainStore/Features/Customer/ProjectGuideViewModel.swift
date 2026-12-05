import Foundation
import Combine

@MainActor
class ProjectGuideViewModel: ObservableObject {
    @Published var messages: [ConversationMessage] = []
    @Published var inputText: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var routeStops: [RouteStop] = []
    @Published var showingRoute: Bool = false
    @Published var recommendedProducts: [Product] = []

    private let geminiService: GeminiService
    private let firestoreService: FirestoreService
    private var allProducts: [Product] = []

    init(geminiService: GeminiService, firestoreService: FirestoreService) {
        self.geminiService = geminiService
        self.firestoreService = firestoreService
    }

    func sendMessage() async {
        let query = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }

        // Load products cache if needed
        if allProducts.isEmpty {
            allProducts = (try? await firestoreService.fetchProducts()) ?? []
        }

        let userMessage = ConversationMessage(role: .user, content: query)
        messages.append(userMessage)
        inputText = ""
        isLoading = true
        errorMessage = nil

        do {
            let response = try await geminiService.generateProjectGuide(
                userQuery: query,
                history: Array(messages.dropLast())
            )
            let assistantMessage = ConversationMessage(role: .assistant, content: response)
            messages.append(assistantMessage)

            // Extract products mentioned in response and build route
            buildRoute(from: response)

            await logConversation()
        } catch {
            errorMessage = "Couldn't reach BrainStore AI. Please try again."
            print("GeminiService error: \(error)")
        }

        isLoading = false
    }

    // MARK: - Route Building

    func buildRoute(from aiResponse: String) {
        // Find products from catalog that are mentioned in the AI response
        let mentionedProducts = allProducts.filter { product in
            aiResponse.localizedCaseInsensitiveContains(product.name) ||
            aiResponse.localizedCaseInsensitiveContains(product.name.components(separatedBy: " ").prefix(3).joined(separator: " "))
        }

        guard !mentionedProducts.isEmpty else {
            routeStops = []
            recommendedProducts = []
            return
        }
        recommendedProducts = mentionedProducts

        // Group products by aisle
        var byAisle: [String: [Product]] = [:]
        for product in mentionedProducts {
            byAisle[product.aisle, default: []].append(product)
        }

        // Sort aisles numerically for optimal route
        let sortedAisles = StoreLayout.optimizedRoute(for: Array(byAisle.keys))

        // Build route stops
        routeStops = sortedAisles.enumerated().compactMap { index, aisleNum in
            guard let products = byAisle[aisleNum] else { return nil }
            let items = products.map { p in
                RouteItem(name: p.name, price: p.price, quantity: 1)
            }
            // Use first bin in this aisle as reference
            let bin = products.first?.bin ?? "A"
            return RouteStop(stepNumber: index + 1, aisle: aisleNum, bin: bin, items: items)
        }
    }

    func showRoute() {
        guard !routeStops.isEmpty else { return }
        showingRoute = true
    }

    // MARK: - Conversation Logging

    private func logConversation() async {
        guard messages.count >= 2 else { return }

        let projectType = detectProjectType(from: messages)
        let conversation = Conversation(
            interface: .customer,
            messages: messages,
            summary: messages.last?.content.prefix(200).description ?? "",
            projectType: projectType,
            productsRecommended: [],
            productsRequestedNotCarried: [],
            timestamp: Date()
        )
        try? await firestoreService.logConversation(conversation)
    }

    private func detectProjectType(from messages: [ConversationMessage]) -> String? {
        let text = messages.map(\.content).joined(separator: " ").lowercased()
        if text.contains("faucet") || text.contains("pipe") || text.contains("toilet") || text.contains("drain") { return "plumbing" }
        if text.contains("outlet") || text.contains("switch") || text.contains("wire") || text.contains("breaker") { return "electrical" }
        if text.contains("paint") || text.contains("primer") || text.contains("brush") { return "paint" }
        if text.contains("screw") || text.contains("bolt") || text.contains("anchor") || text.contains("nail") { return "fasteners" }
        if text.contains("snow") || text.contains("ice") || text.contains("winter") || text.contains("garden") { return "seasonal" }
        return "general"
    }

    func clearConversation() {
        messages = []
        errorMessage = nil
        routeStops = []
        recommendedProducts = []
        showingRoute = false
    }

    func recordFeedback(messageId: String, helpful: Bool) {
        // Log to Firestore as a lightweight signal
        Task {
            let feedback: [String: Any] = [
                "messageId": messageId,
                "helpful": helpful,
                "timestamp": Date()
            ]
            try? await firestoreService.logFeedback(feedback)
        }
    }
}
