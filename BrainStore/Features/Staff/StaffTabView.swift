import SwiftUI

struct StaffTabView: View {
    @EnvironmentObject var authService: AuthService

    var body: some View {
        if authService.isAuthenticated {
            TabView {
                StaffTodayView()
                    .tabItem { Label("Today", systemImage: "checklist") }

                ScannerView()
                    .tabItem { Label("Scan", systemImage: "barcode.viewfinder") }

                ItemLocatorView()
                    .tabItem { Label("Find", systemImage: "magnifyingglass") }

                StoreMapStaffView()
                    .tabItem { Label("Map", systemImage: "map.fill") }

                VoiceAssistantView()
                    .tabItem { Label("Voice", systemImage: "mic.fill") }
            }
            .tint(AppRole.staff.color)
        } else {
            LoginView(
                title: "Staff Login",
                subtitle: "Sign in to scan stock and help customers",
                icon: AppRole.staff.icon,
                gradient: AppRole.staff.gradient
            )
        }
    }
}
