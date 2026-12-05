import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            ProjectGuideView()
                .tabItem {
                    Label("Customer", systemImage: "person.fill")
                }

            StaffTabView()
                .tabItem {
                    Label("Staff", systemImage: "barcode.viewfinder")
                }

            OwnerTabView()
                .tabItem {
                    Label("Owner", systemImage: "chart.bar.fill")
                }
        }
        .accentColor(BrainStoreColors.primary)
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthService())
        .environmentObject(FirestoreService())
}
