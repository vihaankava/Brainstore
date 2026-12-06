import Foundation
import FirebaseFirestore

struct Order: Identifiable, Codable {
    @DocumentID var id: String?
    var supplierId: String
    var items: [OrderItem]
    var emailDraft: String
    var state: OrderState
    var createdBy: String
    var createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id
        case supplierId, items, emailDraft, state, createdBy, createdAt
    }
}

struct OrderItem: Codable, Identifiable {
    var id: String { productId }
    var productId: String
    var productName: String
    var quantity: Int
    var reasoning: String
}

enum OrderState: String, Codable {
    case draft, sent
}

struct OrderRecommendation {
    var items: [OrderItem]
    var emailDraft: String
    var reasoning: String
    var emailSubject: String = ""
}
