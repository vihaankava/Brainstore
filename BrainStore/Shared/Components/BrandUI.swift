import SwiftUI

// MARK: - View helpers

extension View {
    /// White (or dark grey) rounded card with a hairline border and soft shadow.
    func brandCard(tint: Color? = nil, padding: CGFloat = BrainStoreSpacing.cardPadding) -> some View {
        self
            .padding(padding)
            .background(BrainStoreColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: BrainStoreSpacing.cornerRadius, style: .continuous)
                    .stroke(tint?.opacity(0.35) ?? BrainStoreColors.border, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 6, y: 2)
    }

    /// Light grey grouped background behind the whole screen.
    func screenBackground() -> some View {
        background(BrainStoreColors.screenBackground.ignoresSafeArea())
    }

    /// Adds a "Switch role" button to the navigation bar.
    func roleSwitcher() -> some View {
        modifier(RoleSwitchToolbar())
    }
}

struct RoleSwitchToolbar: ViewModifier {
    @EnvironmentObject var router: RoleRouter

    func body(content: Content) -> some View {
        content.toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) { router.role = nil }
                } label: {
                    Label("Switch role", systemImage: "square.grid.2x2.fill")
                        .labelStyle(.iconOnly)
                }
                .accessibilityLabel("Switch role")
                .accessibilityHint("Returns to the screen where you choose Customer, Staff or Owner")
            }
        }
    }
}

// MARK: - Icon badge

/// Rounded square with a tinted background and a coloured symbol.
struct IconBadge: View {
    let systemName: String
    let color: Color
    var size: CGFloat = 40

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28, style: .continuous)
                .fill(color.opacity(0.14))
                .frame(width: size, height: size)
            Image(systemName: systemName)
                .font(.system(size: size * 0.48, weight: .semibold))
                .foregroundColor(color)
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Section title

struct SectionTitle: View {
    let title: String
    var icon: String? = nil
    var color: Color = BrainStoreColors.primary
    var badge: Int? = nil

    var body: some View {
        HStack(spacing: BrainStoreSpacing.small) {
            if let icon = icon {
                IconBadge(systemName: icon, color: color, size: 30)
            }
            Text(title)
                .font(.headline)
                .foregroundColor(BrainStoreColors.textPrimary)
            Spacer()
            if let badge = badge, badge > 0 {
                Text("\(badge)")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(color)
                    .clipShape(Capsule())
                    .accessibilityLabel("\(badge) items")
            }
        }
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Hero banner

/// Big colourful card used at the top of a screen.
struct HeroBanner: View {
    let title: String
    let subtitle: String
    let icon: String
    let gradient: LinearGradient

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.title2.bold())
                    .fixedSize(horizontal: false, vertical: true)
                Text(subtitle)
                    .font(.subheadline)
                    .opacity(0.92)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.18))
                    .frame(width: 56, height: 56)
                Image(systemName: icon)
                    .font(.system(size: 26, weight: .semibold))
            }
            .accessibilityHidden(true)
        }
        .foregroundColor(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(gradient)
        .overlay(alignment: .topTrailing) {
            Circle()
                .fill(Color.white.opacity(0.07))
                .frame(width: 130, height: 130)
                .offset(x: 40, y: -50)
                .allowsHitTesting(false)
        }
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: Color.black.opacity(0.12), radius: 10, y: 4)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Status pill (icon + text, never colour alone)

struct StatusPill: View {
    let text: String
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2.weight(.bold))
                .foregroundColor(color)
            Text(text)
                .font(.caption.weight(.semibold))
                .foregroundColor(BrainStoreColors.textPrimary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.14))
        .clipShape(Capsule())
    }
}

// MARK: - Stock bar

/// Thin bar showing stock relative to three times the reorder threshold.
struct StockBar: View {
    let stock: Int
    let threshold: Int
    let color: Color

    private var fraction: Double {
        min(1, max(0, Double(stock) / Double(max(threshold * 3, 1))))
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(color.opacity(0.18))
                Capsule().fill(color).frame(width: max(geo.size.width * fraction, stock > 0 ? 6 : 0))
            }
        }
        .frame(height: 6)
        .accessibilityHidden(true)
    }
}
