import Foundation

enum MessageSender: String, Codable, Hashable {
    case me
    case other
}

enum MessageDeliveryState: String, Codable, Hashable {
    case sending
    case sent
    case failed
}

struct ChatConversation: Identifiable, Hashable {
    let id: UUID
    let participantName: String
    var lastMessageText: String
    var lastMessageAt: Date
    var unreadCount: Int
    let isOnline: Bool
}

struct ChatMessage: Identifiable, Hashable {
    let id: UUID
    let conversationID: UUID
    let sender: MessageSender
    var text: String
    var sentAt: Date
    var deliveryState: MessageDeliveryState
}
