import SwiftUI

/// Landing screen: pick Customer, Staff or Owner.
struct RoleSelectionView: View {
    @EnvironmentObject var router: RoleRouter

    var body: some View {
        NavigationStack {
            ZStack {
                BrainStoreColors.heroGradient
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 28) {
                        header
                        VStack(spacing: 14) {
                            ForEach(AppRole.allCases) { role in
                                roleCard(role)
                            }
                        }
                        footer
                    }
                    .padding(.horizontal, BrainStoreSpacing.medium)
                    .padding(.vertical, BrainStoreSpacing.large)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.16))
                    .frame(width: 96, height: 96)
                Image(systemName: "building.2.fill")
                    .font(.system(size: 42, weight: .medium))
                    .foregroundColor(.white)
            }
            .accessibilityHidden(true)

            Text("BrainStore")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(.white)

            Text("The AI brain for your hardware store")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.85))
                .multilineTextAlignment(.center)

            Text("Who's using the app?")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.top, 8)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.top, BrainStoreSpacing.medium)
    }

    // MARK: - Role card

    private func roleCard(_ role: AppRole) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) { router.role = role }
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(role.gradient)
                        .frame(width: 60, height: 60)
                    Image(systemName: role.icon)
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundColor(.white)
                }
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 4) {
                    Text(role.title)
                        .font(.title3.bold())
                        .foregroundColor(BrainStoreColors.textPrimary)
                    Text(role.tagline)
                        .font(.subheadline)
                        .foregroundColor(BrainStoreColors.textSecondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if role.requiresLogin {
                        Label("Sign-in required", systemImage: "lock.fill")
                            .font(.caption)
                            .foregroundColor(BrainStoreColors.textSecondary)
                    }
                }

                Spacer(minLength: 4)

                Image(systemName: "chevron.right")
                    .font(.body.weight(.semibold))
                    .foregroundColor(role.color)
                    .accessibilityHidden(true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: 92, alignment: .leading)
            .background(Color(.systemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(role.color.opacity(0.35), lineWidth: 1.5)
            )
            .shadow(color: Color.black.opacity(0.18), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the \(role.title) screens")
    }

    // MARK: - Footer

    private var footer: some View {
        Text(Constants.Store.name)
            .font(.footnote)
            .foregroundColor(.white.opacity(0.7))
            .padding(.top, 4)
    }
}
