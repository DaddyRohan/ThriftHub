import Foundation
import Combine

// Models for API requests/responses
struct ProductsResponse: Decodable {
    let products: [Product]
    let total: Int
    let page: Int
    let pageSize: Int
}

struct ProductSearchRequest: Encodable {
    let query: String
    let filters: [String: String]?
    let page: Int
    let pageSize: Int
}

struct ProductCreateRequest: Encodable {
    let name: String
    let description: String
    let price: Double
    let originalPrice: Double?
    let category: String
    let condition: String
    let images: [String] // Image URLs after uploading
    let location: String
    let sustainabilityScore: Int?
    let tags: [String]?
    let brand: String?
    let size: String?
    let color: String?
}

class ProductService: ObservableObject {
    @Published var featuredProducts: [Product] = []
    @Published var recommendedProducts: [Product] = []
    @Published var searchResults: [Product] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var recentSearches: [String] = []  // Track recent searches
    
    // For Firebase calls
    private let firebaseService = FirebaseService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // Flag to use mock data (set to true during Firebase setup)
    private let useMockData = true
    
    // Maximum number of recent searches to store
    private let maxRecentSearches = 10
    
    // Mock seller for development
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
    
    // Mock products for development
    private var mockProducts: [Product] {
        return [
            Product(
                id: "prod1",
                name: "Vintage Nepali Kurta",
                description: "Beautiful hand-embroidered traditional Nepali kurta, perfect for festivals or casual wear. Slight wear on cuffs but in excellent condition overall.",
                price: 1200.0,
                originalPrice: 3500.0,
                category: .traditionalAttire,
                condition: .good,
                images: ["https://picsum.photos/id/1/300/400", "https://picsum.photos/id/2/300/400"],
                seller: mockSeller,
                location: "Kathmandu",
                datePosted: Date().addingTimeInterval(-604800), // 1 week ago
                isSold: false,
                sustainabilityScore: 18,
                isAuthenticated: true,
                isPromoted: true,
                tags: ["festival", "handmade", "embroidered", "ethnic", "traditional", "cultural"],
                brand: "Handwoven Nepal",
                size: "Large",
                color: "Red",
                isFromVerifiedSeller: true
            ),
            Product(
                id: "prod2",
                name: "Samsung Galaxy S10",
                description: "Lightly used Samsung Galaxy S10, 128GB storage, small scratch on back case but screen is perfect. Comes with original charger and box.",
                price: 15000.0,
                originalPrice: 45000.0,
                category: .electronics,
                condition: .likeNew,
                images: ["https://picsum.photos/id/3/300/400", "https://picsum.photos/id/4/300/400"],
                seller: mockSeller,
                location: "Pokhara",
                datePosted: Date().addingTimeInterval(-1209600), // 2 weeks ago
                isSold: false,
                sustainabilityScore: 35,
                isAuthenticated: true,
                isPromoted: false,
                tags: ["smartphone", "android", "samsung", "mobile", "tech", "galaxy"],
                brand: "Samsung",
                size: nil,
                color: "Black",
                isFromVerifiedSeller: true
            ),
            Product(
                id: "prod3",
                name: "Handmade Dhaka Topi",
                description: "Traditional Nepali Dhaka Topi hat, brand new and never worn. Perfect for Dashain or formal occasions.",
                price: 800.0,
                originalPrice: 1200.0,
                category: .traditionalAttire,
                condition: .new,
                images: ["https://picsum.photos/id/5/300/400"],
                seller: mockSeller,
                location: "Bhaktapur",
                datePosted: Date().addingTimeInterval(-172800), // 2 days ago
                isSold: false,
                sustainabilityScore: 12,
                isAuthenticated: true,
                isPromoted: true,
                tags: ["festival", "handmade", "traditional", "dashain", "cultural", "hat", "headwear"],
                brand: "Dhaka Traditional",
                size: "Medium",
                color: "Multi",
                isFromVerifiedSeller: true
            ),
            Product(
                id: "prod4",
                name: "Wooden Coffee Table",
                description: "Solid wood coffee table with traditional Nepali carvings. In good condition with some minor scratches.",
                price: 5500.0,
                originalPrice: 12000.0,
                category: .furniture,
                condition: .good,
                images: ["https://picsum.photos/id/6/300/400", "https://picsum.photos/id/7/300/400"],
                seller: mockSeller,
                location: "Lalitpur",
                datePosted: Date().addingTimeInterval(-432000), // 5 days ago
                isSold: false,
                sustainabilityScore: 45,
                isAuthenticated: false,
                isPromoted: false,
                tags: ["furniture", "wooden", "hand-carved", "home", "living room", "vintage", "sheesham"],
                brand: "Nepal Woodcraft",
                size: nil,
                color: "Brown",
                isFromVerifiedSeller: true
            ),
            Product(
                id: "prod5",
                name: "Himalayan Pashmina Shawl",
                description: "Luxurious handwoven pashmina shawl made from authentic Himalayan cashmere. Perfect for cold evenings or as a sophisticated accessory.",
                price: 2200.0,
                originalPrice: 4000.0,
                category: .accessories,
                condition: .new,
                images: ["https://picsum.photos/id/8/300/400", "https://picsum.photos/id/9/300/400"],
                seller: mockSeller,
                location: "Kathmandu",
                datePosted: Date().addingTimeInterval(-345600), // 4 days ago
                isSold: false,
                sustainabilityScore: 20,
                isAuthenticated: true,
                isPromoted: true,
                tags: ["pashmina", "cashmere", "handwoven", "warm", "winter", "shawl", "scarf", "accessory"],
                brand: "Himalayan Cashmere",
                size: "One Size",
                color: "Blue",
                isFromVerifiedSeller: true
            ),
            Product(
                id: "prod6",
                name: "Vintage Film Camera",
                description: "Retro 35mm film camera in working condition. Great for photography enthusiasts or collectors. Comes with original leather case.",
                price: 7500.0,
                originalPrice: 15000.0,
                category: .electronics,
                condition: .good,
                images: ["https://picsum.photos/id/10/300/400"],
                seller: mockSeller,
                location: "Pokhara",
                datePosted: Date().addingTimeInterval(-518400), // 6 days ago
                isSold: false,
                sustainabilityScore: 30,
                isAuthenticated: false,
                isPromoted: false,
                tags: ["camera", "vintage", "film", "photography", "35mm", "retro", "analog"],
                brand: "Canon",
                size: nil,
                color: "Black",
                isFromVerifiedSeller: true
            )
        ]
    }
    
