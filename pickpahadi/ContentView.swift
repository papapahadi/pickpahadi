import SwiftUI

struct ContentView: View {
    @StateObject private var chatViewModel = ChatViewModel()
    @State private var selectedTab: AppTab = .discover
    @State private var deck: [Profile] = SampleData.profiles
    @State private var likedProfiles: [Profile] = []
    @State private var passedProfiles: [Profile] = []
    @State private var newMatch: Profile?
    @State private var profileName: String = "Jatin Singh"
    @State private var profileAge: String = "26"
    @State private var profileCity: String = "New York"
    @State private var profileBio: String = "Coffee, code, and weekend walks by the river."
    @State private var profilePrompt1: String = "The way to win me over is great banter and consistency."
    @State private var profilePrompt2: String = "A life goal of mine is building something meaningful."
    @State private var profilePrompt3: String = "We'll get along if you're curious and kind."
    
    private var tabTransition: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing).combined(with: .opacity),
            removal: .move(edge: .leading).combined(with: .opacity)
        )
    }

    var body: some View {
        ZStack {
            AppPalette.background.ignoresSafeArea()

            VStack(spacing: 0) {
                ZStack {
                    switch selectedTab {
                    case .discover:
                        DiscoverView(
                            deck: $deck,
                            likedProfiles: $likedProfiles,
                            passedProfiles: $passedProfiles,
                            newMatch: $newMatch
                        )
                        .transition(tabTransition)
                    case .likes:
                        LikesAndMatchesView(likedProfiles: likedProfiles, passedProfiles: passedProfiles)
                            .transition(tabTransition)
                    case .inbox:
                        InboxView(viewModel: chatViewModel)
                            .transition(tabTransition)
                    case .profile:
                        ProfileView(
                            profileName: $profileName,
                            profileAge: $profileAge,
                            profileCity: $profileCity,
                            profileBio: $profileBio,
                            profilePrompt1: $profilePrompt1,
                            profilePrompt2: $profilePrompt2,
                            profilePrompt3: $profilePrompt3
                        )
                            .transition(tabTransition)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .animation(.spring(response: 0.34, dampingFraction: 0.9), value: selectedTab)

                CustomTabBar(selectedTab: $selectedTab)
            }

            if let match = newMatch {
                MatchOverlay(profile: match) {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        newMatch = nil
                    }
                    selectedTab = .inbox
                } dismissAction: {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        newMatch = nil
                    }
                }
                .transition(.opacity.combined(with: .scale))
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            ContentView()
                .preferredColorScheme(.dark)
                .previewDisplayName("Main App")

            ContentView()
                .preferredColorScheme(.dark)
                .previewDevice("iPhone SE (3rd generation)")
                .previewDisplayName("iPhone SE")
        }
    }
}
