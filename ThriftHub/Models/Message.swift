import Foundation

struct Message: Identifiable, Codable {
    var id: String
    var senderId: String
    var receiverId: String
    var text: String
    var timestamp: Date
    var isRead: Bool
    var attachmentURL: String?
    var productId: String?
    
    // Computed property to determine if message is from current user (not stored)
    var isFromCurrentUser: Bool {
        // This would be implemented to compare senderId with current user's ID
        // For now, we'll use it in the UI and set it manually in previews
        return false
    }
}

struct Conversation: Identifiable, Codable {
    var id: String
    var participants: [User]
    var lastMessage: Message
    var createdAt: Date
    var productId: String?
    
    // Returns the other user in the conversation (not the current user)
    func otherParticipant(currentUserId: String) -> User? {
        return participants.first { $0.id != currentUserId }
    }
} 