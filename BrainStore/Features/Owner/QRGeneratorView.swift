import SwiftUI

struct QRGeneratorView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @State private var products: [Product] = []
    @State private var selectedProduct: Product?
    @State private var searchQuery = ""
    @State private var isLoading = false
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
                    qrDetailView(for: product)
                } else {
                    productListView
                }
            }
            .navigationTitle("QR Generator")
            .searchable(text: $searchQuery, prompt: "Search products...")
            .task {
                isLoading = true
                products = (try? await firestoreService.fetchProducts()) ?? []
                isLoading = false
            }
        }
    }

    private var productListView: some View {
        List(filteredProducts) { product in
            Button {
                selectedProduct = product
            } label: {
                HStack {
                    VStack(alignment: .leading) {
                        Text(product.name).font(.headline).foregroundColor(.primary)
                        Text(product.locationDescription).font(.caption).foregroundColor(BrainStoreColors.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "qrcode").foregroundColor(BrainStoreColors.primary)
                }
            }
        }
    }

    private func qrDetailView(for product: Product) -> some View {
        VStack(spacing: BrainStoreSpacing.large) {
            Button("← Back to Products") { selectedProduct = nil }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)

            if let productId = product.id,
               let qrImage = qrService.generateQRCode(for: productId, size: CGSize(width: 220, height: 220)) {
                Image(uiImage: qrImage)
                    .interpolation(.none)
                    .resizable()
                    .frame(width: 220, height: 220)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(BrainStoreSpacing.cornerRadius)
                    .shadow(radius: 4)

                VStack(spacing: 4) {
                    Text(product.name).font(.headline).multilineTextAlignment(.center)
                    Text(product.locationDescription).font(.subheadline).foregroundColor(BrainStoreColors.textSecondary)
                    Text(product.formattedPrice).font(.subheadline).foregroundColor(BrainStoreColors.primary)
                }

                ShareLink(
                    item: Image(uiImage: qrImage),
                    preview: SharePreview("\(product.name) QR Code", image: Image(uiImage: qrImage))
                ) {
                    Label("Share / Print QR Code", systemImage: "square.and.arrow.up")
                        .frame(maxWidth: .infinity)
                        .frame(height: BrainStoreSpacing.minTapTarget)
                }
                .buttonStyle(.borderedProminent)
                .tint(BrainStoreColors.primary)
                .padding(.horizontal)
            }
            Spacer()
        }
        .padding(.top)
    }
}
