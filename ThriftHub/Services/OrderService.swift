import Foundation
import Combine

class OrderService: ObservableObject {
    @Published var currentOrders: [Order] = []
    @Published var pastOrders: [Order] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // For Firebase calls
    private let firebaseService = FirebaseService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // Flag to use mock data (set to true during Firebase setup)
    private let useMockData = true
    
    // Mock seller for development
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
    
    // Mock buyer for development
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
    
    // Mock product for development
    private var mockProduct = Product(
        id: "prod1",
        name: "Vintage Nepali Kurta",
        description: "Beautiful hand-embroidered traditional Nepali kurta, perfect for festivals or casual wear. Slight wear on cuffs but in excellent condition overall.",
        price: 1200.0,
        originalPrice: 3500.0,
        category: .traditionalAttire,
        condition: .good,
        images: ["https://example.com/kurta1.jpg", "https://example.com/kurta2.jpg"],
        seller: User(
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
        ),
        location: "Kathmandu",
        datePosted: Date().addingTimeInterval(-604800), // 1 week ago
        isSold: false,
        sustainabilityScore: 18,
        isAuthenticated: true,
        isPromoted: true,
        isFromVerifiedSeller: true
    )
    
    // Mock orders for development
    private var mockOrders: [Order] {
        return [
            Order(
                id: "order1",
                buyer: mockBuyer,
                product: mockProduct,
                status: .processing,
                paymentMethod: .eSewa,
                deliveryMethod: .standardDelivery,
                shippingAddress: mockBuyer.address!,
                dateOrdered: Date().addingTimeInterval(-86400), // 1 day ago
                dateDelivered: nil,
                trackingNumber: "TH12345678",
                totalAmount: mockProduct.price + 100.0, // Price + delivery fee
                isReviewed: false
            ),
            Order(
                id: "order2",
                buyer: mockBuyer,
                product: Product(
                    id: "prod3",
                    name: "Handmade Dhaka Topi",
                    description: "Traditional Nepali Dhaka Topi hat, brand new and never worn. Perfect for Dashain or formal occasions.",
                    price: 800.0,
                    originalPrice: 1200.0,
                    category: .traditionalAttire,
                    condition: .new,
                    images: ["https://example.com/topi.jpg"],
                    seller: mockSeller,
                    location: "Bhaktapur",
                    datePosted: Date().addingTimeInterval(-172800), // 2 days ago
                    isSold: true,
                    sustainabilityScore: 12,
                    isAuthenticated: true,
                    isPromoted: true,
                    isFromVerifiedSeller: true
                ),
                status: .delivered,
                paymentMethod: .khalti,
                deliveryMethod: .expressDelivery,
                shippingAddress: mockBuyer.address!,
                dateOrdered: Date().addingTimeInterval(-1209600), // 14 days ago
                dateDelivered: Date().addingTimeInterval(-604800), // 7 days ago
                trackingNumber: "TH87654321",
                totalAmount: 950.0, // Price + express delivery fee
                isReviewed: true
            )
        ]
    }
    
    func fetchCurrentOrders(for userId: String) {
        isLoading = true
        
        if useMockData {
            // Use mock data
            fetchCurrentOrdersMock(for: userId)
            return
        }
        
        // Use Firebase to fetch orders
        firebaseService.fetchOrders(for: userId)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] orders in
                    self?.currentOrders = orders.filter {
                        $0.status == .pending ||
                        $0.status == .processing ||
                        $0.status == .shipped
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func fetchPastOrders(for userId: String) {
        isLoading = true
        
        if useMockData {
            // Use mock data
            fetchPastOrdersMock(for: userId)
            return
        }
        
        // Use Firebase to fetch orders
        firebaseService.fetchOrders(for: userId)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] orders in
                    self?.pastOrders = orders.filter {
                        $0.status == .delivered ||
                        $0.status == .cancelled ||
                        $0.status == .returned
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    func placeOrder(product: Product, buyer: User, shippingAddress: User.Address, paymentMethod: Order.PaymentMethod, deliveryMethod: Order.DeliveryMethod, completion: @escaping (Bool, String?) -> Void) {
        isLoading = true
        
        // Calculate total based on product price and delivery method
        let deliveryFee: Double
        switch deliveryMethod {
            case .standardDelivery:
                deliveryFee = 100.0
            case .expressDelivery:
                deliveryFee = 200.0
            case .localPickup:
                deliveryFee = 0.0
        }
        
        let totalAmount = product.price + deliveryFee
        
        if useMockData {
            // Use mock data
            placeOrderMock(product: product, buyer: buyer, shippingAddress: shippingAddress, paymentMethod: paymentMethod, deliveryMethod: deliveryMethod, totalAmount: totalAmount, completion: completion)
            return
        }
        
        // Create a new order
        let newOrder = Order(
            id: UUID().uuidString,
            buyer: buyer,
            product: product,
            status: .pending,
            paymentMethod: paymentMethod,
            deliveryMethod: deliveryMethod,
            shippingAddress: shippingAddress,
            dateOrdered: Date(),
            dateDelivered: nil,
            trackingNumber: "TH\(Int.random(in: 10000000...99999999))",
            totalAmount: totalAmount,
            isReviewed: false
        )
        
        // Use Firebase to place order
        firebaseService.placeOrder(order: newOrder)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completionResult in
                    self?.isLoading = false
                    if case .failure(let error) = completionResult {
                        completion(false, error.localizedDescription)
                    }
                },
                receiveValue: { [weak self] order in
                    // Add to current orders
                    self?.currentOrders.append(order)
                    completion(true, nil)
                }
            )
            .store(in: &cancellables)
    }
    
