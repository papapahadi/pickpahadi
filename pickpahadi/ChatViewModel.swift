import Foundation
import Combine

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var conversations: [ChatConversation] = []
    @Published var messagesByConversation: [UUID: [ChatMessage]] = [:]
    @Published var isLoadingConversations = false
    @Published var loadingConversationIDs: Set<UUID> = []

    private let service: ChatServiceProtocol
    private var hasLoadedInitial = false

    init(service: ChatServiceProtocol = MockChatService()) {
        self.service = service
    }

    func loadConversationsIfNeeded() async {
        guard !hasLoadedInitial else { return }
        await loadConversations()
        hasLoadedInitial = true
    }

    func loadConversations() async {
        isLoadingConversations = true
        defer { isLoadingConversations = false }

        do {
            conversations = try await service.fetchConversations()
        } catch {
            conversations = []
        }
    }

    func loadMessages(for conversationID: UUID) async {
        guard !loadingConversationIDs.contains(conversationID) else { return }
        loadingConversationIDs.insert(conversationID)
        defer { loadingConversationIDs.remove(conversationID) }

        do {
            let messages = try await service.fetchMessages(conversationID: conversationID)
            messagesByConversation[conversationID] = messages
            markConversationAsRead(conversationID)
        } catch {
            messagesByConversation[conversationID] = messagesByConversation[conversationID] ?? []
        }
    }

    func messages(for conversationID: UUID) -> [ChatMessage] {
        messagesByConversation[conversationID] ?? []
    }

    func sendMessage(_ text: String, in conversationID: UUID) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let optimistic = ChatMessage(
            id: UUID(),
            conversationID: conversationID,
            sender: .me,
            text: trimmed,
            sentAt: Date(),
            deliveryState: .sending
        )

        messagesByConversation[conversationID, default: []].append(optimistic)
        updateConversationPreview(conversationID: conversationID, text: trimmed, at: optimistic.sentAt)

        do {
            let sent = try await service.sendMessage(conversationID: conversationID, text: trimmed)
            replaceMessage(in: conversationID, tempID: optimistic.id, with: sent)
        } catch {
            markMessageFailed(in: conversationID, messageID: optimistic.id)
        }
    }

    private func replaceMessage(in conversationID: UUID, tempID: UUID, with sent: ChatMessage) {
        guard var messages = messagesByConversation[conversationID],
              let idx = messages.firstIndex(where: { $0.id == tempID }) else { return }
        messages[idx] = sent
        messagesByConversation[conversationID] = messages
    }

    private func markMessageFailed(in conversationID: UUID, messageID: UUID) {
        guard var messages = messagesByConversation[conversationID],
              let idx = messages.firstIndex(where: { $0.id == messageID }) else { return }
        messages[idx].deliveryState = .failed
        messagesByConversation[conversationID] = messages
    }

    private func updateConversationPreview(conversationID: UUID, text: String, at date: Date) {
        guard let idx = conversations.firstIndex(where: { $0.id == conversationID }) else { return }
        conversations[idx].lastMessageText = text
        conversations[idx].lastMessageAt = date
        conversations[idx].unreadCount = 0
        conversations.sort { $0.lastMessageAt > $1.lastMessageAt }
    }

    private func markConversationAsRead(_ conversationID: UUID) {
        guard let idx = conversations.firstIndex(where: { $0.id == conversationID }) else { return }
        conversations[idx].unreadCount = 0
    }
}
