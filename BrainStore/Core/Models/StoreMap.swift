import Foundation
import SwiftUI

// MARK: - Store Layout Definition

struct StoreLayout {
    // Fixed layout matching seed data aisles
    static let aisles: [AisleInfo] = [
        AisleInfo(number: "1",  label: "Aisle 1",  category: "Seasonal",    color: .green,   icon: "leaf.fill"),
        AisleInfo(number: "2",  label: "Aisle 2",  category: "Tools",       color: .brown,   icon: "hammer.fill"),
        AisleInfo(number: "3",  label: "Aisle 3",  category: "Plumbing",    color: .blue,    icon: "drop.fill"),
        AisleInfo(number: "4",  label: "Aisle 4",  category: "Hardware",    color: .gray,    icon: "gearshape.fill"),
        AisleInfo(number: "5",  label: "Aisle 5",  category: "Electrical",  color: .yellow,  icon: "bolt.fill"),
        AisleInfo(number: "6",  label: "Aisle 6",  category: "Safety",      color: .orange,  icon: "shield.fill"),
        AisleInfo(number: "7",  label: "Aisle 7",  category: "Plumbing",    color: .blue,    icon: "drop.fill"),
        AisleInfo(number: "8",  label: "Aisle 8",  category: "Storage",     color: .purple,  icon: "archivebox.fill"),
        AisleInfo(number: "9",  label: "Aisle 9",  category: "Fasteners",   color: .teal,    icon: "wrench.and.screwdriver.fill"),
        AisleInfo(number: "10", label: "Aisle 10", category: "Adhesives",   color: .pink,    icon: "paintbrush.pointed.fill"),
        AisleInfo(number: "11", label: "Aisle 11", category: "Paint",       color: .indigo,  icon: "paintbrush.fill"),
        AisleInfo(number: "12", label: "Aisle 12", category: "Misc",        color: .gray,    icon: "square.grid.2x2.fill"),
    ]

    static func aisle(for number: String) -> AisleInfo? {
        aisles.first { $0.number == number }
    }

    // Optimal route: sort aisles numerically (snake path through store)
    static func optimizedRoute(for aisleNumbers: [String]) -> [String] {
        let unique = Array(Set(aisleNumbers))
        return unique.sorted {
            (Int($0) ?? 0) < (Int($1) ?? 0)
        }
    }
}

struct AisleInfo: Identifiable {
    var id: String { number }
    let number: String
    let label: String
    let category: String
    let color: Color
    let icon: String
}

// MARK: - Route Stop (item to pick up at a location)

struct RouteStop: Identifiable {
    let id = UUID()
    let stepNumber: Int
    let aisle: String
    let bin: String
    let items: [RouteItem]
}

struct RouteItem: Identifiable {
    let id = UUID()
    let name: String
    let price: Double
    let quantity: Int
}
