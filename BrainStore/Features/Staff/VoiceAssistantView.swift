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

                // Microphone button
                Button {
                    viewModel.toggleListening()
                } label: {
                    ZStack {
                        Circle()
                            .fill(viewModel.isListening ? Color.red : BrainStoreColors.primary)
                            .frame(width: 100, height: 100)
                            .scaleEffect(viewModel.isListening ? 1.15 : 1.0)
                            .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: viewModel.isListening)

                        Image(systemName: viewModel.isListening ? "stop.fill" : "mic.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                    }
                }
                .disabled(!viewModel.permissionGranted || viewModel.isProcessing)

                Text(statusText)
                    .font(.headline)
                    .foregroundColor(BrainStoreColors.textSecondary)

                // Transcribed query
                if !viewModel.query.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("You asked:")
                            .font(.caption)
                            .foregroundColor(BrainStoreColors.textSecondary)
                        Text(viewModel.query)
                            .font(.body)
                            .padding(BrainStoreSpacing.medium)
                            .background(BrainStoreColors.primary.opacity(0.1))
                            .cornerRadius(BrainStoreSpacing.cornerRadius)
                    }
                    .padding(.horizontal)
                }

                // AI Response
                if viewModel.isProcessing {
                    HStack {
                        ProgressView()
                        Text("Thinking...")
                            .foregroundColor(BrainStoreColors.textSecondary)
                    }
                } else if !viewModel.response.isEmpty {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("BrainStore:")
                                .font(.caption)
                                .foregroundColor(BrainStoreColors.textSecondary)
                            Text(viewModel.response)
                                .font(.body)
                                .padding(BrainStoreSpacing.medium)
                                .background(BrainStoreColors.secondaryBackground)
                                .cornerRadius(BrainStoreSpacing.cornerRadius)
                        }
                        .padding(.horizontal)
                    }
                    .frame(maxHeight: 200)
                }

                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                        .padding(.horizontal)
                }

                if !viewModel.query.isEmpty || !viewModel.response.isEmpty {
                    Button("Clear") { viewModel.clear() }
                        .foregroundColor(BrainStoreColors.textSecondary)
                }

                Spacer()

                if !viewModel.permissionGranted {
                    permissionDeniedView
                }
            }
            .navigationTitle("Voice Assistant")
            .task { await viewModel.requestPermissions() }
        }
    }

    private var statusText: String {
        if !viewModel.permissionGranted { return "Microphone permission required" }
        if viewModel.isListening { return "Listening... tap to stop" }
        if viewModel.isProcessing { return "Processing..." }
        if !viewModel.response.isEmpty { return "Response ready" }
        return "Tap to speak"
    }

    private var permissionDeniedView: some View {
        VStack(spacing: BrainStoreSpacing.small) {
            Text("Microphone access is required for the voice assistant.")
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundColor(BrainStoreColors.textSecondary)
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .font(.caption)
            .foregroundColor(BrainStoreColors.primary)
        }
        .padding()
    }
}
