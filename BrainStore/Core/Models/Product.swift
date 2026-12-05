import Foundation
import FirebaseFirestore

struct Product: Identifiable, Codable, Hashable {
    @DocumentID var id: String?
    var name: String
    var category: ProductCategory
    var price: Double
    var aisle: String
    var bin: String
    var stockCount: Int
    var reorderThreshold: Int
    var supplierId: String
    var imageUrl: String?
    var createdAt: Date
    var updatedAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case name, category, price, aisle, bin
        case stockCount, reorderThreshold, supplierId, imageUrl
        case createdAt, updatedAt
    }

    var isLowStock: Bool {
        stockCount <= reorderThreshold
    }

    var stockStatusColor: String {
        if stockCount == 0 { return "red" }
        if stockCount <= reorderThreshold { return "orange" }
        return "green"
    }

    var formattedPrice: String {
        String(format: "$%.2f", price)
    }

    var locationDescription: String {
        "Aisle \(aisle), Bin \(bin)"
    }
}

enum ProductCategory: String, Codable, CaseIterable, Hashable {
    case plumbing
    case electrical
    case fasteners
    case tools
    case paint
    case seasonal

    var displayName: String {
        switch self {
        case .plumbing: return "Plumbing"
        case .electrical: return "Electrical"
        case .fasteners: return "Fasteners"
        case .tools: return "Tools"
        case .paint: return "Paint"
        case .seasonal: return "Seasonal"
        }
    }

    var icon: String {
        switch self {
        case .plumbing: return "drop.fill"
        case .electrical: return "bolt.fill"
        case .fasteners: return "wrench.and.screwdriver.fill"
        case .tools: return "hammer.fill"
        case .paint: return "paintbrush.fill"
        case .seasonal: return "leaf.fill"
        }
    }
}
