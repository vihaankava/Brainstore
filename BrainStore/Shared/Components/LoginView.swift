import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authService: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var isCreatingAccount = false

    var title: String = "Staff Login"

    var body: some View {
        VStack(spacing: BrainStoreSpacing.large) {
            Spacer()

            Image(systemName: "building.2.fill")
                .font(.system(size: 60))
                .foregroundColor(BrainStoreColors.primary)

            Text("BrainStore")
                .font(.largeTitle.bold())
                .foregroundColor(BrainStoreColors.primary)

            Text(title)
                .font(.headline)
                .foregroundColor(BrainStoreColors.textSecondary)

            VStack(spacing: BrainStoreSpacing.medium) {
                TextField("Email", text: $email)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()

                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)
            }
            .padding(.horizontal, BrainStoreSpacing.large)

            if let error = errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Button {
                Task { await signIn() }
            } label: {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(.white)
                } else {
                    Text(isCreatingAccount ? "Create Account" : "Sign In")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: BrainStoreSpacing.minTapTarget)
            .background(BrainStoreColors.primary)
            .foregroundColor(.white)
            .cornerRadius(BrainStoreSpacing.cornerRadius)
            .padding(.horizontal, BrainStoreSpacing.large)
            .disabled(email.isEmpty || password.isEmpty || isLoading)

            Button(isCreatingAccount ? "Already have an account? Sign In" : "New user? Create Account") {
                isCreatingAccount.toggle()
                errorMessage = nil
            }
            .font(.caption)
            .foregroundColor(BrainStoreColors.primary)

            Spacer()
        }
        .background(BrainStoreColors.background)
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
