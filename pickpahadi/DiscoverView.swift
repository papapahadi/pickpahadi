import SwiftUI

struct DiscoverView: View {
    @Binding var deck: [Profile]
    @Binding var likedProfiles: [Profile]
    @Binding var passedProfiles: [Profile]
    @Binding var newMatch: Profile?
    @State private var comment: String = ""
    @State private var cardOffset: CGSize = .zero
    @State private var isCommittingSwipe = false
    @State private var isHorizontalDrag = false

    var body: some View {
        VStack(spacing: 16) {
            HeaderBar(title: "Discover", subtitle: "People who match your vibe")

            if let profile = deck.first {
                ScrollView {
                    VStack(spacing: 16) {
                        DiscoveryCard(
                            profile: profile,
                            dragChanged: { value in
                                guard !isCommittingSwipe else { return }
                                if abs(value.translation.width) <= abs(value.translation.height) {
                                    isHorizontalDrag = false
                                    return
                                }
                                isHorizontalDrag = true
                                cardOffset.width = value.translation.width
                            },
                            dragEnded: { value in
                                guard !isCommittingSwipe else { return }
                                guard isHorizontalDrag else { return }
                                isHorizontalDrag = false
                                handleSwipeEnd(profile: profile, translation: value.translation.width)
                            }
                        )
                            .id(profile.id)
                            .offset(x: cardOffset.width, y: max(0, abs(cardOffset.width) * 0.08))
                            .rotationEffect(.degrees(cardOffset.width / 18))
                            .scaleEffect(max(0.94, 1 - abs(cardOffset.width) / 1200))
                            .overlay(alignment: .top) {
                                swipeLabel
                                    .padding(.top, 14)
                            }
                            .opacity(Double(max(CGFloat(0.75), 1 - abs(cardOffset.width) / 700)))
                            .animation(.interactiveSpring(response: 0.28, dampingFraction: 0.82), value: cardOffset)
                            .transition(.asymmetric(
                                insertion: .opacity.combined(with: .scale(scale: 0.98)),
                                removal: .move(edge: cardOffset.width >= 0 ? .trailing : .leading).combined(with: .opacity)
                            ))

                        HStack(spacing: 10) {
                            HStack(spacing: 8) {
                                Image(systemName: "text.bubble")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(.gray)
                                TextField("Comment on a prompt", text: $comment)
                                    .textFieldStyle(.plain)
                                    .font(AppType.body)
                            }
                            .padding(12)
                            .background(AppPalette.card.opacity(0.98))
                            .foregroundStyle(AppPalette.ink)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(AppPalette.borderStrong, lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

                            Button {
                                guard !isCommittingSwipe else { return }
                                like(profile)
                            } label: {
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 20, weight: .bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 54, height: 54)
                                    .background(AppPalette.ink)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(PressableScaleStyle())
                        }

                        HStack(spacing: 14) {
                            ActionPill(title: "Pass", systemImage: "xmark", filled: false) {
                                pass(profile)
                            }
                            ActionPill(title: "Like", systemImage: "heart.fill", filled: true) {
                                like(profile)
                            }
                        }
                        .padding(.bottom, 16)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 14)
                }
                .scrollIndicators(.hidden)
                .animation(.easeInOut(duration: 0.25), value: deck.count)
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 44))
                    Text("You're all caught up.")
                        .font(AppType.sectionTitle)
                    Text("Come back later to discover more people.")
                        .font(AppType.body)
                        .foregroundStyle(AppPalette.muted)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    private func pass(_ profile: Profile) {
        guard deck.first?.id == profile.id else { return }
        Haptics.soft()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.88)) {
            passedProfiles.insert(profile, at: 0)
            deck.removeFirst()
            cardOffset = .zero
            isCommittingSwipe = false
        }
    }

    private func like(_ profile: Profile) {
        guard deck.first?.id == profile.id else { return }
        Haptics.medium()
        withAnimation(.spring(response: 0.35, dampingFraction: 0.88)) {
            likedProfiles.insert(profile, at: 0)
            deck.removeFirst()
            if profile.compatibilityScore >= 90 {
                newMatch = profile
                Haptics.success()
            }
            comment = ""
            cardOffset = .zero
            isCommittingSwipe = false
        }
    }
    
    private var swipeLabel: some View {
        Group {
            if cardOffset.width > 70 {
                Text("LIKE")
                    .font(AppType.captionStrong)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 5)
                    .background(Color.black)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
                    .transition(.opacity)
            } else if cardOffset.width < -70 {
                Text("PASS")
                    .font(AppType.captionStrong)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 5)
                    .background(Color.gray.opacity(0.9))
                    .foregroundStyle(.black)
                    .clipShape(Capsule())
                    .transition(.opacity)
            }
        }
    }

    private func handleSwipeEnd(profile: Profile, translation: CGFloat) {
        let threshold: CGFloat = 120
        if translation > threshold {
            isCommittingSwipe = true
            withAnimation(.spring(response: 0.2, dampingFraction: 0.95)) {
                cardOffset.width = 620
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                like(profile)
            }
        } else if translation < -threshold {
            isCommittingSwipe = true
            withAnimation(.spring(response: 0.2, dampingFraction: 0.95)) {
                cardOffset.width = -620
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                pass(profile)
            }
        } else {
            withAnimation(.interactiveSpring(response: 0.3, dampingFraction: 0.82)) {
                cardOffset = .zero
            }
        }
    }
}

struct DiscoveryCard: View {
    let profile: Profile
    let dragChanged: (DragGesture.Value) -> Void
    let dragEnded: (DragGesture.Value) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            ZStack(alignment: .bottomLeading) {
                LinearGradient(
                    colors: [AppPalette.card, AppPalette.cardSecondary],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 384)
                .overlay(alignment: .topTrailing) {
                    Text("\(profile.compatibilityScore)%")
                        .font(AppType.captionStrong)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Color.black)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                        .padding(14)
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("\(profile.name), \(profile.age)")
                            .font(AppType.profileHero)
                            .kerning(0.2)
                        if profile.isRecentlyActive {
                            Circle()
                                .fill(Color.gray)
                                .frame(width: 9, height: 9)
                        }
                    }
                    HStack(spacing: 6) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 12, weight: .semibold))
                        Text(profile.city)
                    }
                    .font(AppType.captionStrong)
                    .foregroundStyle(.gray)
                    Text(profile.bio)
                        .font(AppType.body)
                        .foregroundStyle(.primary)
                        .lineLimit(3)
                        .lineSpacing(2)
                }
                .padding(16)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(AppPalette.borderStrong, lineWidth: 1)
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 12)
                    .onChanged(dragChanged)
                    .onEnded(dragEnded)
            )

            ForEach(profile.prompts) { prompt in
                VStack(alignment: .leading, spacing: 8) {
                    Text(prompt.question)
                        .font(AppType.caption)
                        .textCase(.uppercase)
                        .tracking(0.8)
                        .foregroundStyle(.gray)
                    Text(prompt.answer)
                        .font(AppType.promptAnswer)
                        .lineSpacing(2)
                }
                .padding(15)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppPalette.card)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(AppPalette.borderStrong, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
    }
}
