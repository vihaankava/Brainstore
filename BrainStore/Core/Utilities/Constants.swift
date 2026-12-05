import Foundation

enum Constants {
    enum Firestore {
        static let products = "products"
        static let stockReports = "stock_reports"
        static let alerts = "alerts"
        static let orders = "orders"
        static let conversations = "conversations"
        static let suppliers = "suppliers"
        static let storeConfig = "store_config"
    }

    enum Gemini {
        static let apiKey = Bundle.main.object(forInfoDictionaryKey: "GEMINI_API_KEY") as? String ?? ""
        static let modelName = "gemini-3.5-flash-lite"
    }

    enum Store {
        static let name = "BrainStore Demo Store"
        static let supplierEmail = "orders@supplier.com"
        static let supplierName = "Ace Hardware Supply Co."
        static let location = "Chicago, IL"
        static let latitude: Double = 41.85
        static let longitude: Double = -87.65
        static let defaultSupplierId = "default_supplier"
    }
}
