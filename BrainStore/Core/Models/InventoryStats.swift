import SwiftUI

// MARK: - Stock level

enum StockLevel {
    case out, low, healthy

    var label: String {
        switch self {
        case .out:     return "Out of stock"
        case .low:     return "Low stock"
        case .healthy: return "In stock"
        }
    }

    var icon: String {
        switch self {
        case .out:     return "xmark.circle.fill"
        case .low:     return "exclamationmark.triangle.fill"
        case .healthy: return "checkmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .out:     return BrainStoreColors.error
        case .low:     return BrainStoreColors.warning
        case .healthy: return BrainStoreColors.success
        }
    }
}

extension Product {
    var stockLevel: StockLevel {
        if stockCount <= 0 { return .out }
        if stockCount <= reorderThreshold { return .low }
        return .healthy
    }

    /// Retail value of the units on hand.
    var stockValue: Double { price * Double(max(stockCount, 0)) }
}

// MARK: - Aggregates

struct CategoryStat: Identifiable {
    let category: ProductCategory
    var units: Int = 0
    var value: Double = 0
    var healthy: Int = 0
    var low: Int = 0
    var out: Int = 0

    var id: String { category.rawValue }
    var productCount: Int { healthy + low + out }
}

struct InventoryStats {
    let products: [Product]

    var skuCount: Int { products.count }
    var totalUnits: Int { products.reduce(0) { $0 + max($1.stockCount, 0) } }
    var totalValue: Double { products.reduce(0) { $0 + $1.stockValue } }

    var outCount: Int { products.filter { $0.stockLevel == .out }.count }
    var lowCount: Int { products.filter { $0.stockLevel == .low }.count }
    var healthyCount: Int { products.filter { $0.stockLevel == .healthy }.count }

    /// 0...100. Healthy items count fully, low items half, out-of-stock items zero.
    var healthScore: Int {
        guard skuCount > 0 else { return 0 }
        let points = Double(healthyCount) + 0.5 * Double(lowCount)
        return Int((points / Double(skuCount) * 100).rounded())
    }

    var healthLabel: String {
        switch healthScore {
        case 80...:  return "Excellent"
        case 60..<80: return "Good"
        case 40..<60: return "Needs attention"
        default:      return "Critical"
        }
    }

    var healthColor: Color {
        switch healthScore {
        case 80...:   return BrainStoreColors.success
        case 60..<80: return BrainStoreColors.info
        case 40..<60: return BrainStoreColors.warning
        default:      return BrainStoreColors.error
        }
    }

    var byCategory: [CategoryStat] {
        var stats: [ProductCategory: CategoryStat] = [:]
        for product in products {
            var stat = stats[product.category] ?? CategoryStat(category: product.category)
            stat.units += max(product.stockCount, 0)
            stat.value += product.stockValue
            switch product.stockLevel {
            case .healthy: stat.healthy += 1
            case .low:     stat.low += 1
            case .out:     stat.out += 1
            }
            stats[product.category] = stat
        }
        return ProductCategory.allCases.compactMap { stats[$0] }
    }
}
