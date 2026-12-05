import SwiftUI

struct CustomerTabView: View {
    @StateObject private var listStore = ShoppingListStore()
    @State private var selection: Int = {
        #if DEBUG
        return UserDefaults.standard.integer(forKey: "startTab")
        #else
        return 0
        #endif
    }()

    var body: some View {
        TabView(selection: $selection) {
            ProjectGuideView()
                .tabItem { Label("Guide", systemImage: "sparkles") }
                .tag(0)

            BrowseView()
                .tabItem { Label("Browse", systemImage: "square.grid.2x2.fill") }
                .tag(1)

            MyListView()
                .tabItem { Label("My List", systemImage: "list.bullet.clipboard.fill") }
                .badge(listStore.itemCount)
                .tag(2)

            CustomerMapView()
                .tabItem { Label("Map", systemImage: "map.fill") }
                .tag(3)
        }
        .tint(AppRole.customer.color)
        .environmentObject(listStore)
    }
}
