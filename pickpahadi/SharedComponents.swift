import SwiftUI

struct PressableScaleStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .opacity(configuration.isPressed ? 0.92 : 1)
            .animation(.spring(response: 0.22, dampingFraction: 0.75), value: configuration.isPressed)
    }
}

struct HeaderBar: View {
    let title: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(AppType.hero)
                .kerning(0.2)
                .foregroundStyle(.white)
            Text(subtitle)
                .font(AppType.body)
                .foregroundStyle(AppPalette.subtext)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 12)
    }
}

struct SectionCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(AppType.sectionTitle)
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppPalette.card)
        .foregroundStyle(AppPalette.ink)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppPalette.borderStrong, lineWidth: 1)
        )
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        HStack(spacing: 6) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Button {
                    Haptics.light()
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 19, weight: .semibold))
                        Text(tab.rawValue.capitalized)
                            .font(AppType.caption)
                    }
                    .foregroundStyle(selectedTab == tab ? .black : AppPalette.tabIdle)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(selectedTab == tab ? AppPalette.card : AppPalette.pillIdle)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(PressableScaleStyle())
            }
        }
        .padding(8)
        .background(AppPalette.surface)
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppPalette.borderSoft, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
    }
}

struct ActionPill: View {
    let title: String
    let systemImage: String
    let filled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: systemImage)
                Text(title)
            }
            .font(AppType.bodyStrong)
            .foregroundStyle(filled ? .white : .black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(filled ? AppPalette.ink : AppPalette.card)
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(AppPalette.borderStrong, lineWidth: 1)
            )
        }
        .buttonStyle(PressableScaleStyle())
    }
}

struct StatsRow: View {
    let liked: Int
    let passed: Int

    var body: some View {
        HStack(spacing: 12) {
            StatBlock(title: "Liked", value: "\(liked)")
            StatBlock(title: "Passed", value: "\(passed)")
            StatBlock(title: "Match chance", value: "\(min(95, 50 + liked * 7))%")
        }
    }
}

struct StatBlock: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value)
                .font(AppType.statValue)
            Text(title)
                .font(AppType.caption)
                .foregroundStyle(.gray)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppPalette.card)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(AppPalette.borderSoft, lineWidth: 1)
        )
    }
}

struct PersonListItem: View {
    let profile: Profile
    let subtitle: String

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(AppPalette.cardSecondary)
                .frame(width: 40, height: 40)
                .overlay {
                    Text(String(profile.name.prefix(1)))
                        .font(AppType.bodyStrong)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text("\(profile.name), \(profile.age)")
                    .font(AppType.bodyStrong)
                Text(subtitle)
                    .font(AppType.captionStrong)
                    .foregroundStyle(.gray)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.gray)
        }
    }
}

struct ChatRow: View {
    let name: String
    let message: String
    let time: String

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(AppPalette.cardSecondary)
                .frame(width: 44, height: 44)
                .overlay {
                    Text(String(name.prefix(1)))
                        .font(AppType.bodyStrong)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(AppType.bodyStrong)
                Text(message)
                    .font(AppType.captionStrong)
                    .foregroundStyle(.gray)
            }
            Spacer()
            Text(time)
                .font(AppType.caption)
                .foregroundStyle(.gray)
        }
    }
}

struct PreferenceRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text(value)
                .foregroundStyle(.gray)
        }
        .font(AppType.bodyStrong)
    }
}

struct EmptyState: View {
    let text: String

    var body: some View {
        Text(text)
            .font(AppType.body)
            .foregroundStyle(.gray)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 6)
    }
}

struct MatchOverlay: View {
    let profile: Profile
    let messageAction: () -> Void
    let dismissAction: () -> Void
    @State private var pulseHeart = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.78).ignoresSafeArea()

            VStack(spacing: 14) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(AppPalette.card)
                    .scaleEffect(pulseHeart ? 1.08 : 0.9)
                Text("It's a Match")
                    .font(AppType.hero)
                Text("You and \(profile.name) liked each other.")
                    .font(AppType.bodyStrong)
                    .foregroundStyle(AppPalette.subtext)
                Text("Start with a comment on one of their prompts.")
                    .font(AppType.captionStrong)
                    .foregroundStyle(AppPalette.muted)
                    .multilineTextAlignment(.center)

                Button("Send a message", action: messageAction)
                    .font(AppType.bodyStrong)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(AppPalette.card)
                    .clipShape(Capsule())
                    .buttonStyle(PressableScaleStyle())

                Button("Keep swiping", action: dismissAction)
                    .font(AppType.bodyStrong)
                    .foregroundStyle(.white)
                    .buttonStyle(PressableScaleStyle())
            }
            .padding(22)
            .frame(maxWidth: 340)
            .background(AppPalette.surfaceRaised)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(AppPalette.borderStrong, lineWidth: 1)
            )
            .padding(20)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    pulseHeart = true
                }
            }
        }
    }
}
