import SwiftUI

struct ContentView: View {
    @EnvironmentObject var router: RoleRouter

    var body: some View {
        Group {
            switch router.role {
            case .none:
                RoleSelectionView()
            case .customer:
                CustomerTabView()
            case .staff:
                StaffTabView()
            case .owner:
                OwnerTabView()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: router.role)
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthService())
        .environmentObject(FirestoreService())
        .environmentObject(RoleRouter())
}
