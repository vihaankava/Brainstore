import SwiftUI

struct QRGeneratorView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @State private var products: [Product] = []
    @State private var selectedProduct: Product?
    @State private var searchQuery = ""
    @State private var isLoading = false
    @State private var showAddProduct = false
    @State private var showAppDownloadQR = false
    @State private var allLabelsURL: URL?
    private let qrService = QRService()

    var filteredProducts: [Product] {
        if searchQuery.isEmpty { return products }
        return products.filter { $0.name.lowercased().contains(searchQuery.lowercased()) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    LoadingView(message: "Loading products...")
                } else if let product = selectedProduct {
                    productDetailView(for: product)
                } else {
                    productListView
                }
            }
            .navigationTitle("Catalog & QR Codes")
            .roleSwitcher()
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchQuery, prompt: "Search products...")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button {
                            showAddProduct = true
                        } label: {
                            Label("Add New Product", systemImage: "plus.circle.fill")
                        }
                        Button {
                            showAppDownloadQR = true
                        } label: {
                            Label("App Download QR", systemImage: "arrow.down.app.fill")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .task {
                await loadProducts()
            }
            .sheet(isPresented: $showAddProduct) {
                AddProductView()
                    .onDisappear { Task { await loadProducts() } }
            }
            .sheet(isPresented: $showAppDownloadQR) {
                AppDownloadQRView()
            }
        }
    }

    private func loadProducts() async {
        isLoading = true
        products = (try? await firestoreService.fetchProducts()) ?? []
        products.sort { $0.name < $1.name }
        allLabelsURL = qrService.generateLabelSheetPDF(for: products)
        isLoading = false
    }

    // MARK: - Product List

    private var productListView: some View {
        List {
            if let url = allLabelsURL {
                Section {
                    ShareLink(item: url) {
                        HStack(spacing: BrainStoreSpacing.medium) {
                            IconBadge(systemName: "printer.fill", color: AppRole.owner.color, size: 40)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Print all labels")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(BrainStoreColors.textPrimary)
                                Text("2 × 2 inch labels, 20 per page")
                                    .font(.caption)
                                    .foregroundColor(BrainStoreColors.textSecondary)
                            }
                            Spacer()
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(AppRole.owner.color)
                        }
                        .frame(minHeight: BrainStoreSpacing.minTapTarget)
                    }
                }
            }

            // Group by category
            ForEach(ProductCategory.allCases, id: \.self) { category in
                let categoryProducts = filteredProducts.filter { $0.category == category }
                if !categoryProducts.isEmpty {
                    Section {
                        ForEach(categoryProducts) { product in
                            Button { selectedProduct = product } label: {
                                productRow(product)
                            }
                            .buttonStyle(.plain)
                        }
                    } header: {
                        Label(category.displayName, systemImage: category.icon)
                            .foregroundColor(BrainStoreColors.categoryColor(category))
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .screenBackground()
    }

    private func productRow(_ product: Product) -> some View {
        HStack(spacing: BrainStoreSpacing.medium) {
            VStack(alignment: .leading, spacing: 3) {
                Text(product.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(BrainStoreColors.textPrimary)
                    .lineLimit(2)
                HStack(spacing: 6) {
                    Text(product.locationDescription)
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                    Text("·")
                        .foregroundColor(BrainStoreColors.textSecondary)
                        .font(.caption)
                    Text(product.formattedPrice)
                        .font(.caption.weight(.semibold))
                        .foregroundColor(BrainStoreColors.primary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Image(systemName: "qrcode")
                    .font(.system(size: 18))
                    .foregroundColor(BrainStoreColors.primary)
                HStack(spacing: 3) {
                    Circle()
                        .fill(BrainStoreColors.stockColor(stockCount: product.stockCount, threshold: product.reorderThreshold))
                        .frame(width: 7, height: 7)
                    Text("\(product.stockCount)")
                        .font(.caption2)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Product Detail + QR + Threshold Editor

    private func productDetailView(for product: Product) -> some View {
        ProductQRDetailView(product: product, onBack: {
            selectedProduct = nil
            Task { await loadProducts() }
        })
    }
}

// MARK: - Product QR Detail View (with threshold editing)

struct ProductQRDetailView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    let product: Product
    let onBack: () -> Void

    @State private var editedThreshold: String = ""
    @State private var isSavingThreshold = false
    @State private var thresholdSaved = false
    @State private var isSuggestingThreshold = false
    @State private var labelImage: UIImage?
    @State private var labelURL: URL?
    private let qrService = QRService()

    var body: some View {
        ScrollView {
            VStack(spacing: BrainStoreSpacing.large) {
                // Back button
                Button {
                    onBack()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("All Products")
                    }
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.primary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)

                // QR Label (2x2 inch)
                if let qrImage = labelImage {
                    VStack(spacing: BrainStoreSpacing.medium) {
                        Image(uiImage: qrImage)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            .shadow(color: Color.black.opacity(0.12), radius: 12)
                            .accessibilityLabel("QR label preview for \(product.name)")

                        Text("Prints at exactly 2 × 2 inches")
                            .font(.caption)
                            .foregroundColor(BrainStoreColors.textSecondary)

                        VStack(spacing: 4) {
                            Text(product.name)
                                .font(.title3.bold())
                                .multilineTextAlignment(.center)
                            Text(product.locationDescription)
                                .font(.subheadline)
                                .foregroundColor(BrainStoreColors.textSecondary)
                            Text(product.formattedPrice)
                                .font(.headline)
                                .foregroundColor(BrainStoreColors.accentDeep)
                        }

                        if let url = labelURL {
                            ShareLink(item: url) {
                                Label("Print / Share 2×2 Label", systemImage: "printer.fill")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(AppRole.owner.gradient)
                                    .foregroundColor(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius, style: .continuous))
                            }
                            .padding(.horizontal)
                        }
                    }
                }

                Divider().padding(.horizontal)

                // Threshold editor (#4)
                VStack(alignment: .leading, spacing: BrainStoreSpacing.medium) {
                    HStack {
                        Image(systemName: "slider.horizontal.3")
                            .foregroundColor(BrainStoreColors.primary)
                        Text("Reorder Threshold")
                            .font(.headline)
                    }
                    .padding(.horizontal)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Current stock: **\(product.stockCount)** units")
                            .font(.subheadline)
                        Text("An alert fires when stock drops to or below this number.")
                            .font(.caption)
                            .foregroundColor(BrainStoreColors.textSecondary)

                        HStack(spacing: BrainStoreSpacing.medium) {
                            TextField("Threshold", text: $editedThreshold)
                                .keyboardType(.numberPad)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 90)

                            Button {
                                Task { await saveThreshold() }
                            } label: {
                                Group {
                                    if isSavingThreshold {
                                        ProgressView().scaleEffect(0.8)
                                    } else if thresholdSaved {
                                        Label("Saved", systemImage: "checkmark")
                                    } else {
                                        Text("Update")
                                    }
                                }
                                .frame(width: 90)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(thresholdSaved ? .green : BrainStoreColors.primary)
                            .disabled(editedThreshold.isEmpty || isSavingThreshold || Int(editedThreshold) == nil)
                        }

                        // AI suggestion button (#6)
                        Button {
                            Task { await suggestThreshold() }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "sparkles")
                                    .font(.caption)
                                Text(isSuggestingThreshold ? "Calculating…" : "Suggest smart threshold with AI")
                                    .font(.caption)
                                if isSuggestingThreshold { ProgressView().scaleEffect(0.6) }
                            }
                            .foregroundColor(BrainStoreColors.primary)
                        }
                        .disabled(isSuggestingThreshold)
                    }
                    .padding(BrainStoreSpacing.medium)
                    .background(BrainStoreColors.secondaryBackground)
                    .cornerRadius(BrainStoreSpacing.cornerRadius)
                    .padding(.horizontal)
                }

                Spacer(minLength: BrainStoreSpacing.large)
            }
            .padding(.vertical)
        }
        .onAppear {
            editedThreshold = "\(product.reorderThreshold)"
            labelImage = qrService.generateLabelQR(for: product)
            labelURL = qrService.generateLabelPDF(for: product)
        }
    }

    private func saveThreshold() async {
        guard let id = product.id, let newThreshold = Int(editedThreshold) else { return }
        isSavingThreshold = true
        do {
            try await firestoreService.updateProductThreshold(productId: id, threshold: newThreshold)
            thresholdSaved = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) { thresholdSaved = false }
        } catch {
            print("Threshold update error: \(error)")
        }
        isSavingThreshold = false
    }

    private func suggestThreshold() async {
        isSuggestingThreshold = true
        let gemini = GeminiService(firestoreService: firestoreService)
        let weather = try? await WeatherService().fetchForecast()
        let reports = (try? await firestoreService.fetchOverstockReports()) ?? []
        let productReports = reports.filter { $0.productId == product.id }
        if let suggested = try? await gemini.generateIntelligentThreshold(
            product: product,
            recentReports: productReports,
            forecast: weather
        ) {
            editedThreshold = "\(suggested)"
        }
        isSuggestingThreshold = false
    }
}

// MARK: - App Download QR View (#8)

struct AppDownloadQRView: View {
    @Environment(\.dismiss) var dismiss
    private let qrService = QRService()
    // Link to the GitHub repo as a stand-in until app is on App Store
    private let downloadURL = "https://github.com/vihaankava/Brainstore"

    var body: some View {
        NavigationStack {
            VStack(spacing: BrainStoreSpacing.large) {
                Spacer()

                Text("Scan to Download BrainStore")
                    .font(.title3.bold())
                    .multilineTextAlignment(.center)

                Text("Show this QR code to staff or display it at the counter.")
                    .font(.subheadline)
                    .foregroundColor(BrainStoreColors.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                if let qrImage = qrService.generateQRCode(for: downloadURL, size: CGSize(width: 220, height: 220)) {
                    Image(uiImage: qrImage)
                        .interpolation(.none)
                        .resizable()
                        .frame(width: 220, height: 220)
                        .padding(BrainStoreSpacing.large)
                        .background(Color.white)
                        .cornerRadius(BrainStoreSpacing.cornerRadius)
                        .shadow(color: Color.black.opacity(0.08), radius: 12)

                    ShareLink(
                        item: Image(uiImage: qrImage),
                        preview: SharePreview("BrainStore App Download QR", image: Image(uiImage: qrImage))
                    ) {
                        Label("Share QR Code", systemImage: "square.and.arrow.up")
                            .frame(maxWidth: .infinity)
                            .frame(height: BrainStoreSpacing.minTapTarget)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(BrainStoreColors.primary)
                    .padding(.horizontal)
                }

                Spacer()
            }
            .navigationTitle("App Download QR")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
