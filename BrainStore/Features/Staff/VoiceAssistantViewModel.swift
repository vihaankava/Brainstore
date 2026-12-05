import Foundation

@MainActor
class VoiceAssistantViewModel: ObservableObject {
    @Published var isListening: Bool = false
    @Published var query: String = ""
    @Published var response: String = ""
    @Published var isProcessing: Bool = false
    @Published var permissionGranted: Bool = false
    @Published var errorMessage: String? = nil

    private let voiceService: VoiceService
    private let geminiService: GeminiService
    private let firestoreService: FirestoreService

    // Mirror VoiceService's transcribed text via polling / observation
    private var transcriptionObserver: Task<Void, Never>?

    init(voiceService: VoiceService, geminiService: GeminiService, firestoreService: FirestoreService) {
        self.voiceService = voiceService
        self.geminiService = geminiService
        self.firestoreService = firestoreService
    }

    // MARK: - Permissions

    func requestPermissions() async {
        permissionGranted = await voiceService.requestPermissions()
        if let error = voiceService.permissionError {
            errorMessage = error
        }
    }

    // MARK: - Mic Toggle

    func startListening() {
        guard permissionGranted else {
            errorMessage = "Microphone permission required. Please enable it in Settings."
            return
        }

        query = ""
        response = ""
        errorMessage = nil

        do {
            try voiceService.startListening()
            isListening = true
            startWatchingTranscription()
        } catch {
            errorMessage = "Could not start microphone: \(error.localizedDescription)"
            isListening = false
        }
    }

    func stopListeningAndProcess() {
        voiceService.stopListening()
        isListening = false
        transcriptionObserver?.cancel()

        // Grab whatever was transcribed
        let captured = voiceService.transcribedText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !captured.isEmpty else {
            errorMessage = "No speech detected. Please try again."
            return
        }
        query = captured
        Task { await processQuery() }
    }

    // Poll the voice service for live transcription updates
    private func startWatchingTranscription() {
        transcriptionObserver?.cancel()
        transcriptionObserver = Task {
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
                query = voiceService.transcribedText
                // Auto-stop after 8 seconds of silence / when isListening flips
                if !voiceService.isListening && isListening {
                    isListening = false
                    let captured = voiceService.transcribedText.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !captured.isEmpty {
                        await processQuery()
                    }
                    break
                }
            }
        }
    }

    // MARK: - Process Query with Gemini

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
            errorMessage = "Could not reach BrainStore AI: \(error.localizedDescription)"
        }

        isProcessing = false
    }

    // MARK: - Conversation Log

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

    // MARK: - Clear

    func clear() {
        query = ""
        response = ""
        errorMessage = nil
        voiceService.stopSpeaking()
        transcriptionObserver?.cancel()
    }
}
