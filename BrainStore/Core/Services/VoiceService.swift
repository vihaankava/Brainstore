import Foundation
import Speech
import AVFoundation

// VoiceService is NOT @MainActor — audio work must run off the main thread.
// Published property updates are dispatched to MainActor explicitly.
class VoiceService: NSObject, ObservableObject {
    @Published var isListening: Bool = false
    @Published var transcribedText: String = ""
    @Published var permissionGranted: Bool = false
    @Published var permissionError: String? = nil

    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private let synthesizer = AVSpeechSynthesizer()
    private var tapInstalled = false

    override init() {
        super.init()
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        speechRecognizer?.defaultTaskHint = .search
    }

    // MARK: - Permissions

    func requestPermissions() async -> Bool {
        // Speech recognition permission
        let speechStatus: SFSpeechRecognizerAuthorizationStatus = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status)
            }
        }

        guard speechStatus == .authorized else {
            await MainActor.run {
                self.permissionGranted = false
                self.permissionError = "Speech recognition permission was denied. Please enable it in Settings."
            }
            return false
        }

        // Microphone permission
        let micGranted: Bool = await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }

        await MainActor.run {
            self.permissionGranted = micGranted
            self.permissionError = micGranted ? nil : "Microphone permission was denied. Please enable it in Settings."
        }
        return micGranted
    }

    // MARK: - Start Listening

    func startListening() throws {
        // Reset any previous session cleanly
        stopEngine()

        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            throw VoiceError.recognizerUnavailable
        }

        // Configure audio session
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        // Set up recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let request = recognitionRequest else {
            throw VoiceError.requestFailed
        }
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = false

        // Install audio tap
        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
        }
        tapInstalled = true

        // Start engine
        audioEngine.prepare()
        try audioEngine.start()

        // Start recognition task
        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self = self else { return }

            if let result = result {
                let text = result.bestTranscription.formattedString
                DispatchQueue.main.async {
                    self.transcribedText = text
                }
                if result.isFinal {
                    self.stopEngine()
                    DispatchQueue.main.async { self.isListening = false }
                }
            }

            if let error = error {
                // Ignore cancellation errors (happen on normal stop)
                let nsError = error as NSError
                let isCancelled = nsError.domain == "kAFAssistantErrorDomain" && nsError.code == 216
                let isNoSpeech = nsError.domain == "kAFAssistantErrorDomain" && nsError.code == 1110
                if !isCancelled && !isNoSpeech {
                    print("Speech recognition error: \(error.localizedDescription)")
                }
                self.stopEngine()
                DispatchQueue.main.async { self.isListening = false }
            }
        }

        DispatchQueue.main.async { self.isListening = true }
    }

    // MARK: - Stop Listening

    func stopListening() {
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        stopEngine()
        DispatchQueue.main.async { self.isListening = false }
    }

    private func stopEngine() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        if tapInstalled {
            audioEngine.inputNode.removeTap(onBus: 0)
            tapInstalled = false
        }
        recognitionRequest = nil
        recognitionTask = nil

        // Deactivate audio session
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    // MARK: - Text to Speech

    func speak(_ text: String, rate: Float = 0.52) {
        synthesizer.stopSpeaking(at: .immediate)

        // Switch audio session to playback before speaking
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = rate
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        synthesizer.speak(utterance)
    }

    func stopSpeaking() {
        synthesizer.stopSpeaking(at: .immediate)
    }
}

// MARK: - Errors

enum VoiceError: LocalizedError {
    case recognizerUnavailable
    case requestFailed
    case permissionDenied

    var errorDescription: String? {
        switch self {
        case .recognizerUnavailable: return "Speech recognizer is not available right now."
        case .requestFailed: return "Could not create a speech recognition request."
        case .permissionDenied: return "Microphone or speech recognition permission denied."
        }
    }
}
