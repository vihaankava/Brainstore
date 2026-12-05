import Foundation

@MainActor
class VoiceAssistantViewModel: ObservableObject {
    @Published var isListening: Bool = false
    @Published var query: String = ""
    @Published var response: String = ""
    @Published var isProcessing: Bool = false
    @Published var permissionGranted: Bool = false
    @Published var errorMessage: String?

    private let voiceService: VoiceService
    private let geminiService: GeminiService
    private let firestoreService: FirestoreService

    init(voiceService: VoiceService, geminiService: GeminiService, firestoreService: FirestoreService) {
        self.voiceService = voiceService
        self.geminiService = geminiService
        self.firestoreService = firestoreService
    }

    func requestPermissions() async {
        permissionGranted = await voiceService.requestPermissions()
    }

    func toggleListening() {
        if isListening {
            voiceService.stopListening()
            isListening = false
            if !voiceService.transcribedText.isEmpty {
                query = voiceService.transcribedText
                Task { await processQuery() }
            }
        } else {
            do {
                try voiceService.startListening()
                isListening = true
            } catch {
                errorMessage = "Could not start microphone: \(error.localizedDescription)"
            }
        }
    }

    func processQuery() async {
        guard !query.isEmpty else { return }
        isProcessing = true
        errorMessage = nil

        do {
            let result = try await geminiService.generateStaffVoiceResponse(query: query)
            response = result
            voiceService.speak(result)
            await logConversation()
        } catch {
            errorMessage = "Could not reach BrainStore AI. Please try again."
        }

        isProcessing = false
    }

    private func logConversation() async {
        let conversation = Conversation(
            interface: .staff,
            messages: [
                ConversationMessage(role: .user, content: query),
                ConversationMessage(role: .assistant, content: response)
            ],
            summary: response.prefix(200).description,
            projectType: nil,
            productsRecommended: [],
            productsRequestedNotCarried: [],
            timestamp: Date()
        )
        try? await firestoreService.logConversation(conversation)
    }

    func clear() {
        query = ""
        response = ""
        errorMessage = nil
        voiceService.stopSpeaking()
    }
}
