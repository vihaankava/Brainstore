import Foundation
import FirebaseFirestore

@MainActor
class DashboardViewModel: ObservableObject {

    // MARK: - Alerts (F4)
    @Published var openAlerts: [StoreAlert] = []

    // MARK: - Inventory analytics
    @Published var products: [Product] = []
    var stats: InventoryStats { InventoryStats(products: products) }

    // MARK: - Weather (F10)
    @Published var forecast: WeatherForecast?

    // MARK: - Overstock Analysis (F11)
    @Published var overstockAnalysis: String = ""
    @Published var overstockCount: Int = 0
    @Published var cashTiedUp: Double = 0
    @Published var isLoadingOverstock: Bool = false

    // MARK: - Demand Intelligence (F12)
    @Published var demandSummary: String = ""
    @Published var conversationCount: Int = 0
    @Published var isLoadingDemand: Bool = false

    // MARK: - Business Health (F13)
    @Published var healthSummary: String = ""
    @Published var isLoadingHealth: Bool = false

    private var alertListener: ListenerRegistration?
    private let firestoreService: FirestoreService
    private let weatherService: WeatherService
    private let geminiService: GeminiService

    // Cache flags so we don't refetch on every appear
    private var overstockLoaded = false
    private var demandLoaded = false
    private var healthLoaded = false

    init(firestoreService: FirestoreService, weatherService: WeatherService, geminiService: GeminiService) {
        self.firestoreService = firestoreService
        self.weatherService = weatherService
        self.geminiService = geminiService
    }

    // MARK: - Alerts

    func startObservingAlerts() {
        alertListener = firestoreService.observeOpenAlerts { [weak self] alerts in
            Task { @MainActor in
                self?.openAlerts = alerts.sorted {
                    if $0.priority != $1.priority { return $0.priority < $1.priority }
                    return $0.createdAt > $1.createdAt
                }
            }
        }
    }

    func stopObservingAlerts() {
        alertListener?.remove()
        alertListener = nil
    }

    func markAsOrdered(alert: StoreAlert) async {
        guard let id = alert.id else { return }
        try? await firestoreService.updateAlertState(alertId: id, newState: .ordered)
    }

    func markAsResolved(alert: StoreAlert) async {
        guard let id = alert.id else { return }
        try? await firestoreService.updateAlertState(alertId: id, newState: .resolved)
    }

    var openAlertCount: Int { openAlerts.count }
    var highPriorityCount: Int { openAlerts.filter { $0.priority == .high }.count }

    func fetchProducts() async {
        products = (try? await firestoreService.fetchProducts()) ?? products
    }

    // MARK: - Weather

    func fetchWeather() async {
        do {
            forecast = try await weatherService.fetchForecast()
        } catch {
            print("Weather fetch error: \(error)")
        }
    }

    // MARK: - F11: Overstock and Dead Stock Analysis

    func fetchOverstockAnalysis() async {
        guard !overstockLoaded else { return }
        isLoadingOverstock = true

        do {
            // Fetch all stock reports with overstock or notMoving status
            let reports = try await firestoreService.fetchOverstockReports()
            let products = try await firestoreService.fetchProducts()

            guard !reports.isEmpty else {
                overstockAnalysis = "No overstock or slow-moving items reported yet. Staff can flag items using the Scanner."
                overstockCount = 0
                cashTiedUp = 0
                isLoadingOverstock = false
                overstockLoaded = true
                return
            }

            // Build product lookup
            let productMap = Dictionary(uniqueKeysWithValues: products.compactMap { p -> (String, Product)? in
                guard let id = p.id else { return nil }
                return (id, p)
            })

            // Count unique overstocked products and calculate cash tied up
            let uniqueProductIds = Set(reports.map(\.productId))
            overstockCount = uniqueProductIds.count

            cashTiedUp = uniqueProductIds.reduce(0.0) { total, productId in
                guard let product = productMap[productId] else { return total }
                return total + (product.price * Double(product.stockCount))
            }

            // Build context for Gemini
            let overstockItems: [(product: Product, reportCount: Int)] = uniqueProductIds.compactMap { productId in
                guard let product = productMap[productId] else { return nil }
                let count = reports.filter { $0.productId == productId }.count
                return (product: product, reportCount: count)
            }

            overstockAnalysis = try await geminiService.generateOverstockAnalysis(overstockProducts: overstockItems)
            overstockLoaded = true
        } catch {
            overstockAnalysis = "Could not load overstock analysis. Please try again."
            print("Overstock analysis error: \(error)")
        }

        isLoadingOverstock = false
    }

    // MARK: - F12: Customer Demand Intelligence

    func fetchDemandIntelligence() async {
        guard !demandLoaded else { return }
        isLoadingDemand = true

        do {
            let conversations = try await firestoreService.fetchRecentConversations(days: 7)
            conversationCount = conversations.count

            guard !conversations.isEmpty else {
                demandSummary = "No customer conversations recorded yet. As customers use the Project Guide, demand trends will appear here."
                isLoadingDemand = false
                demandLoaded = true
                return
            }

            demandSummary = try await geminiService.generateDemandSummary(conversations: conversations)
            demandLoaded = true
        } catch {
            demandSummary = "Could not load demand analysis. Please try again."
            print("Demand intelligence error: \(error)")
        }

        isLoadingDemand = false
    }

    // MARK: - F13: Business Health Summary

    func fetchHealthSummary() async {
        guard !healthLoaded else { return }
        isLoadingHealth = true

        do {
            let alerts = try await firestoreService.fetchAlerts(state: .open)
            let conversations = try await firestoreService.fetchRecentConversations(days: 7)
            let overstockReports = try await firestoreService.fetchOverstockReports()
            let products = try await firestoreService.fetchProducts()

            healthSummary = try await geminiService.generateHealthSummary(
                openAlerts: alerts,
                overstockReports: overstockReports,
                conversations: conversations,
                products: products,
                cashTiedUp: cashTiedUp
            )
            healthLoaded = true
        } catch {
            healthSummary = "Could not generate business health summary. Please try again."
            print("Health summary error: \(error)")
        }

        isLoadingHealth = false
    }

    // MARK: - F6 from notes: Intelligent Threshold Suggestion

    func suggestIntelligentThreshold(for product: Product) async -> Int {
        do {
            let reports = try await firestoreService.fetchOverstockReports()
            let productReports = reports.filter { $0.productId == product.id }
            return try await geminiService.generateIntelligentThreshold(
                product: product,
                recentReports: productReports,
                forecast: forecast
            )
        } catch {
            return product.reorderThreshold
        }
    }

    func refreshAll() async {
        overstockLoaded = false
        demandLoaded = false
        healthLoaded = false
        await fetchProducts()
        await fetchWeather()
        await fetchOverstockAnalysis()
        await fetchDemandIntelligence()
        await fetchHealthSummary()
    }
}
