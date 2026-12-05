import SwiftUI

struct BrainStoreColors {
    // Brand
    static let primary      = Color(red: 0.08, green: 0.22, blue: 0.45)   // Deep navy blue
    static let accent       = Color(red: 0.93, green: 0.45, blue: 0.08)   // Hardware orange
    static let accentGreen  = Color(red: 0.18, green: 0.65, blue: 0.42)   // Success green

    // Backgrounds
    static let background          = Color(.systemBackground)
    static let secondaryBackground = Color(.secondarySystemBackground)
    static let tertiaryBackground  = Color(.tertiarySystemBackground)
    static let cardBackground      = Color(.systemBackground)

    // Text
    static let textPrimary   = Color(.label)
    static let textSecondary = Color(.secondaryLabel)
    static let textTertiary  = Color(.tertiaryLabel)

    // Semantic
    static let success = Color(red: 0.18, green: 0.65, blue: 0.42)
    static let warning = Color(red: 0.93, green: 0.65, blue: 0.08)
    static let error   = Color(red: 0.85, green: 0.22, blue: 0.18)
    static let info    = Color(red: 0.20, green: 0.50, blue: 0.85)

    static func stockColor(stockCount: Int, threshold: Int) -> Color {
        if stockCount == 0 { return error }
        if stockCount <= threshold { return warning }
        return success
    }

    static func priorityColor(_ priority: AlertPriority) -> Color {
        switch priority {
        case .high:   return error
        case .medium: return warning
        case .low:    return info
        }
    }
}