    func fetchFeaturedProducts() {
        isLoading = true
        
        if useMockData {
            // Use mock data for development
            fetchFeaturedProductsMock()
            return
        }
        
        // Use Firebase to fetch featured products
        firebaseService.fetchProducts()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] products in
                    self?.featuredProducts = products.filter { $0.isPromoted }
                }
            )
            .store(in: &cancellables)
    }
    
    // Immediate version for use with pull-to-refresh
    func fetchFeaturedProductsImmediate() {
        if useMockData {
            self.featuredProducts = self.mockProducts.filter { $0.isPromoted }
            return
        }
        
        // Use Firebase to fetch featured products
        firebaseService.fetchProducts()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] products in
                    self?.featuredProducts = products.filter { $0.isPromoted }
        }
            )
            .store(in: &cancellables)
    }
    
    func fetchRecommendedProducts() {
        if useMockData {
            // Use mock data for development
            fetchRecommendedProductsMock()
            return
        }
        
        // Use Firebase to fetch recommended products
        firebaseService.fetchProducts()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] products in
                    // In a real app, you'd have a recommendation algorithm
                    // For now, just show all products that aren't featured
                    self?.recommendedProducts = products.filter { !$0.isPromoted }
                }
            )
            .store(in: &cancellables)
    }
    
    func searchProducts(query: String, filters: [String: String]? = nil) {
        isLoading = true
        
        // Save to recent searches
        saveRecentSearch(query)
        
        if useMockData {
            // Use mock data for development
            searchProductsMock(query: query, filters: filters)
            return
        }
        
        // In a real app, you'd use Firebase to search products
        // For now, just use mock data
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            
            let lowercasedQuery = query.lowercased()
                self.searchResults = self.mockProducts.filter { product in
                let matchesQuery = product.name.lowercased().contains(lowercasedQuery) ||
                                  product.description.lowercased().contains(lowercasedQuery) ||
                                  product.tags?.contains { $0.lowercased().contains(lowercasedQuery) } == true
                
                // Apply filters if provided
                let matchesFilters = filters?.allSatisfy { key, value in
                    switch key {
                    case "category":
                        return product.category.rawValue == value
                    case "condition":
                        return product.condition.rawValue == value
                    case "location":
                        return product.location.lowercased() == value.lowercased()
                    case "minPrice":
                        return product.price >= Double(value) ?? 0
                    case "maxPrice":
                        return product.price <= Double(value) ?? Double.infinity
                    case "brand":
                        return product.brand?.lowercased() == value.lowercased()
                    default:
                        return true
                }
                } ?? true
                
                return matchesQuery && matchesFilters
            }
            
            self.isLoading = false
        }
    }
    
    func addProduct(product: Product) -> AnyPublisher<Product, Error> {
        if useMockData {
            // Mock adding a product
            return Just(product)
                .setFailureType(to: Error.self)
                .delay(for: .seconds(1), scheduler: RunLoop.main)
                .eraseToAnyPublisher()
        }
        
        // Use Firebase to add a product
        return firebaseService.addProduct(product: product)
    }
    
    func calculateSustainabilityScore(category: Product.Category, originalPrice: Double) -> Int {
        // Simple algorithm to calculate sustainability impact
        // In a real app, this would be more sophisticated
        let baseScore: Int
        
        switch category {
        case .clothing, .traditionalAttire:
            baseScore = 15
        case .electronics:
            baseScore = 30
        case .furniture:
            baseScore = 40
        case .homeGoods:
            baseScore = 20
        case .accessories:
            baseScore = 10
        case .books:
            baseScore = 5
        case .beauty:
            baseScore = 8
        case .toys:
            baseScore = 12
        case .sports:
            baseScore = 18
        case .other:
            baseScore = 10
        }
        
        // Adjust based on price (higher price = more resources saved)
        let priceModifier = min(Int(originalPrice / 1000), 20)
        
        return baseScore + priceModifier
    }
    
    // MARK: - Private Methods
    
    private func fetchFeaturedProductsMock() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
        self.featuredProducts = self.mockProducts.filter { $0.isPromoted }
        self.isLoading = false
    }
    }
    
    private func fetchRecommendedProductsMock() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            // For mock data, just show non-promoted products as "recommended"
            self.recommendedProducts = self.mockProducts.filter { !$0.isPromoted }
        }
    }
    
    private func searchProductsMock(query: String, filters: [String: String]? = nil) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            
            let lowercasedQuery = query.lowercased()
            self.searchResults = self.mockProducts.filter { product in
                let matchesQuery = product.name.lowercased().contains(lowercasedQuery) ||
                                  product.description.lowercased().contains(lowercasedQuery) ||
                                  product.tags?.contains { $0.lowercased().contains(lowercasedQuery) } == true
                
                // Apply filters if provided
                let matchesFilters = filters?.allSatisfy { key, value in
                    switch key {
                    case "category":
                        return product.category.rawValue == value
                    case "condition":
                        return product.condition.rawValue == value
                    case "location":
                        return product.location.lowercased() == value.lowercased()
                    case "minPrice":
                        return product.price >= Double(value) ?? 0
                    case "maxPrice":
                        return product.price <= Double(value) ?? Double.infinity
                    case "brand":
                        return product.brand?.lowercased() == value.lowercased()
                    default:
                        return true
                    }
                } ?? true
                
                return matchesQuery && matchesFilters
            }
            
        self.isLoading = false
        }
    }
    
    private func saveRecentSearch(_ query: String) {
        // Don't save empty queries
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        // Remove if already exists (to move it to the front)
        recentSearches.removeAll { $0 == query }
        
        // Add to the front
        recentSearches.insert(query, at: 0)
        
        // Limit to max number
        if recentSearches.count > maxRecentSearches {
            recentSearches = Array(recentSearches.prefix(maxRecentSearches))
        }
    }
    
    func clearRecentSearches() {
        recentSearches.removeAll()
    }
} 