import SwiftUI

struct AddProductView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var category: ProductCategory = .plumbing
    @State private var price = ""
    @State private var aisle = ""
    @State private var bin = ""
    @State private var stockCount = ""
    @State private var reorderThreshold = ""
    @State private var isSaving = false
    @State private var errorMessage: String?
    @State private var saved = false

    private var isValid: Bool {
        !name.isEmpty && !price.isEmpty && !aisle.isEmpty &&
        !bin.isEmpty && !stockCount.isEmpty && !reorderThreshold.isEmpty &&
        Double(price) != nil && Int(stockCount) != nil && Int(reorderThreshold) != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                // Product info
                Section {
                    TextField("Product name", text: $name)
                    Picker("Category", selection: $category) {
                        ForEach(ProductCategory.allCases, id: \.self) { cat in
                            Label(cat.displayName, systemImage: cat.icon).tag(cat)
                        }
                    }
                } header: {
                    Text("Product Details")
                }

                // Location
                Section {
                    HStack {
                        Text("Aisle")
                        Spacer()
                        TextField("e.g. 7", text: $aisle)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numberPad)
                    }
                    HStack {
                        Text("Bin")
                        Spacer()
                        TextField("e.g. B", text: $bin)
                            .multilineTextAlignment(.trailing)
                            .textInputAutocapitalization(.characters)
                    }
                } header: {
                    Text("Store Location")
                }

                // Pricing & stock
                Section {
                    HStack {
                        Text("Price ($)")
                        Spacer()
                        TextField("0.00", text: $price)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                    }
                    HStack {
                        Text("Current Stock")
                        Spacer()
                        TextField("0", text: $stockCount)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numberPad)
                    }
                    HStack {
                        Text("Reorder Threshold")
                        Spacer()
                        TextField("5", text: $reorderThreshold)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.numberPad)
                    }
                } header: {
                    Text("Pricing & Inventory")
                } footer: {
                    Text("An alert fires when stock drops to or below the reorder threshold.")
                }

                if let error = errorMessage {
                    Section {
                        Text(error)
                            .foregroundColor(BrainStoreColors.error)
                            .font(.caption)
                    }
                }
            }
            .navigationTitle("Add Product")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await saveProduct() }
                    } label: {
                        if isSaving {
                            ProgressView().scaleEffect(0.8)
                        } else {
                            Text("Save").fontWeight(.semibold)
                        }
                    }
                    .disabled(!isValid || isSaving)
                }
            }
            .alert("Product Added", isPresented: $saved) {
                Button("Add Another") {
                    clearForm()
                }
                Button("Done") { dismiss() }
            } message: {
                Text("\(name) has been added to the catalog. A QR code is now available.")
            }
        }
    }

    private func saveProduct() async {
        isSaving = true
        errorMessage = nil

        let product = Product(
            name: name.trimmingCharacters(in: .whitespaces),
            category: category,
            price: Double(price) ?? 0,
            aisle: aisle.trimmingCharacters(in: .whitespaces),
            bin: bin.uppercased().trimmingCharacters(in: .whitespaces),
            stockCount: Int(stockCount) ?? 0,
            reorderThreshold: Int(reorderThreshold) ?? 5,
            supplierId: Constants.Store.defaultSupplierId,
            imageUrl: nil,
            createdAt: Date(),
            updatedAt: Date()
        )

        do {
            try await firestoreService.addProduct(product)
            saved = true
        } catch {
            errorMessage = "Failed to save product: \(error.localizedDescription)"
        }

        isSaving = false
    }

    private func clearForm() {
        name = ""
        price = ""
        aisle = ""
        bin = ""
        stockCount = ""
        reorderThreshold = ""
        errorMessage = nil
        saved = false
    }
}
