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

                    // Greeting hero
                    dashboardHero

                    // Inventory analytics
                    if !viewModel.products.isEmpty {
                        InventoryHealthCard(stats: viewModel.stats)
                            .padding(.horizontal)
                        KPIGrid(stats: viewModel.stats)
                            .padding(.horizontal)
                        InventoryChartsCard(stats: viewModel.stats)
                            .padding(.horizontal)
                    }

                    // F13: Business Health Summary
                    BusinessHealthCard(
                        summary: viewModel.healthSummary,
                        isLoading: viewModel.isLoadingHealth
                    )
                    .padding(.horizontal)

                    // Summary metric cards
                    summaryHeader

                    // F10: Weather
                    if let forecast = viewModel.forecast {
                        WeatherWidget(forecast: forecast)
                            .padding(.horizontal)
                    }

                    // F4: Low Stock Alerts
                    lowStockSection

                    // F11: Overstock Analysis
                    if !viewModel.overstockAnalysis.isEmpty || viewModel.isLoadingOverstock {
                        overstockSection
                    }

                    // F12: Demand Intelligence
                    if !viewModel.demandSummary.isEmpty || viewModel.isLoadingDemand {
                        demandSection
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Owner Dashboard")
            .screenBackground()
            .roleSwitcher()
            .refreshable { await viewModel.refreshAll() }
            .onAppear {
                viewModel.startObservingAlerts()
                Task {
                    await viewModel.fetchProducts()
                    await viewModel.fetchWeather()
                    await viewModel.fetchOverstockAnalysis()
                    await viewModel.fetchDemandIntelligence()
                    await viewModel.fetchHealthSummary()
                }
            }
            .onDisappear {
                viewModel.stopObservingAlerts()
            }
        }
    }

    // MARK: - Hero

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 17 { return "Good afternoon" }
        return "Good evening"
    }

    private var heroSubtitle: String {
        let count = viewModel.openAlertCount
        if count == 0 { return "Your shelves look healthy. Nothing needs ordering right now." }
        return "\(count) item\(count == 1 ? " needs" : "s need") your attention today."
    }

    private var dashboardHero: some View {
        HeroBanner(
            title: "\(greeting)!",
            subtitle: heroSubtitle,
            icon: "storefront.fill",
            gradient: AppRole.owner.gradient
        )
        .padding(.horizontal)
    }

    // MARK: - Summary Header (F13 metrics)

    private var summaryHeader: some View {
        HStack(spacing: BrainStoreSpacing.small) {
            metricCard(
                value: "\(viewModel.openAlertCount)",
                label: "Low Stock",
                icon: "bell.fill",
                color: viewModel.openAlertCount > 0 ? .red : .green
            )
            metricCard(
                value: "\(viewModel.overstockCount)",
                label: "Overstock",
                icon: "arrow.up.circle.fill",
                color: viewModel.overstockCount > 0 ? .orange : .green
            )
            metricCard(
                value: "\(viewModel.conversationCount)",
                label: "Chats (7d)",
                icon: "bubble.left.fill",
                color: BrainStoreColors.primary
            )
        }
        .padding(.horizontal)
    }

    private func metricCard(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(color.opacity(0.12))
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(color)
            }
            Text(value)
                .font(.title2.bold())
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(BrainStoreColors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, BrainStoreSpacing.medium)
        .padding(.horizontal, BrainStoreSpacing.small)
        .background(BrainStoreColors.cardBackground)
        .cornerRadius(BrainStoreSpacing.cornerRadius)
        .overlay(
            RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius)
                .stroke(color.opacity(0.20), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 6, y: 2)
    }

    // MARK: - Low Stock Section

    private var lowStockSection: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
            SectionTitle(
                title: "Low stock alerts",
                icon: "bell.badge.fill",
                color: BrainStoreColors.error,
                badge: viewModel.openAlertCount
            )
            .padding(.horizontal)

            if viewModel.openAlerts.isEmpty {
                HStack(spacing: BrainStoreSpacing.small) {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(.green)
                    Text("Stock looks healthy — no open alerts")
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(BrainStoreColors.secondaryBackground)
                .cornerRadius(BrainStoreSpacing.cornerRadius)
                .padding(.horizontal)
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

    // MARK: - F11: Overstock Section

    private var overstockSection: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
            if viewModel.isLoadingOverstock {
                HStack(spacing: BrainStoreSpacing.small) {
                    ProgressView().scaleEffect(0.8)
                    Text("Analyzing overstock...")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
                .padding(.horizontal)
            } else {
                OverstockAnalysisCard(
                    analysis: viewModel.overstockAnalysis,
                    overstockCount: viewModel.overstockCount,
                    cashTiedUp: viewModel.cashTiedUp
                )
                .padding(.horizontal)
            }
        }
    }

    // MARK: - F12: Demand Section

    private var demandSection: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
            if viewModel.isLoadingDemand {
                HStack(spacing: BrainStoreSpacing.small) {
                    ProgressView().scaleEffect(0.8)
                    Text("Analyzing demand trends...")
                        .font(.caption)
                        .foregroundColor(BrainStoreColors.textSecondary)
                }
                .padding(.horizontal)
            } else {
                DemandTrendsCard(
                    summary: viewModel.demandSummary,
                    conversationCount: viewModel.conversationCount
                )
                .padding(.horizontal)
            }
        }
    }
}
