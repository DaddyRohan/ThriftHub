import Foundation
import Combine

// Models for messaging API
struct ConversationsResponse: Decodable {
    let conversations: [Conversation]
    let total: Int
    let page: Int
    let pageSize: Int
}

struct MessagesResponse: Decodable {
    let messages: [Message]
    let total: Int
    let page: Int
    let pageSize: Int
}

struct SendMessageRequest: Encodable {
    let conversationId: String
    let text: String
    let productId: String?
    let attachmentURL: String?
}

struct CreateConversationRequest: Encodable {
    let productId: String?
    let receiverId: String
    let initialMessage: String
}

class MessageService: ObservableObject {
    @Published var conversations: [Conversation] = []
    @Published var currentConversation: Conversation?
    @Published var messages: [Message] = []
    @Published var isLoading: Bool = false
    @Published var error: String?
    
    // For Firebase calls
    private let firebaseService = FirebaseService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // Flag to use mock data (set to true during Firebase setup)
    private let useMockData = true
    
    // Mock data for seller
    private let mockSeller = User(
        id: "seller456",
        username: "vintage_nepal",
        email: "seller@example.com",
        phone: "+977 981-9876543",
        profileImageURL: "https://example.com/seller.jpg",
        address: User.Address(
            street: "Thamel",
            city: "Kathmandu",
            province: "Bagmati",
            postalCode: "44600"
        ),
        rating: 4.8,
        reviewCount: 47,
        dateJoined: Date().addingTimeInterval(-31536000), // ~1 year ago
        isVerified: true
    )
    
    // Mock data for buyer
    private let mockBuyer = User(
        id: "ROHAN263",
        username: "Rohan_thrifter",
        email: "user@example.com",
        phone: "+977 986-0401478",
        profileImageURL: "https://example.com/profile.jpg",
        address: User.Address(
            street: "Durbar Marg",
            city: "Kathmandu",
            province: "Bagmati",
            postalCode: "44600"
        ),
        rating: 4.5,
        reviewCount: 12,
        dateJoined: Date().addingTimeInterval(-15768000), // ~6 months ago
        isVerified: true
    )
    
    // Generate mock messages - Keep existing implementation
    private func generateMockMessages(conversationId: String, senderId: String, receiverId: String, count: Int) -> [Message] {
        var mockMessages: [Message] = []
        let now = Date()
        
        for i in 0..<count {
            let isFromSender = i % 2 == 0
            let message = Message(
                id: "msg\(conversationId)_\(i)",
                senderId: isFromSender ? senderId : receiverId,
                receiverId: isFromSender ? receiverId : senderId,
                text: isFromSender ? 
                    mockMessageTexts[i % mockMessageTexts.count] :
                    mockReplyTexts[i % mockReplyTexts.count],
                timestamp: now.addingTimeInterval(-Double(count - i) * 3600), // messages an hour apart
                isRead: true,
                attachmentURL: nil,
                productId: i < 2 ? "prod1" : nil // First two messages might be about a product
            )
            mockMessages.append(message)
        }
        
        return mockMessages
    }
    
    // Mock message texts - Keep existing implementation
    private let mockMessageTexts = [
        "Hi there! Is this item still available?",
        "I'm interested in buying this. Can we discuss the price?",
        "Do you deliver to Lalitpur?",
        "Great! Can I pick it up tomorrow?",
        "Do you have any more pictures of the product?",
        "Is the price negotiable?",
        "Can you describe the condition in more detail?",
        "Thank you for your quick response!"
    ]
    
    private let mockReplyTexts = [
        "Yes, it's still available!",
        "Sure, what's your offer?",
        "Yes, delivery to Lalitpur is possible for an extra 100रू",
        "Tomorrow works for pickup. What time?",
        "I'll send more photos shortly.",
        "I can reduce it by 10% at most.",
        "It's in excellent condition with minor wear on the edges.",
        "You're welcome! Let me know if you have more questions."
    ]
    
