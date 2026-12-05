import SwiftUI

struct ScannerView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @EnvironmentObject var authService: AuthService
    @StateObject private var viewModel: ScannerViewModel
    @State private var scannedCode: String?
    @State private var isCameraActive = true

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
                case .scanning, .idle:
                    scanningView
                case .found:
                    productFoundView
                case .submitting:
                    LoadingView(message: "Submitting report…")
                case .success:
                    successView
                case .error(let message):
                    errorView(message: message)
                }
            }
            .navigationTitle("Scanner")
            .screenBackground()
            .roleSwitcher()
            .navigationBarTitleDisplayMode(.inline)
        }
        .onChange(of: scannedCode) { code in
            if let code = code {
                isCameraActive = false
                Task { await viewModel.handleScannedCode(code) }
            }
        }
    }

    // MARK: - Scanning View

    private var scanningView: some View {
        ZStack {
            // Camera feed
            CameraPreview(scannedCode: $scannedCode, isActive: isCameraActive)
                .ignoresSafeArea()

            // Dimmed overlay with cutout effect
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .mask(
                    Rectangle()
                        .ignoresSafeArea()
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .frame(width: 240, height: 240)
                                .blendMode(.destinationOut)
                        )
                )

            // Reticle
            VStack(spacing: BrainStoreSpacing.large) {
                Spacer()

                VStack(spacing: BrainStoreSpacing.medium) {
                    // Corner markers
                    ZStack {
                        // Clear window
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(Color.clear, lineWidth: 0)
                            .frame(width: 240, height: 240)

                        // Corner L-shapes
                        ForEach(0..<4, id: \.self) { corner in
                            CornerMarker(corner: corner)
                        }
                    }
                    .frame(width: 240, height: 240)

                    Text("Point at a BrainStore QR code")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, BrainStoreSpacing.medium)
                        .padding(.vertical, BrainStoreSpacing.small)
                        .background(Color.black.opacity(0.5))
                        .cornerRadius(BrainStoreSpacing.cornerRadiusSmall)
                }

                Spacer()
            }
        }
        .onAppear { isCameraActive = true }
    }

    // MARK: - Product Found View

    private var productFoundView: some View {
        ScrollView {
            VStack(spacing: BrainStoreSpacing.sectionSpacing) {
                if let product = viewModel.scannedProduct {

                    // Product card
                    ProductCard(product: product)
                        .padding(.horizontal)

                    // Status selector
                    VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
                        HStack {
                            Image(systemName: "square.and.pencil")
                                .foregroundColor(BrainStoreColors.primary)
                            Text("Report Stock Status")
                                .font(.headline)
                        }
                        .padding(.horizontal)

                        VStack(spacing: 0) {
                            ForEach(Array(StockStatus.allCases.enumerated()), id: \.element) { index, status in
                                statusRow(status: status)
                                if index < StockStatus.allCases.count - 1 {
                                    Divider().padding(.leading, 56)
                                }
                            }
                        }
                        .background(BrainStoreColors.cardBackground)
                        .cornerRadius(BrainStoreSpacing.cornerRadius)
                        .overlay(
                            RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius)
                                .stroke(BrainStoreColors.border, lineWidth: 1)
                        )
                        .padding(.horizontal)
                    }

                    // Conditional inputs
                    if viewModel.selectedStatus == .low {
                        VStack(alignment: .leading, spacing: 6) {
                            Label("Current count (required)", systemImage: "number.circle")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(BrainStoreColors.textSecondary)
                            TextField("Enter current count", text: $viewModel.countInput)
                                .keyboardType(.numberPad)
                                .padding(BrainStoreSpacing.medium)
                                .background(BrainStoreColors.secondaryBackground)
                                .cornerRadius(BrainStoreSpacing.cornerRadius)
                                .overlay(
                                    RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius)
                                        .stroke(BrainStoreColors.border, lineWidth: 1)
                                )
                        }
                        .padding(.horizontal)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Label("Notes (optional)", systemImage: "note.text")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(BrainStoreColors.textSecondary)
                        TextField("Add any notes…", text: $viewModel.notesInput)
                            .padding(BrainStoreSpacing.medium)
                            .background(BrainStoreColors.secondaryBackground)
                            .cornerRadius(BrainStoreSpacing.cornerRadius)
                            .overlay(
                                RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius)
                                    .stroke(BrainStoreColors.border, lineWidth: 1)
                            )
                    }
                    .padding(.horizontal)

                    // Submit button
                    Button {
                        Task { await viewModel.submitStockReport() }
                    } label: {
                        Label("Submit Report", systemImage: "checkmark.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                (viewModel.selectedStatus == .low && viewModel.countInput.isEmpty)
                                ? AnyShapeStyle(Color(.systemGray4))
                                : AnyShapeStyle(BrainStoreColors.primaryGradient)
                            )
                            .foregroundColor(.white)
                            .cornerRadius(BrainStoreSpacing.cornerRadius)
                    }
                    .disabled(viewModel.selectedStatus == .low && viewModel.countInput.isEmpty)
                    .padding(.horizontal)

                    Button {
                        viewModel.reset()
                        scannedCode = nil
                        isCameraActive = true
                    } label: {
                        Label("Scan a Different Item", systemImage: "arrow.counterclockwise")
                            .font(.subheadline)
                            .foregroundColor(BrainStoreColors.textSecondary)
                    }
                }
            }
            .padding(.vertical)
        }
    }

    private func statusRow(status: StockStatus) -> some View {
        Button {
            viewModel.selectedStatus = status
        } label: {
            HStack(spacing: BrainStoreSpacing.medium) {
                // Status icon badge
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(statusColor(status).opacity(0.12))
                        .frame(width: 36, height: 36)
                    Image(systemName: status.icon)
                        .font(.system(size: 16))
                        .foregroundColor(statusColor(status))
                }

                Text(status.displayName)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(BrainStoreColors.textPrimary)

                Spacer()

                Image(systemName: viewModel.selectedStatus == status
                      ? "checkmark.circle.fill"
                      : "circle")
                    .foregroundColor(viewModel.selectedStatus == status
                                     ? BrainStoreColors.primary
                                     : BrainStoreColors.border)
                    .font(.system(size: 20))
            }
            .padding(.horizontal, BrainStoreSpacing.medium)
            .padding(.vertical, BrainStoreSpacing.small + 2)
        }
        .buttonStyle(.plain)
    }

    private func statusColor(_ status: StockStatus) -> Color {
        switch status {
        case .low:       return BrainStoreColors.error
        case .overstock: return BrainStoreColors.warning
        case .notMoving: return BrainStoreColors.info
        case .damaged:   return BrainStoreColors.error
        case .misplaced: return BrainStoreColors.amber
        }
    }

    // MARK: - Success View

    private var successView: some View {
        VStack(spacing: BrainStoreSpacing.large) {
            Spacer()

            ZStack {
                Circle()
                    .fill(BrainStoreColors.success.opacity(0.12))
                    .frame(width: 100, height: 100)
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 56))
                    .foregroundColor(BrainStoreColors.success)
            }

            VStack(spacing: 8) {
                Text("Report Submitted")
                    .font(.title2.bold())
                if let product = viewModel.scannedProduct {
                    Text("\(viewModel.selectedStatus.displayName) reported for \(product.name).")
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            }

            Button {
                viewModel.reset()
                scannedCode = nil
                isCameraActive = true
            } label: {
                Label("Scan Another Item", systemImage: "barcode.viewfinder")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
            }
            .buttonStyle(.borderedProminent)
            .tint(BrainStoreColors.primary)
            .padding(.horizontal, BrainStoreSpacing.large)

            Spacer()
        }
    }

    // MARK: - Error View

    private func errorView(message: String) -> some View {
        VStack(spacing: BrainStoreSpacing.large) {
            Spacer()

            ZStack {
                Circle()
                    .fill(BrainStoreColors.warning.opacity(0.12))
                    .frame(width: 100, height: 100)
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(BrainStoreColors.warning)
            }

            VStack(spacing: 8) {
                Text("Scan Failed")
                    .font(.title2.bold())
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Button {
                viewModel.reset()
                scannedCode = nil
                isCameraActive = true
            } label: {
                Label("Try Again", systemImage: "arrow.counterclockwise")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
            }
            .buttonStyle(.borderedProminent)
            .tint(BrainStoreColors.primary)
            .padding(.horizontal, BrainStoreSpacing.large)

            Spacer()
        }
    }
}

// MARK: - Corner Marker for reticle

struct CornerMarker: View {
    let corner: Int
    let length: CGFloat = 24
    let thickness: CGFloat = 3

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            Path { path in
                let (x, y, hDir, vDir): (CGFloat, CGFloat, CGFloat, CGFloat)
                switch corner {
                case 0: (x, y, hDir, vDir) = (0, 0, 1, 1)
                case 1: (x, y, hDir, vDir) = (w, 0, -1, 1)
                case 2: (x, y, hDir, vDir) = (0, h, 1, -1)
                default: (x, y, hDir, vDir) = (w, h, -1, -1)
                }
                path.move(to: CGPoint(x: x + hDir * length, y: y))
                path.addLine(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x, y: y + vDir * length))
            }
            .stroke(Color.white, style: StrokeStyle(lineWidth: thickness, lineCap: .round))
        }
    }
}
