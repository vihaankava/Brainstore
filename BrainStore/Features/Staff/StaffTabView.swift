import SwiftUI

struct StaffTabView: View {
    @EnvironmentObject var authService: AuthService

    var body: some View {
        if authService.isAuthenticated {
            TabView {
                ScannerView()
                    .tabItem { Label("Scanner", systemImage: "barcode.viewfinder") }

                ItemLocatorView()
                    .tabItem { Label("Locator", systemImage: "magnifyingglass") }

                StoreMapStaffView()
                    .tabItem { Label("Map", systemImage: "map.fill") }

                VoiceAssistantView()
                    .tabItem { Label("Voice", systemImage: "mic.fill") }
            }
            .accentColor(BrainStoreColors.primary)
        } else {
            LoginView(title: "Staff Login")
        }
    }
}