    // Mock conversations - Keep existing implementation
    private func generateMockConversations() -> [Conversation] {
        // Create mock messages for each conversation
        let conv1Messages = generateMockMessages(conversationId: "conv1", senderId: mockBuyer.id, receiverId: mockSeller.id, count: 8)
        let conv2Messages = generateMockMessages(conversationId: "conv2", senderId: mockBuyer.id, receiverId: "seller789", count: 5)
        
        // Other sellers
        let otherSeller = User(
            id: "seller789",
            username: "himalayan_crafts",
            email: "crafts@example.com",
            phone: "+977 980-1234567",
            profileImageURL: "https://example.com/seller2.jpg",
            address: User.Address(
                street: "New Road",
                city: "Pokhara",
                province: "Gandaki",
                postalCode: "33700"
            ),
            rating: 4.2,
            reviewCount: 26,
            dateJoined: Date().addingTimeInterval(-15768000), // ~6 months ago
            isVerified: true
        )
        
        // Create mock conversations
        return [
            Conversation(
                id: "conv1",
                participants: [mockBuyer, mockSeller],
                lastMessage: conv1Messages.last!,
                createdAt: Date().addingTimeInterval(-86400 * 3), // 3 days ago
                productId: "prod1"
            ),
            Conversation(
                id: "conv2",
                participants: [mockBuyer, otherSeller],
                lastMessage: conv2Messages.last!,
                createdAt: Date().addingTimeInterval(-86400 * 5), // 5 days ago
                productId: "prod3"
            )
        ]
    }
    
