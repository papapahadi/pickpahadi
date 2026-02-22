import Foundation

enum SampleData {
    static let profiles: [Profile] = [
        Profile(
            name: "Aarohi",
            age: 25,
            city: "New York",
            bio: "Product designer who plans weekend hikes and cooks with too much garlic.",
            prompts: [
                Prompt(question: "The way to win me over is", answer: "Good banter and showing up on time."),
                Prompt(question: "I know the best spot in town for", answer: "Masala chai and city skyline views."),
                Prompt(question: "I get way too excited about", answer: "Sunrise train rides to random places.")
            ],
            compatibilityScore: 91,
            isRecentlyActive: true
        ),
        Profile(
            name: "Maya",
            age: 27,
            city: "Seattle",
            bio: "Clinical researcher, film buff, and Sunday farmer's market regular.",
            prompts: [
                Prompt(question: "A shower thought I recently had", answer: "Texting style is its own love language."),
                Prompt(question: "Typical Sunday", answer: "Coffee, museum, and writing postcards."),
                Prompt(question: "I want someone who", answer: "Can communicate clearly and laugh easily.")
            ],
            compatibilityScore: 88,
            isRecentlyActive: false
        ),
        Profile(
            name: "Naina",
            age: 24,
            city: "Chicago",
            bio: "Software engineer, chess player, and amateur street photographer.",
            prompts: [
                Prompt(question: "I recently discovered that", answer: "I enjoy running at 6 AM."),
                Prompt(question: "Dating me is like", answer: "A playlist with no skips."),
                Prompt(question: "I challenge you to", answer: "Beat me in a blitz game.")
            ],
            compatibilityScore: 94,
            isRecentlyActive: true
        ),
        Profile(
            name: "Kavya",
            age: 28,
            city: "Austin",
            bio: "Founder mode in the week, pottery class on weekends.",
            prompts: [
                Prompt(question: "Let's make sure we", answer: "Do one new thing every month together."),
                Prompt(question: "Green flags I look for", answer: "Kindness to servers and curious questions."),
                Prompt(question: "My best travel story", answer: "Missed a bus, found a hidden jazz bar.")
            ],
            compatibilityScore: 86,
            isRecentlyActive: true
        )
    ]
}
