import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authService: AuthService
    @EnvironmentObject var router: RoleRouter
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var isCreatingAccount = false

    var title: String = "Staff Login"
    var subtitle: String = "Sign in to access the staff tools"
    var icon: String = "barcode.viewfinder"
    var gradient: LinearGradient = BrainStoreColors.heroGradient

    private var canSubmit: Bool { !email.isEmpty && !password.isEmpty && !isLoading }

    var body: some View {
        NavigationStack {
            ZStack {
                gradient
                    .ignoresSafeArea()

                // Soft decorative circles
                GeometryReader { geo in
                    let width = max(Int(geo.size.width), 1)
                    let height = max(Int(geo.size.height), 1)
                    ForEach(0..<10, id: \.self) { i in
                        Circle()
                            .fill(Color.white.opacity(0.05))
                            .frame(width: CGFloat(40 + i * 15))
                            .position(
                                x: CGFloat((i * 73) % width),
                                y: CGFloat((i * 97) % height)
                            )
                    }
                }
                .allowsHitTesting(false)
                .accessibilityHidden(true)

                ScrollView {
                    VStack(spacing: BrainStoreSpacing.large) {
                        logoArea
                        formCard
                    }
                    .padding(.horizontal, BrainStoreSpacing.medium)
                    .padding(.vertical, BrainStoreSpacing.large)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) { router.role = nil }
                    } label: {
                        Label("Choose role", systemImage: "chevron.left")
                            .foregroundColor(.white)
                    }
                    .accessibilityLabel("Back to role selection")
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Logo

    private var logoArea: some View {
        VStack(spacing: BrainStoreSpacing.medium) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.18))
                    .frame(width: 90, height: 90)
                Image(systemName: icon)
                    .font(.system(size: 38, weight: .medium))
                    .foregroundColor(.white)
            }
            .accessibilityHidden(true)

            VStack(spacing: 6) {
                Text("BrainStore")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.top, BrainStoreSpacing.large)
    }

    // MARK: - Form

    private var formCard: some View {
        VStack(spacing: BrainStoreSpacing.medium) {
            Text(isCreatingAccount ? "Create account" : title)
                .font(.headline)
                .foregroundColor(BrainStoreColors.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)

            field(label: "Email", icon: "envelope") {
                TextField("your@email.com", text: $email)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .autocorrectionDisabled()
            }

            field(label: "Password", icon: "lock") {
                SecureField("Password", text: $password)
                    .textContentType(.password)
            }

            if let error = errorMessage {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text(error)
                }
                .font(.caption)
                .foregroundColor(BrainStoreColors.error)
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button {
                Task { await signIn() }
            } label: {
                HStack {
                    if isLoading {
                        ProgressView().tint(.white)
                    } else {
                        Text(isCreatingAccount ? "Create Account" : "Sign In")
                            .fontWeight(.semibold)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    canSubmit
                    ? AnyShapeStyle(gradient)
                    : AnyShapeStyle(Color(.systemGray3))
                )
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius, style: .continuous))
            }
            .disabled(!canSubmit)

            Button(isCreatingAccount ? "Already have an account? Sign in" : "New here? Create an account") {
                isCreatingAccount.toggle()
                errorMessage = nil
            }
            .font(.footnote.weight(.semibold))
            .foregroundColor(BrainStoreColors.primary)
            .frame(minHeight: BrainStoreSpacing.minTapTarget)
        }
        .padding(BrainStoreSpacing.large)
        .background(BrainStoreColors.background)
        .clipShape(RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadiusLarge, style: .continuous))
        .shadow(color: Color.black.opacity(0.18), radius: 20, y: 6)
    }

    private func field<Content: View>(label: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundColor(BrainStoreColors.textSecondary)
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .foregroundColor(BrainStoreColors.textSecondary)
                    .frame(width: 20)
                    .accessibilityHidden(true)
                content()
            }
            .padding(BrainStoreSpacing.medium)
            .frame(minHeight: BrainStoreSpacing.minTapTarget)
            .background(BrainStoreColors.secondaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius, style: .continuous)
                    .stroke(BrainStoreColors.border, lineWidth: 1)
            )
        }
    }

    private func signIn() async {
        isLoading = true
        errorMessage = nil
        do {
            if isCreatingAccount {
                try await authService.createAccount(email: email, password: password)
            } else {
                try await authService.signIn(email: email, password: password)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthService())
        .environmentObject(RoleRouter())
}
