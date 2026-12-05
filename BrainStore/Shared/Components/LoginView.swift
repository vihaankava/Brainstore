import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authService: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var isCreatingAccount = false

    var title: String = "Staff Login"
    var subtitle: String = "Sign in to access the staff tools"
    var icon: String = "barcode.viewfinder"

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    BrainStoreColors.primary,
                    Color(red: 0.14, green: 0.32, blue: 0.58)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Subtle texture dots
            GeometryReader { geo in
                ForEach(0..<12, id: \.self) { i in
                    Circle()
                        .fill(Color.white.opacity(0.04))
                        .frame(width: CGFloat(40 + i * 15))
                        .position(
                            x: CGFloat((i * 73) % Int(geo.size.width)),
                            y: CGFloat((i * 97) % Int(geo.size.height))
                        )
                }
            }

            VStack(spacing: 0) {
                Spacer()

                // Logo area
                VStack(spacing: BrainStoreSpacing.medium) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.15))
                            .frame(width: 90, height: 90)
                        Image(systemName: icon)
                            .font(.system(size: 38, weight: .medium))
                            .foregroundColor(.white)
                    }

                    VStack(spacing: 6) {
                        Text("BrainStore")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        Text(subtitle)
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.75))
                    }
                }

                Spacer()

                // Card
                VStack(spacing: BrainStoreSpacing.medium) {

                    Text(title)
                        .font(.headline)
                        .foregroundColor(BrainStoreColors.textPrimary)

                    // Email field
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Email")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(BrainStoreColors.textSecondary)
                        HStack {
                            Image(systemName: "envelope")
                                .foregroundColor(BrainStoreColors.textSecondary)
                                .frame(width: 20)
                            TextField("your@email.com", text: $email)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .autocorrectionDisabled()
                        }
                        .padding(BrainStoreSpacing.medium)
                        .background(BrainStoreColors.secondaryBackground)
                        .cornerRadius(BrainStoreSpacing.cornerRadius)
                        .overlay(
                            RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius)
                                .stroke(BrainStoreColors.border, lineWidth: 1)
                        )
                    }

                    // Password field
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Password")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(BrainStoreColors.textSecondary)
                        HStack {
                            Image(systemName: "lock")
                                .foregroundColor(BrainStoreColors.textSecondary)
                                .frame(width: 20)
                            SecureField("••••••••", text: $password)
                        }
                        .padding(BrainStoreSpacing.medium)
                        .background(BrainStoreColors.secondaryBackground)
                        .cornerRadius(BrainStoreSpacing.cornerRadius)
                        .overlay(
                            RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius)
                                .stroke(BrainStoreColors.border, lineWidth: 1)
                        )
                    }

                    if let error = errorMessage {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.caption)
                            Text(error)
                                .font(.caption)
                        }
                        .foregroundColor(BrainStoreColors.error)
                        .padding(.horizontal, 4)
                    }

                    // Sign in button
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
                        .frame(height: 50)
                        .background(
                            email.isEmpty || password.isEmpty || isLoading
                            ? AnyShapeStyle(Color(.systemGray4))
                            : AnyShapeStyle(BrainStoreColors.accentGradient)
                        )
                        .foregroundColor(.white)
                        .cornerRadius(BrainStoreSpacing.cornerRadius)
                    }
                    .disabled(email.isEmpty || password.isEmpty || isLoading)

                    Button(isCreatingAccount ? "Already have an account? Sign In" : "New user? Create Account") {
                        isCreatingAccount.toggle()
                        errorMessage = nil
                    }
                    .font(.caption)
                    .foregroundColor(BrainStoreColors.primary)
                }
                .padding(BrainStoreSpacing.large)
                .background(BrainStoreColors.background)
                .cornerRadius(BrainStoreSpacing.cornerRadiusLarge)
                .shadow(color: Color.black.opacity(0.15), radius: 20, y: -4)
                .padding(.horizontal, BrainStoreSpacing.medium)

                Spacer().frame(height: BrainStoreSpacing.large)
            }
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
}
