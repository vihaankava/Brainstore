import Foundation
import FirebaseFirestore

struct StockReport: Identifiable, Codable {
    @DocumentID var id: String?
    var productId: String
    var status: StockStatus
    var count: Int?
    var notes: String?
    var reportedBy: String
    var timestamp: Date

    enum CodingKeys: String, CodingKey {
        case id
        case productId, status, count, notes, reportedBy, timestamp
    }
}

enum StockStatus: String, Codable, CaseIterable {
    case low
    case overstock
    case notMoving
    case damaged
    case misplaced

    var displayName: String {
        switch self {
        case .low: return "Low Stock"
        case .overstock: return "Overstock"
        case .notMoving: return "Not Moving"
        case .damaged: return "Damaged"
        case .misplaced: return "Misplaced"
        }
    }

    var icon: String {
        switch self {
        case .low: return "arrow.down.circle.fill"
        case .overstock: return "arrow.up.circle.fill"
        case .notMoving: return "clock.fill"
        case .damaged: return "exclamationmark.triangle.fill"
        case .misplaced: return "mappin.slash"
        }
    }

    var requiresCount: Bool {
        self == .low
    }
}
