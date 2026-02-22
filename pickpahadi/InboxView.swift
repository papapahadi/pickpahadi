import SwiftUI

struct InboxView: View {
    @ObservedObject var viewModel: ChatViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                HeaderBar(title: "Inbox", subtitle: "Keep conversations moving")

                ScrollView {
                    VStack(spacing: 12) {
                        if viewModel.isLoadingConversations {
                            SectionCard(title: "Loading chats") {
                                HStack(spacing: 10) {
                                    ProgressView()
                                    Text("Fetching your conversations...")
                                        .font(AppType.body)
                                        .foregroundStyle(.gray)
                                }
                            }
                        } else if viewModel.conversations.isEmpty {
                            SectionCard(title: "No chats yet") {
                                EmptyState(text: "When you match, your conversations start here.")
                            }
                        } else {
                            SectionCard(title: "Active conversations") {
                                ForEach(viewModel.conversations) { conversation in
                                    NavigationLink(value: conversation) {
                                        ConversationRow(conversation: conversation)
                                    }
                                    .buttonStyle(.plain)

                                    if conversation.id != viewModel.conversations.last?.id {
                                        Divider().overlay(Color.gray.opacity(0.4))
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
                }
                .scrollIndicators(.hidden)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .task {
                await viewModel.loadConversationsIfNeeded()
            }
            .navigationDestination(for: ChatConversation.self) { conversation in
                ChatThreadView(viewModel: viewModel, conversation: conversation)
            }
        }
    }
}

private struct ConversationRow: View {
    let conversation: ChatConversation

    var body: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(AppPalette.cardSecondary)
                .frame(width: 46, height: 46)
                .overlay {
                    Text(String(conversation.participantName.prefix(1)))
                        .font(AppType.bodyStrong)
                }
                .overlay(alignment: .bottomTrailing) {
                    if conversation.isOnline {
                        Circle()
                            .fill(.green)
                            .frame(width: 10, height: 10)
                            .overlay {
                                Circle().stroke(Color.white, lineWidth: 2)
                            }
                    }
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(conversation.participantName)
                    .font(AppType.bodyStrong)
                Text(conversation.lastMessageText)
                    .font(AppType.captionStrong)
                    .foregroundStyle(.gray)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(Self.timeFormatter.localizedString(for: conversation.lastMessageAt, relativeTo: Date()))
                    .font(AppType.caption)
                    .foregroundStyle(.gray)
                if conversation.unreadCount > 0 {
                    Text("\(conversation.unreadCount)")
                        .font(AppType.caption)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(Color.black)
                        .clipShape(Capsule())
                }
            }
        }
    }

    private static let timeFormatter: RelativeDateTimeFormatter = {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter
    }()
}

private struct ChatThreadView: View {
    @ObservedObject var viewModel: ChatViewModel
    let conversation: ChatConversation

    @State private var draft = ""

    var body: some View {
        VStack(spacing: 0) {
            threadHeader

            Divider().overlay(Color.gray.opacity(0.35))

            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 10) {
                        let messages = viewModel.messages(for: conversation.id)
                        if messages.isEmpty {
                            Text("Start the conversation.")
                                .font(AppType.body)
                                .foregroundStyle(.gray)
                                .padding(.top, 28)
                        } else {
                            ForEach(messages) { message in
                                MessageBubble(message: message)
                                    .id(message.id)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
                .background(AppPalette.background)
                .onChange(of: viewModel.messages(for: conversation.id).count) { _, _ in
                    if let last = viewModel.messages(for: conversation.id).last {
                        withAnimation(.easeOut(duration: 0.2)) {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }

            composer
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .task {
            await viewModel.loadMessages(for: conversation.id)
        }
    }

    private var threadHeader: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(AppPalette.cardSecondary)
                .frame(width: 34, height: 34)
                .overlay {
                    Text(String(conversation.participantName.prefix(1)))
                        .font(AppType.captionStrong)
                }

            VStack(alignment: .leading, spacing: 1) {
                Text(conversation.participantName)
                    .font(AppType.bodyStrong)
                    .foregroundStyle(.white)
                Text(conversation.isOnline ? "Online" : "Away")
                    .font(AppType.caption)
                    .foregroundStyle(.gray)
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private var composer: some View {
        HStack(spacing: 10) {
            TextField("Type a message...", text: $draft)
                .font(AppType.body)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(AppPalette.card)
                .foregroundStyle(.black)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(AppPalette.borderSoft, lineWidth: 1))

            Button {
                let outgoing = draft
                draft = ""
                Task {
                    await viewModel.sendMessage(outgoing, in: conversation.id)
                }
            } label: {
                Image(systemName: "arrow.up")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(Color.black)
                    .clipShape(Circle())
            }
            .buttonStyle(PressableScaleStyle())
            .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1)
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(AppPalette.surface)
    }
}

private struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.sender == .me {
                Spacer(minLength: 44)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(message.text)
                    .font(AppType.body)
                    .foregroundStyle(message.sender == .me ? .white : .black)

                HStack(spacing: 6) {
                    Text(Self.timeFormatter.string(from: message.sentAt))
                        .font(AppType.caption)
                        .foregroundStyle(message.sender == .me ? Color.white.opacity(0.75) : .gray)

                    if message.sender == .me {
                        Text(statusLabel)
                            .font(AppType.caption)
                            .foregroundStyle(Color.white.opacity(0.75))
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(message.sender == .me ? Color.black : AppPalette.card)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            if message.sender == .other {
                Spacer(minLength: 44)
            }
        }
    }

    private var statusLabel: String {
        switch message.deliveryState {
        case .sending: return "Sending"
        case .sent: return "Sent"
        case .failed: return "Failed"
        }
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter
    }()
}
