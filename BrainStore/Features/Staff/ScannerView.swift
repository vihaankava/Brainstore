import SwiftUI

struct ScannerView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @EnvironmentObject var authService: AuthService
    @StateObject private var viewModel: ScannerViewModel
    @State private var scannedCode: String?

    init() {
        _viewModel = StateObject(wrappedValue: ScannerViewModel(
            firestoreService: FirestoreService(),
            authService: AuthService()
        ))
    }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.scanState {
                case .scanning:
                    scanningView
                case .found:
                    productFoundView
                case .submitting:
                    LoadingView(message: "Submitting report...")
                case .success:
                    successView
                case .error(let message):
                    errorView(message: message)
                case .idle:
                    scanningView
                }
            }
            .navigationTitle("Scanner")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onChange(of: scannedCode) { code in
            if let code = code {
                Task { await viewModel.handleScannedCode(code) }
            }
        }
    }

    // MARK: - Scanning View

    private var scanningView: some View {
        ZStack {
            CameraPreview(scannedCode: $scannedCode)
                .ignoresSafeArea()

            VStack {
                Spacer()
                // Targeting reticle
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.white, lineWidth: 3)
                    .frame(width: 220, height: 220)
                    .overlay(
                        Text("Point at QR code")
                            .font(.caption)
                            .foregroundColor(.white)
                            .padding(6)
                            .background(Color.black.opacity(0.6))
                            .cornerRadius(6)
                        , alignment: .bottom
                    )
                Spacer()
            }
        }
    }

    // MARK: - Product Found + Status Form

    private var productFoundView: some View {
        ScrollView {
            VStack(spacing: BrainStoreSpacing.large) {
                if let product = viewModel.scannedProduct {
                    ProductCard(product: product)
                        .padding(.horizontal)

                    // Status Selector
                    VStack(alignment: .leading, spacing: BrainStoreSpacing.medium) {
                        Text("Report Stock Status")
                            .font(.headline)
                            .padding(.horizontal)

                        ForEach(StockStatus.allCases, id: \.self) { status in
                            statusRow(status: status)
                        }
                    }

                    // Conditional inputs
                    if viewModel.selectedStatus == .low {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Current count (required)")
                                .font(.caption)
                                .foregroundColor(BrainStoreColors.textSecondary)
                            TextField("Enter count", text: $viewModel.countInput)
                                .keyboardType(.numberPad)
                                .textFieldStyle(.roundedBorder)
                        }
                        .padding(.horizontal)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Notes (optional)")
                            .font(.caption)
                            .foregroundColor(BrainStoreColors.textSecondary)
                        TextField("Add notes...", text: $viewModel.notesInput)
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.horizontal)

                    Button {
                        Task { await viewModel.submitStockReport() }
                    } label: {
                        Text("Submit Report")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .frame(height: BrainStoreSpacing.minTapTarget)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(BrainStoreColors.primary)
                    .padding(.horizontal)
                    .disabled(viewModel.selectedStatus == .low && viewModel.countInput.isEmpty)

                    Button("Scan Different Item") {
                        viewModel.reset()
                        scannedCode = nil
                    }
                    .foregroundColor(BrainStoreColors.textSecondary)
                }
            }
            .padding(.vertical)
        }
    }

    private func statusRow(status: StockStatus) -> some View {
        Button {
            viewModel.selectedStatus = status
        } label: {
            HStack {
                Image(systemName: viewModel.selectedStatus == status ? "largecircle.fill.circle" : "circle")
                    .foregroundColor(BrainStoreColors.primary)
                Image(systemName: status.icon)
                    .foregroundColor(BrainStoreColors.textSecondary)
                Text(status.displayName)
                    .foregroundColor(BrainStoreColors.textPrimary)
                Spacer()
            }
            .padding(.horizontal)
            .frame(height: BrainStoreSpacing.minTapTarget)
        }
    }

    // MARK: - Success View

    private var successView: some View {
        VStack(spacing: BrainStoreSpacing.large) {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 72))
                .foregroundColor(.green)
            Text("Report Submitted")
                .font(.title2.bold())
            if let product = viewModel.scannedProduct {
                Text("\(viewModel.selectedStatus.displayName) report for \(product.name) has been recorded.")
                    .multilineTextAlignment(.center)
                    .foregroundColor(BrainStoreColors.textSecondary)
                    .padding(.horizontal)
            }
            Button("Scan Another Item") {
                viewModel.reset()
                scannedCode = nil
            }
            .buttonStyle(.borderedProminent)
            .tint(BrainStoreColors.primary)
            Spacer()
        }
    }

    // MARK: - Error View

    private func errorView(message: String) -> some View {
        VStack(spacing: BrainStoreSpacing.large) {
            Spacer()
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            Text("Something went wrong")
                .font(.title2.bold())
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundColor(BrainStoreColors.textSecondary)
                .padding(.horizontal)
            Button("Try Again") {
                viewModel.reset()
                scannedCode = nil
            }
            .buttonStyle(.borderedProminent)
            .tint(BrainStoreColors.primary)
            Spacer()
        }
    }
}
