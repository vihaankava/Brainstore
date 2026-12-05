import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var firestoreService: FirestoreService
    @StateObject private var viewModel: DashboardViewModel

    init() {
        let fs = FirestoreService()
        _viewModel = StateObject(wrappedValue: DashboardViewModel(
            firestoreService: fs,
            weatherService: WeatherService(),
            geminiService: GeminiService(firestoreService: fs)
        ))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: BrainStoreSpacing.medium) {

                    // Summary header
                    summaryHeader

                    // Weather widget
                    if let forecast = viewModel.forecast {
                        WeatherWidget(forecast: forecast)
                            .padding(.horizontal)
                    }

                    // Alerts section
                    VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
                        HStack {
                            Text("Low Stock Alerts")
                                .font(.headline)
                            Spacer()
                            if viewModel.openAlertCount > 0 {
                                Text("\(viewModel.openAlertCount)")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.red)
                                    .clipShape(Capsule())
                            }
                        }
                        .padding(.horizontal)

                        if viewModel.openAlerts.isEmpty {
                            VStack(spacing: BrainStoreSpacing.small) {
                                Image(systemName: "checkmark.seal.fill")
                                    .font(.system(size: 40))
                                    .foregroundColor(.green)
                                Text("No open alerts — stock looks healthy")
                                    .font(.subheadline)
                                    .foregroundColor(BrainStoreColors.textSecondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, BrainStoreSpacing.large)
                        } else {
                            ForEach(viewModel.openAlerts) { alert in
                                AlertRow(
                                    alert: alert,
                                    onMarkOrdered: { Task { await viewModel.markAsOrdered(alert: alert) } },
                                    onMarkResolved: { Task { await viewModel.markAsResolved(alert: alert) } }
                                )
                                .padding(.horizontal)
                            }
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Owner Dashboard")
            .refreshable {
                await viewModel.fetchWeather()
            }
            .onAppear {
                viewModel.startObservingAlerts()
                Task { await viewModel.fetchWeather() }
            }
            .onDisappear {
                viewModel.stopObservingAlerts()
            }
        }
    }

    private var summaryHeader: some View {
        HStack(spacing: BrainStoreSpacing.medium) {
            summaryCard(
                value: "\(viewModel.openAlertCount)",
                label: "Open Alerts",
                icon: "bell.fill",
                color: viewModel.openAlertCount > 0 ? .red : .green
            )
            summaryCard(
                value: "\(viewModel.highPriorityCount)",
                label: "High Priority",
                icon: "exclamationmark.triangle.fill",
                color: viewModel.highPriorityCount > 0 ? .orange : .green
            )
        }
        .padding(.horizontal)
    }

    private func summaryCard(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(value)
                .font(.title.bold())
                .foregroundColor(color)
            Text(label)
                .font(.caption)
                .foregroundColor(BrainStoreColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(BrainStoreSpacing.medium)
        .background(BrainStoreColors.secondaryBackground)
        .cornerRadius(BrainStoreSpacing.cornerRadius)
    }
}
