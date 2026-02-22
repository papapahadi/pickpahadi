import Foundation

enum AppTab: String, CaseIterable {
    case discover
    case likes
    case inbox
    case profile

    var icon: String {
        switch self {
        case .discover: return "sparkles.rectangle.stack"
        case .likes: return "heart"
        case .inbox: return "bubble.left.and.bubble.right"
        case .profile: return "person.crop.circle"
        }
    }
}

struct Prompt: Identifiable {
    let id = UUID()
    let question: String
    let answer: String
}

struct Profile: Identifiable {
    let id = UUID()
    let name: String
    let age: Int
    let city: String
    let bio: String
    let prompts: [Prompt]
    let compatibilityScore: Int
    let isRecentlyActive: Bool
}
