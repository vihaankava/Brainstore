import SwiftUI
import Firebase

@main
struct BrainStoreApp: App {
    @StateObject private var authService = AuthService()
    @StateObject private var firestoreService = FirestoreService()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(firestoreService)
                .task {
                    await SeedLoader.seedProductsIfNeeded(firestoreService: firestoreService)
                }
        }
    }
}
