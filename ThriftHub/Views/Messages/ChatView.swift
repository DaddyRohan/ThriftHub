import SwiftUI

struct ChatView: View {
    @ObservedObject var messageService: MessageService
    let conversationId: String
    let otherUser: User
    let currentUser: User
    
    @State private var messageText = ""
    @FocusState private var messageFieldIsFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Chat messages
            ScrollViewReader { scrollProxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(messageService.messages) { message in
                            MessageBubble(message: message, isFromCurrentUser: message.senderId == currentUser.id)
                                .id(message.id)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                }
                .onChange(of: messageService.messages.count) { _ in
                    if let lastMessage = messageService.messages.last {
                        withAnimation {
                            scrollProxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
                .background(Color.Thrift.backgroundFallback.opacity(0.5))
            }
            
            // Message input field
            messageInputField
        }
        .navigationTitle(otherUser.username)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 10, height: 10)
                    
                    Text("Online")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }
        }
        .onAppear {
            messageService.fetchMessages(for: conversationId)
        }
    }
    
    private var messageInputField: some View {
        VStack(spacing: 0) {
            Divider()
            
            HStack(spacing: 12) {
                // Attachment button
                Button {
                    // Add attachment functionality
                } label: {
                    Image(systemName: "paperclip")
                        .font(.system(size: 20))
                        .foregroundColor(.Thrift.primaryFallback)
                }
                
                // Text field
                TextField("Type a message...", text: $messageText)
                    .padding(10)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(20)
                    .focused($messageFieldIsFocused)
                    .submitLabel(.send)
                    .onSubmit {
                        sendMessage()
                    }
                
                // Send button
                Button {
                    sendMessage()
                } label: {
                    Image(systemName: "paperplane.fill")
                        .font(.system(size: 20))
                        .foregroundColor(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .gray : .Thrift.primaryFallback)
                }
                .disabled(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .background(Color.white)
        }
    }
    
    private func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        // Send the message
        messageService.sendMessage(
            text: messageText,
            in: conversationId,
            from: currentUser.id,
            to: otherUser.id
        )
        
        // Clear the message field
        messageText = ""
    }
}

struct MessageBubble: View {
    let message: Message
    let isFromCurrentUser: Bool
    
    var body: some View {
        HStack {
            if isFromCurrentUser {
                Spacer()
            }
            
            VStack(alignment: isFromCurrentUser ? .trailing : .leading, spacing: 4) {
                Text(message.text)
                    .font(.system(size: 16))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        isFromCurrentUser ?
                        Color.Thrift.primaryFallback :
                        Color.white
                    )
                    .foregroundColor(isFromCurrentUser ? .white : .primary)
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 1)
                
                Text(formatMessageTime(message.timestamp))
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                    .padding(.horizontal, 4)
            }
            
            if !isFromCurrentUser {
                Spacer()
            }
        }
        .padding(.horizontal, 4)
    }
    
    private func formatMessageTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }
}

struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            ChatView(
                messageService: MessageService(),
                conversationId: "conv1",
                otherUser: User(
                    id: "seller456",
                    username: "vintage_nepal",
                    email: "seller@example.com",
                    phone: nil,
                    profileImageURL: nil,
                    address: nil,
                    rating: 4.8,
                    reviewCount: 47,
                    dateJoined: Date(),
                    isVerified: true
                ),
                currentUser: User(
                    id: "ROHAN263",
                    username: "Rohan_thrifter",
                    email: "user@example.com",
                    phone: nil,
                    profileImageURL: nil,
                    address: nil,
                    rating: 4.5,
                    reviewCount: 12,
                    dateJoined: Date(),
                    isVerified: false
                )
            )
        }
    }
} 