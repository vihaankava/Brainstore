import Foundation
import Combine

@MainActor
class ItemLocatorViewModel: ObservableObject {
    @Published var searchQuery: String = ""
    @Published var results: [Product] = []
    @Published var isLoading: Bool = false

    private var allProducts: [Product] = []
    private let firestoreService: FirestoreService
    private var searchTask: Task<Void, Never>?

    init(firestoreService: FirestoreService) {
        self.firestoreService = firestoreService
    }

    func loadProducts() async {
        guard allProducts.isEmpty else { return }
        isLoading = true
        do {
            allProducts = try await firestoreService.fetchProducts()
            results = allProducts
        } catch {
            print("ItemLocator load error: \(error)")
        }
        isLoading = false
    }

    func search() {
        searchTask?.cancel()
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000) // 300ms debounce
            guard !Task.isCancelled else { return }

            let query = searchQuery.lowercased().trimmingCharacters(in: .whitespaces)
            if query.isEmpty {
                results = allProducts
            } else {
                results = allProducts.filter {
                    $0.name.lowercased().contains(query) ||
                    $0.category.rawValue.contains(query) ||
                    $0.aisle.lowercased().contains(query)
                }
            }
        }
    }
}
