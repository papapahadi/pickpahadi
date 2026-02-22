import Foundation

protocol ChatServiceProtocol {
    func fetchConversations() async throws -> [ChatConversation]
    func fetchMessages(conversationID: UUID) async throws -> [ChatMessage]
    func sendMessage(conversationID: UUID, text: String) async throws -> ChatMessage
}

final class MockChatService: ChatServiceProtocol {
    private var conversations: [ChatConversation]
    private var messagesByConversation: [UUID: [ChatMessage]]

    init() {
        let now = Date()

        let c1 = ChatConversation(
            id: UUID(),
            participantName: "Aarohi",
            lastMessageText: "Love that spot. Friday works?",
            lastMessageAt: now.addingTimeInterval(-420),
            unreadCount: 2,
            isOnline: true
        )
        let c2 = ChatConversation(
            id: UUID(),
            participantName: "Naina",
            lastMessageText: "Rematch tonight?",
            lastMessageAt: now.addingTimeInterval(-3900),
            unreadCount: 0,
            isOnline: false
        )
        let c3 = ChatConversation(
            id: UUID(),
            participantName: "Maya",
            lastMessageText: "Museum + coffee sounds perfect.",
            lastMessageAt: now.addingTimeInterval(-86400),
            unreadCount: 1,
            isOnline: true
        )

        self.conversations = [c1, c2, c3].sorted { $0.lastMessageAt > $1.lastMessageAt }
        self.messagesByConversation = [
            c1.id: [
                ChatMessage(id: UUID(), conversationID: c1.id, sender: .other, text: "Found a cozy cafe in SoHo.", sentAt: now.addingTimeInterval(-1800), deliveryState: .sent),
                ChatMessage(id: UUID(), conversationID: c1.id, sender: .me, text: "Nice, I'm in. Which one?", sentAt: now.addingTimeInterval(-1200), deliveryState: .sent),
                ChatMessage(id: UUID(), conversationID: c1.id, sender: .other, text: "Love that spot. Friday works?", sentAt: now.addingTimeInterval(-420), deliveryState: .sent)
            ],
            c2.id: [
                ChatMessage(id: UUID(), conversationID: c2.id, sender: .me, text: "I still think I had that endgame.", sentAt: now.addingTimeInterval(-7200), deliveryState: .sent),
                ChatMessage(id: UUID(), conversationID: c2.id, sender: .other, text: "Rematch tonight?", sentAt: now.addingTimeInterval(-3900), deliveryState: .sent)
            ],
            c3.id: [
                ChatMessage(id: UUID(), conversationID: c3.id, sender: .other, text: "Museum + coffee sounds perfect.", sentAt: now.addingTimeInterval(-86400), deliveryState: .sent)
            ]
        ]
    }

    func fetchConversations() async throws -> [ChatConversation] {
        try await Task.sleep(nanoseconds: 180_000_000)
        return conversations.sorted { $0.lastMessageAt > $1.lastMessageAt }
    }

    func fetchMessages(conversationID: UUID) async throws -> [ChatMessage] {
        try await Task.sleep(nanoseconds: 130_000_000)
        return (messagesByConversation[conversationID] ?? []).sorted { $0.sentAt < $1.sentAt }
    }

    func sendMessage(conversationID: UUID, text: String) async throws -> ChatMessage {
        try await Task.sleep(nanoseconds: 220_000_000)
        let sent = ChatMessage(
            id: UUID(),
            conversationID: conversationID,
            sender: .me,
            text: text,
            sentAt: Date(),
            deliveryState: .sent
        )

        messagesByConversation[conversationID, default: []].append(sent)
        if let idx = conversations.firstIndex(where: { $0.id == conversationID }) {
            conversations[idx].lastMessageText = text
            conversations[idx].lastMessageAt = sent.sentAt
            conversations[idx].unreadCount = 0
        }

        return sent
    }
}
