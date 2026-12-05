import Foundation
import Combine

@MainActor
class ProjectGuideViewModel: ObservableObject {
    @Published var messages: [ConversationMessage] = []
    @Published var inputText: String = ""
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let geminiService: GeminiService
    private let firestoreService: FirestoreService

    init(geminiService: GeminiService, firestoreService: FirestoreService) {
        self.geminiService = geminiService
        self.firestoreService = firestoreService
    }

    func sendMessage() async {
        let query = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return }

        let userMessage = ConversationMessage(role: .user, content: query)
        messages.append(userMessage)
        inputText = ""
        isLoading = true
        errorMessage = nil

        do {
            let response = try await geminiService.generateProjectGuide(
                userQuery: query,
                history: messages.dropLast()
            )
            let assistantMessage = ConversationMessage(role: .assistant, content: response)
            messages.append(assistantMessage)

            await logConversation()
        } catch {
            errorMessage = "Couldn't reach BrainStore AI. Please try again."
            print("GeminiService error: \(error)")
        }

        isLoading = false
    }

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
        if text.contains("faucet") || text.contains("pipe") || text.contains("toilet") || text.contains("drain") {
            return "plumbing"
        }
        if text.contains("outlet") || text.contains("switch") || text.contains("wire") || text.contains("breaker") {
            return "electrical"
        }
        if text.contains("paint") || text.contains("primer") || text.contains("brush") {
            return "paint"
        }
        if text.contains("screw") || text.contains("bolt") || text.contains("anchor") || text.contains("nail") {
            return "fasteners"
        }
        if text.contains("snow") || text.contains("ice") || text.contains("winter") || text.contains("garden") {
            return "seasonal"
        }
        return "general"
    }

    func clearConversation() {
        messages = []
        errorMessage = nil
    }
}
