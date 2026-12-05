import SwiftUI

struct CustomerTabView: View {
    var body: some View {
        TabView {
            ProjectGuideView()
                .tabItem { Label("Project Guide", systemImage: "sparkles") }

            CustomerMapView()
                .tabItem { Label("Store Map", systemImage: "map.fill") }
        }
        .tint(AppRole.customer.color)
    }
}
