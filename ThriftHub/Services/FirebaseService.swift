import Foundation
import Combine

// This is a placeholder for Firebase integration
// You'll need to add Firebase SDK via Swift Package Manager in Xcode
// and configure it properly with your Firebase project

class FirebaseService {
    static let shared = FirebaseService()
    
    private init() {
        // Initialize Firebase in your ThriftHubApp.swift
        // FirebaseApp.configure()
    }
    
    // MARK: - Authentication
    
    func signIn(email: String, password: String) -> AnyPublisher<User, Error> {
        // This is where you'd implement Firebase Auth
        // For now, returning mock data
        let mockUser = User(
            id: "ROHAN263",
            username: "Rohan_thrifter",
            email: email,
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
        
        return Just(mockUser)
            .setFailureType(to: Error.self)
            .delay(for: .seconds(1), scheduler: RunLoop.main)
            .eraseToAnyPublisher()
    }
    
    func signUp(email: String, password: String, name: String) -> AnyPublisher<User, Error> {
        let newUser = User(
            id: UUID().uuidString,
            username: name,
            email: email,
            phone: nil,
            profileImageURL: nil,
            address: nil,
            rating: 0.0,
            reviewCount: 0,
            dateJoined: Date(),
            isVerified: false
        )
        
        return Just(newUser)
            .setFailureType(to: Error.self)
            .delay(for: .seconds(1), scheduler: RunLoop.main)
            .eraseToAnyPublisher()
    }
    
    func signOut() {
        // Implement Firebase signOut
    }
    
    // MARK: - Products
    
    func fetchProducts() -> AnyPublisher<[Product], Error> {
        // Create mock seller
        let mockSeller = User(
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
        
        // Create mock products
        let mockProducts = [
            Product(
                id: "prod1",
                name: "Vintage Nepali Kurta",
                description: "Beautiful hand-embroidered traditional Nepali kurta, perfect for festivals or casual wear.",
                price: 1200.0,
                originalPrice: 3500.0,
                category: .traditionalAttire,
                condition: .good,
                images: ["https://picsum.photos/id/1/300/400"],
                seller: mockSeller,
                location: "Kathmandu",
                datePosted: Date().addingTimeInterval(-604800), // 1 week ago
                isSold: false,
                sustainabilityScore: 18,
                isAuthenticated: true,
                isPromoted: true,
                tags: ["festival", "handmade"],
                isFromVerifiedSeller: true
            ),
            Product(
                id: "prod2",
                name: "Samsung Galaxy S10",
                description: "Lightly used Samsung Galaxy S10, 128GB storage.",
                price: 15000.0,
                originalPrice: 45000.0,
                category: .electronics,
                condition: .likeNew,
                images: ["https://picsum.photos/id/3/300/400"],
                seller: mockSeller,
                location: "Pokhara",
                datePosted: Date().addingTimeInterval(-1209600), // 2 weeks ago
                isFromVerifiedSeller: true
            )
        ]
        
        return Just(mockProducts)
            .setFailureType(to: Error.self)
            .delay(for: .seconds(1), scheduler: RunLoop.main)
            .eraseToAnyPublisher()
    }
    
    func addProduct(product: Product) -> AnyPublisher<Product, Error> {
        return Just(product)
            .setFailureType(to: Error.self)
            .delay(for: .seconds(1), scheduler: RunLoop.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Messages
    
    func fetchConversations(for userId: String) -> AnyPublisher<[Message], Error> {
        // Create mock messages
        let mockSeller = User(
            id: "seller456",
            username: "vintage_nepal",
            email: "seller@example.com",
            phone: "+977 981-9876543",
            profileImageURL: "https://example.com/seller.jpg",
            address: nil,
            rating: 4.8,
            reviewCount: 47,
            dateJoined: Date().addingTimeInterval(-31536000),
            isVerified: true
        )
        
        let mockBuyer = User(
            id: "ROHAN263",
            username: "Rohan_thrifter",
            email: "user@example.com",
            phone: "+977 986-0401478",
            profileImageURL: "https://example.com/profile.jpg",
            address: nil,
            rating: 4.5,
            reviewCount: 12,
            dateJoined: Date().addingTimeInterval(-15768000),
            isVerified: true
        )
        
        let mockMessages = [
            Message(
                id: "msg1",
                senderId: mockBuyer.id,
                receiverId: mockSeller.id,
                text: "Hi, is this item still available?",
                timestamp: Date().addingTimeInterval(-3600), // 1 hour ago
                isRead: true,
                productId: "prod1"
            ),
            Message(
                id: "msg2",
                senderId: mockSeller.id,
                receiverId: mockBuyer.id,
                text: "Yes, it's still available!",
                timestamp: Date().addingTimeInterval(-3000), // 50 minutes ago
                isRead: true,
                productId: "prod1"
            )
        ]
        
        return Just(mockMessages)
            .setFailureType(to: Error.self)
            .delay(for: .seconds(1), scheduler: RunLoop.main)
            .eraseToAnyPublisher()
    }
    
    func sendMessage(message: Message) -> AnyPublisher<Message, Error> {
        return Just(message)
            .setFailureType(to: Error.self)
            .delay(for: .seconds(1), scheduler: RunLoop.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Orders
    
    func fetchOrders(for userId: String) -> AnyPublisher<[Order], Error> {
        // Create mock seller
        let mockSeller = User(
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
            dateJoined: Date().addingTimeInterval(-31536000),
            isVerified: true
        )
        
        // Create mock buyer
        let mockBuyer = User(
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
            dateJoined: Date().addingTimeInterval(-15768000),
            isVerified: true
        )
        
        // Create mock product
        let mockProduct = Product(
            id: "prod1",
            name: "Vintage Nepali Kurta",
            description: "Beautiful hand-embroidered traditional Nepali kurta.",
            price: 1200.0,
            originalPrice: 3500.0,
            category: .traditionalAttire,
            condition: .good,
            images: ["https://picsum.photos/id/1/300/400"],
            seller: mockSeller,
            location: "Kathmandu",
            datePosted: Date().addingTimeInterval(-604800),
            isFromVerifiedSeller: true
        )
        
        // Create mock orders
        let mockOrders = [
            Order(
                id: "order1",
                buyer: mockBuyer,
                product: mockProduct,
                status: .delivered,
                paymentMethod: .eSewa,
                deliveryMethod: .standardDelivery,
                shippingAddress: mockBuyer.address!,
                dateOrdered: Date().addingTimeInterval(-259200), // 3 days ago
                dateDelivered: Date().addingTimeInterval(-86400), // 1 day ago
                trackingNumber: "TRK123456",
                totalAmount: 1300.0, // Price + delivery
                isReviewed: false
            )
        ]
        
        return Just(mockOrders)
            .setFailureType(to: Error.self)
            .delay(for: .seconds(1), scheduler: RunLoop.main)
            .eraseToAnyPublisher()
    }
    
    func placeOrder(order: Order) -> AnyPublisher<Order, Error> {
        return Just(order)
            .setFailureType(to: Error.self)
            .delay(for: .seconds(1), scheduler: RunLoop.main)
            .eraseToAnyPublisher()
    }
} 