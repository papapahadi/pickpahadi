import SwiftUI

struct LikesAndMatchesView: View {
    let likedProfiles: [Profile]
    let passedProfiles: [Profile]

    private var topMatches: [Profile] {
        likedProfiles.filter { $0.compatibilityScore >= 90 }
    }

    var body: some View {
        VStack(spacing: 14) {
            HeaderBar(title: "Likes", subtitle: "Your activity and potential matches")

            ScrollView {
                VStack(spacing: 14) {
                    StatsRow(liked: likedProfiles.count, passed: passedProfiles.count)

                    SectionCard(title: "Recently liked") {
                        if likedProfiles.isEmpty {
                            EmptyState(text: "No likes yet. Start discovering people.")
                        } else {
                            ForEach(likedProfiles) { profile in
                                PersonListItem(profile: profile, subtitle: "\(profile.compatibilityScore)% match")
                            }
                        }
                    }

                    SectionCard(title: "Potential matches") {
                        if topMatches.isEmpty {
                            EmptyState(text: "Like people with shared interests to unlock matches.")
                        } else {
                            ForEach(topMatches) { profile in
                                PersonListItem(profile: profile, subtitle: "High compatibility")
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 10)
            }
        }
    }
}
