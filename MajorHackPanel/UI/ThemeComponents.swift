import SwiftUI

struct GlassCard<Content: View>: View {
    @EnvironmentObject var store: AppStore
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(store.activeTheme.surface.opacity(store.isTweakEnabled("reduce_glow") ? 0.96 : 0.78))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(store.activeTheme.accent.opacity(store.isTweakEnabled("reduce_glow") ? 0.16 : 0.32), lineWidth: 1)
                    )
            )
    }
}

struct CrownBrandMark: View {
    @EnvironmentObject var store: AppStore
    var size: CGFloat = 46

    var body: some View {
        Image(systemName: "crown.fill")
            .font(.system(size: size, weight: .bold))
            .foregroundColor(store.activeTheme.accent)
            .shadow(color: store.isTweakEnabled("reduce_glow") ? .clear : store.activeTheme.accent.opacity(0.65), radius: 12)
    }
}

struct MetricPill: View {
    @EnvironmentObject var store: AppStore
    let icon: String
    let value: String
    let label: String

    var body: some View {
        GlassCard {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(store.activeTheme.accent)
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(store.activeTheme.text)
                Text(label)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
    }
}
