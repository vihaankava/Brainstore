import Foundation
import FirebaseFirestore

struct StoreAlert: Identifiable, Codable {
    @DocumentID var id: String?
    var productId: String
    var productName: String
    var type: AlertType
    var priority: AlertPriority
    var state: AlertState
    var stockCount: Int?
    var reorderThreshold: Int?
    var reportedBy: String?
    var createdAt: Date
    var resolvedAt: Date?

    enum CodingKeys: String, CodingKey {
        case id
        case productId, productName, type, priority, state
        case stockCount, reorderThreshold, reportedBy
        case createdAt, resolvedAt
    }

    var priorityColor: String {
        switch priority {
        case .high: return "red"
        case .medium: return "orange"
        case .low: return "yellow"
        }
    }
}

enum AlertType: String, Codable {
    case lowStock = "low_stock"
    case overstock
    case deadStock = "dead_stock"

    var displayName: String {
        switch self {
        case .lowStock: return "Low Stock"
        case .overstock: return "Overstock"
        case .deadStock: return "Dead Stock"
        }
    }
}

enum AlertPriority: String, Codable, Comparable {
    case high, medium, low

    static func < (lhs: AlertPriority, rhs: AlertPriority) -> Bool {
        let order: [AlertPriority] = [.high, .medium, .low]
        return order.firstIndex(of: lhs)! < order.firstIndex(of: rhs)!
    }
}

enum AlertState: String, Codable {
    case open, ordered, resolved
}
