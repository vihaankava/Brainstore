import SwiftUI

struct OwnerTabView: View {
    @EnvironmentObject var authService: AuthService

    var body: some View {
        if authService.isAuthenticated {
            TabView {
                DashboardView()
                    .tabItem { Label("Dashboard", systemImage: "house.fill") }

                OrderAssistantView()
                    .tabItem { Label("Orders", systemImage: "cart.fill") }

                QRGeneratorView()
                    .tabItem { Label("Catalog", systemImage: "list.bullet.rectangle.fill") }
            }
            .accentColor(BrainStoreColors.primary)
        } else {
            LoginView(title: "Owner Login")
        }
    }
}
