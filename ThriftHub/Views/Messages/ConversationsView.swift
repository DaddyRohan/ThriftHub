import SwiftUI

struct ConversationsView: View {
    @ObservedObject var messageService: MessageService
    @ObservedObject var authService: AuthService
    @State private var showingNewMessage = false
    @State private var searchText = ""
    
    private var filteredConversations: [Conversation] {
        if searchText.isEmpty {
            return messageService.conversations
        } else {
            return messageService.conversations.filter { conversation in
                // If currentUserId exists, find the other participant
                if let currentUserId = authService.currentUser?.id,
                   let otherUser = conversation.otherParticipant(currentUserId: currentUserId) {
                    return otherUser.username.lowercased().contains(searchText.lowercased())
                }
                return false
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                searchBar
                
                if messageService.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(1.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if filteredConversations.isEmpty {
                    emptyStateView
                } else {
                    // Conversations list
                    List {
                        ForEach(filteredConversations) { conversation in
                            NavigationLink(destination: {
                                if let currentUserId = authService.currentUser?.id,
                                   let otherUser = conversation.otherParticipant(currentUserId: currentUserId) {
                                    ChatView(
                                        messageService: messageService,
                                        conversationId: conversation.id,
                                        otherUser: otherUser,
                                        currentUser: authService.currentUser!
                                    )
                                }
                            }) {
                                ConversationRow(
                                    conversation: conversation,
                                    currentUserId: authService.currentUser?.id ?? ""
                                )
                            }
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Messages")
            .background(Color.Thrift.backgroundFallback.edgesIgnoringSafeArea(.all))
            .onAppear {
                if let currentUser = authService.currentUser {
                    messageService.fetchConversations(for: currentUser.id)
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingNewMessage = true
                    } label: {
                        Image(systemName: "square.and.pencil")
                    }
                }
            }
            // In a real app, this would link to a view for creating a new conversation
            .sheet(isPresented: $showingNewMessage) {
                Text("New Message View would go here")
                    .presentationDetents([.medium, .large])
            }
        }
    }
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
                .padding(.leading, 8)
            
            TextField("Search conversations...", text: $searchText)
                .padding(.vertical, 10)
            
            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                        .padding(.trailing, 8)
                }
            }
        }
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
        .padding()
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "message")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
                .padding(.bottom, 20)
            
            Text("No Messages Yet")
                .font(.system(size: 20, weight: .medium))
            
            Text("When you start conversations with sellers or buyers, they will appear here.")
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 50)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ConversationRow: View {
    let conversation: Conversation
    let currentUserId: String
    
    var body: some View {
        HStack(spacing: 12) {
            // User avatar
            if let otherUser = conversation.otherParticipant(currentUserId: currentUserId) {
                if let imageURL = otherUser.profileImageURL {
                    AsyncImage(url: URL(string: imageURL)) { phase in
                        switch phase {
                        case .empty:
                            Circle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 56, height: 56)
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 56, height: 56)
                                .clipShape(Circle())
                        case .failure:
                            Circle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 56, height: 56)
                                .overlay(
                                    Text(otherUser.username.prefix(1).uppercased())
                                        .foregroundColor(.gray)
                                        .font(.system(size: 24, weight: .medium))
                                )
                        @unknown default:
                            Circle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 56, height: 56)
                        }
                    }
                } else {
                    Circle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 56, height: 56)
                        .overlay(
                            Text(otherUser.username.prefix(1).uppercased())
                                .foregroundColor(.gray)
                                .font(.system(size: 24, weight: .medium))
                        )
                }
                
                // Conversation details
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(otherUser.username)
                            .font(.system(size: 16, weight: .semibold))
                        
                        Spacer()
                        
                        Text(formatDate(conversation.lastMessage.timestamp))
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        // If the last message is from the current user, add "You: " prefix
                        if conversation.lastMessage.senderId == currentUserId {
                            Text("You: ")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.gray)
                        }
                        
                        Text(conversation.lastMessage.text)
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        // Unread message indicator
                        if !conversation.lastMessage.isRead && conversation.lastMessage.senderId != currentUserId {
                            Circle()
                                .fill(Color.Thrift.primaryFallback)
                                .frame(width: 10, height: 10)
                        }
                    }
                }
            } else {
                Text("Unknown User")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
        )
        .padding(.horizontal)
    }
    
    private func formatDate(_ date: Date) -> String {
        let calendar = Calendar.current
        
        if calendar.isDateInToday(date) {
            let formatter = DateFormatter()
            formatter.dateFormat = "h:mm a"
            return formatter.string(from: date)
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MM/dd/yy"
            return formatter.string(from: date)
        }
    }
}

struct ConversationsView_Previews: PreviewProvider {
    static var previews: some View {
        let authService = AuthService()
        authService.login(email: "user@example.com", password: "password")
        
        let messageService = MessageService()
        
        return ConversationsView(messageService: messageService, authService: authService)
    }
} 