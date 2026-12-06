import Foundation
import FirebaseFirestore
import Combine

@MainActor
class FirestoreService: ObservableObject {
    private let db = Firestore.firestore()

    // MARK: - Products

    func fetchProducts() async throws -> [Product] {
        let snapshot = try await db.collection(Constants.Firestore.products).getDocuments()
        return snapshot.documents.compactMap { try? $0.data(as: Product.self) }
    }

    func fetchProduct(id: String) async throws -> Product {
        let doc = try await db.collection(Constants.Firestore.products).document(id).getDocument()
        guard let product = try? doc.data(as: Product.self) else {
            throw FirestoreError.notFound
        }
        return product
    }

    func isProductsCatalogEmpty() async throws -> Bool {
        let snapshot = try await db.collection(Constants.Firestore.products).limit(to: 1).getDocuments()
        return snapshot.isEmpty
    }

    func addProduct(_ product: Product) async throws {
        try db.collection(Constants.Firestore.products).addDocument(from: product)
    }

    func updateProductStock(productId: String, stock: Int) async throws {
        try await db.collection(Constants.Firestore.products).document(productId)
            .updateData(["stockCount": stock, "updatedAt": Timestamp(date: Date())])
    }

    func updateProductThreshold(productId: String, threshold: Int) async throws {
        try await db.collection(Constants.Firestore.products).document(productId)
            .updateData(["reorderThreshold": threshold, "updatedAt": Timestamp(date: Date())])
    }

    // MARK: - Stock Reports

    func createStockReport(_ report: StockReport) async throws {
        try db.collection(Constants.Firestore.stockReports).addDocument(from: report)
    }

    func fetchRecentStockReports(limit: Int = 20) async throws -> [StockReport] {
        let snapshot = try await db.collection(Constants.Firestore.stockReports)
            .order(by: "timestamp", descending: true)
            .limit(to: limit)
            .getDocuments()
        return snapshot.documents.compactMap { try? $0.data(as: StockReport.self) }
    }

    // MARK: - Alerts

    func fetchAlerts(state: AlertState? = nil) async throws -> [StoreAlert] {
        var query: Query = db.collection(Constants.Firestore.alerts)
        if let state = state {
            query = query.whereField("state", isEqualTo: state.rawValue)
        }
        // No server-side orderBy: combining it with a filter would need a composite index.
        let snapshot = try await query.getDocuments()
        return snapshot.documents
            .compactMap { try? $0.data(as: StoreAlert.self) }
            .sorted { $0.createdAt > $1.createdAt }
    }

    func createAlert(_ alert: StoreAlert) async throws {
        try db.collection(Constants.Firestore.alerts).addDocument(from: alert)
    }

    func updateAlertState(alertId: String, newState: AlertState) async throws {
        var updates: [String: Any] = ["state": newState.rawValue]
        if newState == .resolved || newState == .ordered {
            updates["resolvedAt"] = Timestamp(date: Date())
        }
        try await db.collection(Constants.Firestore.alerts).document(alertId).updateData(updates)
    }

    /// Closes every open alert for a product, e.g. after the owner restocks it.
    func resolveOpenAlerts(forProduct productId: String) async throws {
        let snapshot = try await db.collection(Constants.Firestore.alerts)
            .whereField("productId", isEqualTo: productId)
            .whereField("state", isEqualTo: AlertState.open.rawValue)
            .getDocuments()
        for doc in snapshot.documents {
            try await doc.reference.updateData([
                "state": AlertState.resolved.rawValue,
                "resolvedAt": Timestamp(date: Date())
            ])
        }
    }

    func alertExistsForProduct(productId: String) async throws -> Bool {
        let snapshot = try await db.collection(Constants.Firestore.alerts)
            .whereField("productId", isEqualTo: productId)
            .whereField("state", isEqualTo: AlertState.open.rawValue)
            .limit(to: 1)
            .getDocuments()
        return !snapshot.isEmpty
    }

    // MARK: - Orders

    func createOrder(_ order: Order) async throws {
        try db.collection(Constants.Firestore.orders).addDocument(from: order)
    }

    // MARK: - Conversations

    func logConversation(_ conversation: Conversation) async throws {
        try db.collection(Constants.Firestore.conversations).addDocument(from: conversation)
    }

    func logFeedback(_ data: [String: Any]) async throws {
        try await db.collection("feedback").addDocument(data: data)
    }

    func fetchRecentConversations(days: Int = 7) async throws -> [Conversation] {
        let cutoff = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        let snapshot = try await db.collection(Constants.Firestore.conversations)
            .whereField("timestamp", isGreaterThan: Timestamp(date: cutoff))
            .order(by: "timestamp", descending: true)
            .getDocuments()
        return snapshot.documents.compactMap { try? $0.data(as: Conversation.self) }
    }

    func fetchOverstockReports() async throws -> [StockReport] {
        let snapshot = try await db.collection(Constants.Firestore.stockReports)
            .whereField("status", in: ["overstock", "notMoving"])
            .getDocuments()
        return snapshot.documents
            .compactMap { try? $0.data(as: StockReport.self) }
            .sorted { $0.timestamp > $1.timestamp }
    }

    // MARK: - Real-Time Listener

    func observeOpenAlerts(onChange: @escaping ([StoreAlert]) -> Void) -> ListenerRegistration {
        return db.collection(Constants.Firestore.alerts)
            .whereField("state", isEqualTo: AlertState.open.rawValue)
            .addSnapshotListener { snapshot, error in
                if let error = error {
                    print("Alert listener error: \(error.localizedDescription)")
                    return
                }
                guard let documents = snapshot?.documents else { return }
                let alerts = documents
                    .compactMap { try? $0.data(as: StoreAlert.self) }
                    .sorted { $0.createdAt > $1.createdAt }
                onChange(alerts)
            }
    }
}

enum FirestoreError: LocalizedError {
    case notFound
    case encodingFailed

    var errorDescription: String? {
        switch self {
        case .notFound: return "The requested item was not found."
        case .encodingFailed: return "Failed to encode the data."
        }
    }
}
