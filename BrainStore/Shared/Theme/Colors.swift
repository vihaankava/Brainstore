import SwiftUI

// MARK: - Hardware Store Color Palette
// Inspired by real hardware store aesthetics: steel blues, safety oranges,
// toolbox reds, concrete greys, and workshop greens.

struct BrainStoreColors {

    // MARK: - Brand
    /// Deep steel blue — primary brand color, like a tool cabinet
    static let primary      = Color(red: 0.09, green: 0.22, blue: 0.42)
    /// Safety orange — accent, like a price tag or safety vest
    static let accent       = Color(red: 0.91, green: 0.44, blue: 0.07)
    /// Warm amber — secondary accent, like a work light
    static let amber        = Color(red: 0.95, green: 0.70, blue: 0.10)

    // MARK: - Semantic
    static let success      = Color(red: 0.16, green: 0.60, blue: 0.38)   // Safety green
    static let warning      = Color(red: 0.91, green: 0.60, blue: 0.07)   // Caution yellow-orange
    static let error        = Color(red: 0.80, green: 0.18, blue: 0.14)   // Alert red
    static let info         = Color(red: 0.18, green: 0.48, blue: 0.80)   // Blueprint blue

    // MARK: - Backgrounds
    static let background           = Color(.systemBackground)
    static let secondaryBackground  = Color(.secondarySystemBackground)
    static let tertiaryBackground   = Color(.tertiarySystemBackground)

    /// Subtle steel-tinted card background
    static let cardBackground       = Color(.systemBackground)
    /// Very light primary tint for section headers
    static let primaryTint          = Color(red: 0.09, green: 0.22, blue: 0.42).opacity(0.07)
    /// Very light accent tint
    static let accentTint           = Color(red: 0.91, green: 0.44, blue: 0.07).opacity(0.10)

    // MARK: - Text
    static let textPrimary          = Color(.label)
    static let textSecondary        = Color(.secondaryLabel)
    static let textTertiary         = Color(.tertiaryLabel)
    static let textOnPrimary        = Color.white
    static let textOnAccent         = Color.white

    // MARK: - Borders & Dividers
    static let border               = Color(.systemGray5)
    static let borderStrong         = Color(.systemGray3)

    // MARK: - Gradients
    static let primaryGradient = LinearGradient(
        colors: [Color(red: 0.09, green: 0.22, blue: 0.42), Color(red: 0.14, green: 0.32, blue: 0.58)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let accentGradient = LinearGradient(
        colors: [Color(red: 0.91, green: 0.44, blue: 0.07), Color(red: 0.95, green: 0.56, blue: 0.15)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let successGradient = LinearGradient(
        colors: [Color(red: 0.16, green: 0.60, blue: 0.38), Color(red: 0.22, green: 0.72, blue: 0.48)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // MARK: - Utility Functions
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

    static func categoryColor(_ category: ProductCategory) -> Color {
        switch category {
        case .plumbing:    return Color(red: 0.18, green: 0.48, blue: 0.80)   // Water blue
        case .electrical:  return Color(red: 0.85, green: 0.70, blue: 0.00)   // Electric yellow
        case .fasteners:   return Color(red: 0.45, green: 0.45, blue: 0.50)   // Steel grey
        case .tools:       return Color(red: 0.60, green: 0.30, blue: 0.10)   // Tool brown
        case .paint:       return Color(red: 0.55, green: 0.20, blue: 0.70)   // Paint purple
        case .seasonal:    return Color(red: 0.16, green: 0.60, blue: 0.38)   // Garden green
        }
    }
}