    // Fetch all conversations for the current user
    func fetchConversations(for userId: String) {
        isLoading = true
        
        if useMockData {
            fetchConversationsMock()
            return
        }
        
        // Use Firebase to fetch conversations
        firebaseService.fetchConversations(for: userId)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] messages in
                    // Process messages into conversations
                    // In a real implementation, you'd have a proper conversations structure in Firebase
                    self?.conversations = self?.generateMockConversations() ?? []
                }
            )
            .store(in: &cancellables)
    }
    
    // Fetch messages for a specific conversation
    func fetchMessages(for conversationId: String) {
        isLoading = true
        
        if useMockData {
            fetchMessagesMock(for: conversationId)
            return
        }
        
        // Find the conversation and set as current
        if let conversation = conversations.first(where: { $0.id == conversationId }) {
        currentConversation = conversation
        }
        
        // In a real app, you'd use Firebase to fetch messages
        // For now, just use mock data
        fetchMessagesMock(for: conversationId)
    }
    
    // Send a message in the current conversation
    func sendMessage(text: String, in conversationId: String, from senderId: String, to receiverId: String) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        isLoading = true
        
        if useMockData {
            sendMessageMock(text: text, in: conversationId, from: senderId, to: receiverId)
            return
        }
        
        // Create a new message
        let newMessage = Message(
            id: UUID().uuidString,
            senderId: senderId,
            receiverId: receiverId,
            text: text,
            timestamp: Date(),
            isRead: false,
            attachmentURL: nil,
            productId: currentConversation?.productId
        )
        
        // Use Firebase to send the message
        firebaseService.sendMessage(message: newMessage)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] message in
                    // Add the message to the local messages array
                    self?.messages.append(message)
                    
                    // Update the current conversation's last message
                    if let currentConversation = self?.currentConversation {
                        self?.currentConversation = Conversation(
                            id: currentConversation.id,
                            participants: currentConversation.participants,
                            lastMessage: message,
                            createdAt: currentConversation.createdAt,
                            productId: currentConversation.productId
                        )
                        
                        // Update the conversation in the list
                        if let index = self?.conversations.firstIndex(where: { $0.id == currentConversation.id }) {
                            self?.conversations[index] = self!.currentConversation!
                        }
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    // Start a new conversation with a seller about a product
    func startConversation(with receiverId: String, about productId: String?, initialMessage: String, from senderId: String) {
        guard !initialMessage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        isLoading = true
        
        if useMockData {
            startConversationMock(with: receiverId, about: productId, initialMessage: initialMessage, from: senderId)
            return
        }
        
        // In a real app, you'd use Firebase to create a new conversation
        // For now, just use mock data
        startConversationMock(with: receiverId, about: productId, initialMessage: initialMessage, from: senderId)
    }
    
    // MARK: - Mock Methods
    
    private func fetchConversationsMock() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            self.conversations = self.generateMockConversations()
            self.isLoading = false
        }
    }
    
    private func fetchMessagesMock(for conversationId: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }
            
            // Find the conversation
            if let conversation = self.conversations.first(where: { $0.id == conversationId }) {
                self.currentConversation = conversation
                
                // Generate mock messages for this conversation
                if let buyer = conversation.participants.first(where: { $0.id == self.mockBuyer.id }),
                   let seller = conversation.participants.first(where: { $0.id != self.mockBuyer.id }) {
                    self.messages = self.generateMockMessages(
                        conversationId: conversationId,
                        senderId: buyer.id,
                        receiverId: seller.id,
                        count: conversationId == "conv1" ? 8 : 5
                    )
                }
            }
            
            self.isLoading = false
        }
    }
    
    private func sendMessageMock(text: String, in conversationId: String, from senderId: String, to receiverId: String) {
        // Create a new message
        let newMessage = Message(
            id: "msg\(conversationId)_\(messages.count)",
            senderId: senderId,
            receiverId: receiverId,
            text: text,
            timestamp: Date(),
            isRead: false,
            attachmentURL: nil,
            productId: currentConversation?.productId
        )
        
        // Add to messages array
        messages.append(newMessage)
        
        // Update conversation's last message
        if let index = conversations.firstIndex(where: { $0.id == conversationId }) {
            conversations[index] = Conversation(
                id: conversations[index].id,
                participants: conversations[index].participants,
                lastMessage: newMessage,
                createdAt: conversations[index].createdAt,
                productId: conversations[index].productId
        )
        
            // Update current conversation if it's the one we're in
            if currentConversation?.id == conversationId {
                currentConversation = conversations[index]
            }
        }
        
        // Simulate a reply after a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            guard let self = self else { return }
            
            // Create a reply message
            let replyMessage = Message(
                id: "msg\(conversationId)_\(self.messages.count)",
                senderId: receiverId,
                receiverId: senderId,
                text: self.mockReplyTexts.randomElement() ?? "Thanks for your message!",
                timestamp: Date(),
                isRead: false,
                attachmentURL: nil,
                productId: self.currentConversation?.productId
            )
            
            // Add to messages array
            self.messages.append(replyMessage)
            
            // Update conversation's last message
            if let index = self.conversations.firstIndex(where: { $0.id == conversationId }) {
                self.conversations[index] = Conversation(
                    id: self.conversations[index].id,
                    participants: self.conversations[index].participants,
                    lastMessage: replyMessage,
                    createdAt: self.conversations[index].createdAt,
                    productId: self.conversations[index].productId
                )
                
                // Update current conversation if it's the one we're in
                if self.currentConversation?.id == conversationId {
                    self.currentConversation = self.conversations[index]
                }
            }
            
            self.isLoading = false
        }
    }
    
    private func startConversationMock(with receiverId: String, about productId: String?, initialMessage: String, from senderId: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            
            // Check if conversation already exists
            if let existingConversation = self.conversations.first(where: { 
                $0.participants.contains(where: { $0.id == receiverId }) && 
                $0.productId == productId 
            }) {
                // Use existing conversation
                self.currentConversation = existingConversation
                self.fetchMessages(for: existingConversation.id)
                
                // Send the initial message in this conversation
                self.sendMessage(text: initialMessage, in: existingConversation.id, from: senderId, to: receiverId)
                return
            }
            
            // Create a new conversation
            let newConversationId = "conv\(self.conversations.count + 1)"
            
            // Find or create receiver user
            let receiver = self.mockSeller // In a real app, you'd fetch this from your user service
            
            // Create initial message
            let initialMsg = Message(
                id: "msg\(newConversationId)_0",
                senderId: senderId,
                receiverId: receiverId,
                text: initialMessage,
                timestamp: Date(),
                isRead: false,
                attachmentURL: nil,
                productId: productId
            )
            
            // Create conversation
            let newConversation = Conversation(
                id: newConversationId,
                participants: [self.mockBuyer, receiver],
                lastMessage: initialMsg,
                createdAt: Date(),
                productId: productId
            )
            
            // Add to conversations
            self.conversations.insert(newConversation, at: 0)
            
            // Set as current conversation
            self.currentConversation = newConversation
            
            // Set messages
            self.messages = [initialMsg]
            
            // Simulate a reply after a delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                guard let self = self else { return }
                
                // Create a reply message
                let replyMessage = Message(
                    id: "msg\(newConversationId)_1",
                    senderId: receiverId,
                    receiverId: senderId,
                    text: "Thanks for your message! How can I help?",
                    timestamp: Date(),
                    isRead: false,
                    attachmentURL: nil,
                    productId: productId
                )
                
                // Add to messages array
                self.messages.append(replyMessage)
                
                // Update conversation's last message
                if let index = self.conversations.firstIndex(where: { $0.id == newConversationId }) {
                    self.conversations[index] = Conversation(
                        id: self.conversations[index].id,
                        participants: self.conversations[index].participants,
                        lastMessage: replyMessage,
                        createdAt: self.conversations[index].createdAt,
                        productId: self.conversations[index].productId
                    )
                    
                    // Update current conversation
                    self.currentConversation = self.conversations[index]
                }
            }
            
            self.isLoading = false
        }
    }
} 