    func updateOrderStatus(orderId: String, newStatus: Order.OrderStatus, completion: @escaping (Bool) -> Void) {
        isLoading = true
        
        if useMockData {
            // Use mock data
            updateOrderStatusMock(orderId: orderId, newStatus: newStatus, completion: completion)
            return
        }
        
        // In a real app, you'd use Firebase to update order status
        // For now, just use mock data
        updateOrderStatusMock(orderId: orderId, newStatus: newStatus, completion: completion)
    }
    
    func submitOrderReview(orderId: String, completion: @escaping (Bool) -> Void) {
        isLoading = true
        
        // In a real app, this would make an API call to submit the review
        // For now, we simulate success
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            
            // Find and update the order
            if let index = self.pastOrders.firstIndex(where: { $0.id == orderId }) {
                var updatedOrder = self.pastOrders[index]
                updatedOrder.isReviewed = true
                self.pastOrders[index] = updatedOrder
                
                self.isLoading = false
                completion(true)
            } else {
                self.isLoading = false
                completion(false)
            }
        }
    }
    
    // MARK: - Mock Methods
    
    private func fetchCurrentOrdersMock(for userId: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            self.currentOrders = self.mockOrders.filter { 
                $0.buyer.id == userId && 
                (
                    $0.status == .pending || 
                    $0.status == .processing || 
                    $0.status == .shipped
                )
            }
            self.isLoading = false
        }
    }
    
    private func fetchPastOrdersMock(for userId: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            self.pastOrders = self.mockOrders.filter { 
                $0.buyer.id == userId && 
                (
                    $0.status == .delivered || 
                    $0.status == .cancelled || 
                    $0.status == .returned
                )
            }
            self.isLoading = false
        }
    }
    
    private func placeOrderMock(product: Product, buyer: User, shippingAddress: User.Address, paymentMethod: Order.PaymentMethod, deliveryMethod: Order.DeliveryMethod, totalAmount: Double, completion: @escaping (Bool, String?) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            guard let self = self else { return }
            
            // Create a new order
            let newOrder = Order(
                id: "order\(Int.random(in: 1000...9999))",
                buyer: buyer,
                product: product,
                status: .pending,
                paymentMethod: paymentMethod,
                deliveryMethod: deliveryMethod,
                shippingAddress: shippingAddress,
                dateOrdered: Date(),
                dateDelivered: nil,
                trackingNumber: "TH\(Int.random(in: 10000000...99999999))",
                totalAmount: totalAmount,
                isReviewed: false
            )
            
            // Add to current orders
            self.currentOrders.append(newOrder)
            self.isLoading = false
            
            // Call completion handler
            completion(true, nil)
        }
    }
    
    private func updateOrderStatusMock(orderId: String, newStatus: Order.OrderStatus, completion: @escaping (Bool) -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            
            // Find and update the order in either current or past orders
            if let index = self.currentOrders.firstIndex(where: { $0.id == orderId }) {
                var updatedOrder = self.currentOrders[index]
                updatedOrder.status = newStatus
                
                // If delivered, set delivery date
                if newStatus == .delivered {
                    updatedOrder.dateDelivered = Date()
                }
                
                // Move to past orders if status is terminal
                if newStatus == .delivered || newStatus == .cancelled || newStatus == .returned {
                    self.currentOrders.remove(at: index)
                    self.pastOrders.append(updatedOrder)
                } else {
                    self.currentOrders[index] = updatedOrder
                }
                
                self.isLoading = false
                completion(true)
            } else if let index = self.pastOrders.firstIndex(where: { $0.id == orderId }) {
                var updatedOrder = self.pastOrders[index]
                updatedOrder.status = newStatus
                
                // If delivered, set delivery date
                if newStatus == .delivered {
                    updatedOrder.dateDelivered = Date()
                }
                
                self.pastOrders[index] = updatedOrder
                self.isLoading = false
                completion(true)
            } else {
                self.isLoading = false
                completion(false)
            }
        }
    }
} 