import SwiftUI

// MARK: - Hardware Store Color Palette
// Steel blues, safety oranges, workshop greens and concrete greys.
// Every role color below has at least 4.5:1 contrast against white text.

struct BrainStoreColors {

    // MARK: - Brand
    /// Deep steel blue: primary brand color, like a tool cabinet
    static let primary      = Color(red: 0.09, green: 0.22, blue: 0.42)
    /// Safety orange: bright accent for fills and icons
    static let accent       = Color(red: 0.91, green: 0.44, blue: 0.07)
    /// Darker safety orange: use this when orange is behind white text or used as text
    static let accentDeep   = Color(red: 0.74, green: 0.33, blue: 0.00)
    /// Warm amber, like a work light
    static let amber        = Color(red: 0.95, green: 0.70, blue: 0.10)

    // MARK: - Role colors (one per interface)
    static let roleCustomer = accentDeep
    static let roleStaff    = Color(red: 0.05, green: 0.38, blue: 0.55)   // Teal blue
    static let roleOwner    = Color(red: 0.09, green: 0.42, blue: 0.27)   // Workshop green

    // MARK: - Semantic
    static let success      = Color(red: 0.16, green: 0.60, blue: 0.38)
    static let warning      = Color(red: 0.91, green: 0.60, blue: 0.07)
    static let error        = Color(red: 0.80, green: 0.18, blue: 0.14)
    static let info         = Color(red: 0.18, green: 0.48, blue: 0.80)

    // MARK: - Backgrounds
    static let background           = Color(.systemBackground)
    static let secondaryBackground  = Color(.secondarySystemBackground)
    static let tertiaryBackground   = Color(.tertiarySystemBackground)
    /// Light grey screen background so white cards stand out
    static let screenBackground     = Color(.systemGroupedBackground)
    /// Card surface (white in light mode, dark grey in dark mode)
    static let cardBackground       = Color(.secondarySystemGroupedBackground)
    static let primaryTint          = Color(red: 0.09, green: 0.22, blue: 0.42).opacity(0.07)
    static let accentTint           = Color(red: 0.91, green: 0.44, blue: 0.07).opacity(0.10)

    // MARK: - Text
    static let textPrimary          = Color(.label)
    static let textSecondary        = Color(.secondaryLabel)
    static let textTertiary         = Color(.tertiaryLabel)
    static let textOnPrimary        = Color.white
    static let textOnAccent         = Color.white

    // MARK: - Borders
    static let border               = Color(.systemGray5)
    static let borderStrong         = Color(.systemGray3)

    // MARK: - Gradients
    static let primaryGradient = LinearGradient(
        colors: [Color(red: 0.09, green: 0.22, blue: 0.42), Color(red: 0.14, green: 0.32, blue: 0.58)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let heroGradient = LinearGradient(
        colors: [Color(red: 0.07, green: 0.17, blue: 0.34), Color(red: 0.14, green: 0.32, blue: 0.58)],
        startPoint: .top, endPoint: .bottom
    )
    static let accentGradient = LinearGradient(
        colors: [Color(red: 0.80, green: 0.36, blue: 0.02), Color(red: 0.91, green: 0.48, blue: 0.10)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let successGradient = LinearGradient(
        colors: [Color(red: 0.16, green: 0.60, blue: 0.38), Color(red: 0.22, green: 0.72, blue: 0.48)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let customerGradient = LinearGradient(
        colors: [Color(red: 0.74, green: 0.33, blue: 0.00), Color(red: 0.55, green: 0.22, blue: 0.02)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let staffGradient = LinearGradient(
        colors: [Color(red: 0.05, green: 0.38, blue: 0.55), Color(red: 0.04, green: 0.25, blue: 0.40)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let ownerGradient = LinearGradient(
        colors: [Color(red: 0.09, green: 0.42, blue: 0.27), Color(red: 0.06, green: 0.29, blue: 0.19)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    static let errorGradient = LinearGradient(
        colors: [Color(red: 0.80, green: 0.18, blue: 0.14), Color(red: 0.58, green: 0.10, blue: 0.12)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let infoGradient = LinearGradient(
        colors: [Color(red: 0.12, green: 0.38, blue: 0.72), Color(red: 0.08, green: 0.25, blue: 0.52)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )

    // MARK: - Utility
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
        case .plumbing:    return Color(red: 0.18, green: 0.48, blue: 0.80)
        case .electrical:  return Color(red: 0.80, green: 0.62, blue: 0.00)
        case .fasteners:   return Color(red: 0.45, green: 0.45, blue: 0.50)
        case .tools:       return Color(red: 0.60, green: 0.30, blue: 0.10)
        case .paint:       return Color(red: 0.55, green: 0.20, blue: 0.70)
        case .seasonal:    return Color(red: 0.16, green: 0.60, blue: 0.38)
        }
    }
}
