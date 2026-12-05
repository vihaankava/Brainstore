import SwiftUI

struct OwnerTabView: View {
    @EnvironmentObject var authService: AuthService

    var body: some View {
        if authService.isAuthenticated {
            TabView {
                DashboardView()
                    .tabItem { Label("Dashboard", systemImage: "house.fill") }

                InventoryView()
                    .tabItem { Label("Inventory", systemImage: "shippingbox.fill") }

                OrderAssistantView()
                    .tabItem { Label("Orders", systemImage: "cart.fill") }

                QRGeneratorView()
                    .tabItem { Label("Catalog", systemImage: "list.bullet.rectangle.fill") }
            }
            .tint(AppRole.owner.color)
        } else {
            LoginView(
                title: "Owner Login",
                subtitle: "Sign in to see your store's health",
                icon: AppRole.owner.icon,
                gradient: AppRole.owner.gradient
            )
        }
    }
}
