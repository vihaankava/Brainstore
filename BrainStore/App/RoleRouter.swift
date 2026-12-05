import SwiftUI

/// The three ways to use BrainStore.
enum AppRole: String, Identifiable, CaseIterable {
    case customer, staff, owner

    var id: String { rawValue }

    var title: String {
        switch self {
        case .customer: return "Customer"
        case .staff:    return "Staff"
        case .owner:    return "Owner"
        }
    }

    var tagline: String {
        switch self {
        case .customer: return "Describe a project and get your parts list, aisle by aisle."
        case .staff:    return "Scan stock, find items and ask questions by voice."
        case .owner:    return "Alerts, smart orders and business insights."
        }
    }

    var icon: String {
        switch self {
        case .customer: return "wrench.and.screwdriver.fill"
        case .staff:    return "barcode.viewfinder"
        case .owner:    return "chart.bar.xaxis"
        }
    }

    var color: Color {
        switch self {
        case .customer: return BrainStoreColors.roleCustomer
        case .staff:    return BrainStoreColors.roleStaff
        case .owner:    return BrainStoreColors.roleOwner
        }
    }

    var gradient: LinearGradient {
        switch self {
        case .customer: return BrainStoreColors.customerGradient
        case .staff:    return BrainStoreColors.staffGradient
        case .owner:    return BrainStoreColors.ownerGradient
        }
    }

    var requiresLogin: Bool { self != .customer }
}

/// Holds which interface is currently open. `nil` means the role picker is showing.
final class RoleRouter: ObservableObject {
    @Published var role: AppRole? = nil

    init() {
        #if DEBUG
        // Debug builds only: `-startRole customer` opens that role directly.
        // Staff and Owner still require signing in.
        if let raw = UserDefaults.standard.string(forKey: "startRole") {
            role = AppRole(rawValue: raw)
        }
        #endif
    }
}
