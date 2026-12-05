import SwiftUI

struct VoiceAssistantView: View {
    @StateObject private var viewModel: VoiceAssistantViewModel

    init() {
        let firestoreService = FirestoreService()
        let voiceService = VoiceService()
        let geminiService = GeminiService(firestoreService: firestoreService)
        _viewModel = StateObject(wrappedValue: VoiceAssistantViewModel(
            voiceService: voiceService,
            geminiService: geminiService,
            firestoreService: firestoreService
        ))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: BrainStoreSpacing.large) {
                Spacer()

                // Status label
                Text(statusText)
                    .font(.headline)
                    .foregroundColor(BrainStoreColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                // Microphone button
                micButton

                // Live transcription
                if !viewModel.query.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("You said:", systemImage: "quote.bubble")
                            .font(.caption)
                            .foregroundColor(BrainStoreColors.textSecondary)
                        Text(viewModel.query)
                            .font(.body)
                            .padding(BrainStoreSpacing.medium)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(BrainStoreColors.primary.opacity(0.1))
                            .cornerRadius(BrainStoreSpacing.cornerRadius)
                    }
                    .padding(.horizontal)
                }

                // AI Response
                if viewModel.isProcessing {
                    HStack(spacing: BrainStoreSpacing.small) {
                        ProgressView()
                        Text("BrainStore is thinking...")
                            .font(.subheadline)
                            .foregroundColor(BrainStoreColors.textSecondary)
                    }
                } else if !viewModel.response.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("BrainStore:", systemImage: "building.2.fill")
                            .font(.caption)
                            .foregroundColor(BrainStoreColors.textSecondary)
                        ScrollView {
                            Text(viewModel.response)
                                .font(.body)
                                .padding(BrainStoreSpacing.medium)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(BrainStoreColors.secondaryBackground)
                                .cornerRadius(BrainStoreSpacing.cornerRadius)
                        }
                        .frame(maxHeight: 180)
                    }
                    .padding(.horizontal)
                }

                // Error
                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }

                // Clear button
                if !viewModel.query.isEmpty || !viewModel.response.isEmpty {
                    Button("Clear") { viewModel.clear() }
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }

                Spacer()

                // Permission denied helper
                if !viewModel.permissionGranted {
                    permissionDeniedView
                }
            }
            .navigationTitle("Voice Assistant")
            .screenBackground()
            .roleSwitcher()
            .task { await viewModel.requestPermissions() }
        }
    }

    // MARK: - Mic Button

    private var micButton: some View {
        Button {
            if viewModel.isListening {
                viewModel.stopListeningAndProcess()
            } else {
                viewModel.startListening()
            }
        } label: {
            ZStack {
                // Pulsing ring when listening
                if viewModel.isListening {
                    Circle()
                        .stroke(Color.red.opacity(0.3), lineWidth: 8)
                        .frame(width: 120, height: 120)
                        .scaleEffect(viewModel.isListening ? 1.2 : 1.0)
                        .animation(
                            .easeInOut(duration: 0.8).repeatForever(autoreverses: true),
                            value: viewModel.isListening
                        )
                }

                Circle()
                    .fill(viewModel.isListening ? Color.red : BrainStoreColors.primary)
                    .frame(width: 100, height: 100)
                    .shadow(
                        color: viewModel.isListening ? Color.red.opacity(0.4) : BrainStoreColors.primary.opacity(0.3),
                        radius: 10
                    )

                Image(systemName: viewModel.isListening ? "stop.fill" : "mic.fill")
                    .font(.system(size: 40))
                    .foregroundColor(.white)
            }
        }
        .disabled(!viewModel.permissionGranted || viewModel.isProcessing)
        .opacity((!viewModel.permissionGranted || viewModel.isProcessing) ? 0.5 : 1.0)
    }

    // MARK: - Status Text

    private var statusText: String {
        if !viewModel.permissionGranted { return "Microphone permission required" }
        if viewModel.isListening { return "Listening… tap to stop" }
        if viewModel.isProcessing { return "Processing your request…" }
        if !viewModel.response.isEmpty { return "Tap mic to ask another question" }
        return "Tap the mic and speak your question"
    }

    // MARK: - Permission Denied

    private var permissionDeniedView: some View {
        VStack(spacing: BrainStoreSpacing.small) {
            Text("Enable microphone and speech recognition access in Settings to use the voice assistant.")
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundColor(BrainStoreColors.textSecondary)
                .padding(.horizontal)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundColor(BrainStoreColors.primary)
        }
        .padding()
        .background(BrainStoreColors.secondaryBackground)
        .cornerRadius(BrainStoreSpacing.cornerRadius)
        .padding(.horizontal)
    }
}
