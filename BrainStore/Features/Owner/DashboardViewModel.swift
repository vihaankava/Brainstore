import Foundation
import FirebaseFirestore

@MainActor
class DashboardViewModel: ObservableObject {
    @Published var openAlerts: [StoreAlert] = []
    @Published var forecast: WeatherForecast?
    @Published var demandSummary: String?
    @Published var isLoading: Bool = false

    private var alertListener: ListenerRegistration?
    private let firestoreService: FirestoreService
    private let weatherService: WeatherService
    private let geminiService: GeminiService

    init(firestoreService: FirestoreService, weatherService: WeatherService, geminiService: GeminiService) {
        self.firestoreService = firestoreService
        self.weatherService = weatherService
        self.geminiService = geminiService
    }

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

    func fetchWeather() async {
        do {
            forecast = try await weatherService.fetchForecast()
        } catch {
            print("Weather fetch error: \(error)")
        }
    }

    func markAsOrdered(alert: StoreAlert) async {
        guard let id = alert.id else { return }
        do {
            try await firestoreService.updateAlertState(alertId: id, newState: .ordered)
        } catch {
            print("Mark as ordered error: \(error)")
        }
    }

    func markAsResolved(alert: StoreAlert) async {
        guard let id = alert.id else { return }
        do {
            try await firestoreService.updateAlertState(alertId: id, newState: .resolved)
        } catch {
            print("Mark as resolved error: \(error)")
        }
    }

    var openAlertCount: Int { openAlerts.count }

    var highPriorityCount: Int {
        openAlerts.filter { $0.priority == .high }.count
    }
}
