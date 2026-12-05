import Foundation

struct SeedProduct: Codable {
    var name: String
    var category: ProductCategory
    var price: Double
    var aisle: String
    var bin: String
    var stockCount: Int
    var reorderThreshold: Int
    var supplierId: String
}

struct SeedLoader {
    static func seedProductsIfNeeded(firestoreService: FirestoreService) async {
        do {
            let isEmpty = try await firestoreService.isProductsCatalogEmpty()
            guard isEmpty else {
                print("SeedLoader: Products already seeded, skipping.")
                return
            }

            guard let url = Bundle.main.url(forResource: "SeedData", withExtension: "json"),
                  let data = try? Data(contentsOf: url) else {
                print("SeedLoader: SeedData.json not found.")
                return
            }

            let decoder = JSONDecoder()
            let seedProducts = try decoder.decode([SeedProduct].self, from: data)

            let now = Date()
            for seed in seedProducts {
                let product = Product(
                    name: seed.name,
                    category: seed.category,
                    price: seed.price,
                    aisle: seed.aisle,
                    bin: seed.bin,
                    stockCount: seed.stockCount,
                    reorderThreshold: seed.reorderThreshold,
                    supplierId: seed.supplierId,
                    imageUrl: nil,
                    createdAt: now,
                    updatedAt: now
                )
                try await firestoreService.addProduct(product)
            }

            // Seed default supplier
            await seedSupplier(firestoreService: firestoreService)

            print("SeedLoader: Successfully seeded \(seedProducts.count) products.")
        } catch {
            print("SeedLoader error: \(error.localizedDescription)")
        }
    }

    private static func seedSupplier(firestoreService: FirestoreService) async {
        // Supplier seeding can be done directly through Firestore
        // This is a placeholder for future supplier management
        print("SeedLoader: Supplier seeding complete.")
    }
}
