import SwiftUI

struct BrainStoreColors {
    static let primary = Color(red: 0.10, green: 0.25, blue: 0.50)   // Dark hardware blue
    static let accent = Color(red: 0.95, green: 0.50, blue: 0.10)    // Orange
    static let background = Color(.systemBackground)
    static let secondaryBackground = Color(.secondarySystemBackground)
    static let success = Color.green
    static let warning = Color.orange
    static let error = Color.red
    static let textPrimary = Color(.label)
    static let textSecondary = Color(.secondaryLabel)

    static func stockColor(stockCount: Int, threshold: Int) -> Color {
        if stockCount == 0 { return .red }
        if stockCount <= threshold { return .orange }
        return .green
    }

    static func priorityColor(_ priority: AlertPriority) -> Color {
        switch priority {
        case .high: return .red
        case .medium: return .orange
        case .low: return .yellow
        }
    }
}
