import SwiftUI
import Firebase

@main
struct BrainStoreApp: App {
    @StateObject private var authService = AuthService()
    @StateObject private var firestoreService = FirestoreService()
    @StateObject private var router = RoleRouter()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(firestoreService)
                .environmentObject(router)
                .task {
                    await SeedLoader.seedProductsIfNeeded(firestoreService: firestoreService)
                }
        }
    }
}
