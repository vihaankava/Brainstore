import Foundation
import FirebaseFirestore

struct Conversation: Identifiable, Codable {
    @DocumentID var id: String?
    var interface: ConversationInterface
    var messages: [ConversationMessage]
    var summary: String
    var projectType: String?
    var productsRecommended: [String]
    var productsRequestedNotCarried: [String]
    var timestamp: Date

    enum CodingKeys: String, CodingKey {
        case id
        case interface = "interface"
        case messages, summary, projectType
        case productsRecommended, productsRequestedNotCarried, timestamp
    }
}

struct ConversationMessage: Codable, Identifiable {
    var id: String
    var role: MessageRole
    var content: String
    var timestamp: Date

    init(id: String = UUID().uuidString, role: MessageRole, content: String, timestamp: Date = Date()) {
        self.id = id
        self.role = role
        self.content = content
        self.timestamp = timestamp
    }
}

enum MessageRole: String, Codable {
    case user, assistant
}

enum ConversationInterface: String, Codable {
    case customer, staff
}
