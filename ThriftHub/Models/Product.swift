import Foundation

struct Product: Identifiable, Codable {
    var id: String
    var name: String
    var description: String
    var price: Double
    var originalPrice: Double?
    var category: Category
    var condition: Condition
    var images: [String] // URLs of images
    var seller: User
    var location: String
    var datePosted: Date
    var isSold: Bool
    var sustainabilityScore: Int? // CO2 saved or items diverted from landfills
    var isAuthenticated: Bool
    var isPromoted: Bool
    var tags: [String]? // Keywords for better searching
    var brand: String?
    var size: String?
    var color: String?
    var views: Int = 0 // Track popularity
    var isFromVerifiedSeller: Bool
    
    // Add initializer for all properties
    init(id: String, 
         name: String, 
         description: String, 
         price: Double, 
         originalPrice: Double? = nil, 
         category: Category, 
         condition: Condition, 
         images: [String], 
         seller: User, 
         location: String, 
         datePosted: Date, 
         isSold: Bool = false, 
         sustainabilityScore: Int? = nil, 
         isAuthenticated: Bool = false, 
         isPromoted: Bool = false, 
         tags: [String]? = nil, 
         brand: String? = nil, 
         size: String? = nil, 
         color: String? = nil, 
         views: Int = 0, 
         isFromVerifiedSeller: Bool = false) {
        
        self.id = id
        self.name = name
        self.description = description
        self.price = price
        self.originalPrice = originalPrice
        self.category = category
        self.condition = condition
        self.images = images
        self.seller = seller
        self.location = location
        self.datePosted = datePosted
        self.isSold = isSold
        self.sustainabilityScore = sustainabilityScore
        self.isAuthenticated = isAuthenticated
        self.isPromoted = isPromoted
        self.tags = tags
        self.brand = brand
        self.size = size
        self.color = color
        self.views = views
        self.isFromVerifiedSeller = isFromVerifiedSeller
    }
    
    // Simplified initializer for sample data (with sellerId instead of full User object)
    init(id: String, 
         name: String, 
         description: String, 
         price: Double, 
         originalPrice: Double? = nil, 
         discountPercentage: Int? = nil,
         images: [String], 
         category: Category, 
         condition: Condition, 
         datePosted: Date, 
         sellerId: String, 
         sellerName: String, 
         sellerAvatar: String?, 
         location: String, 
         sustainabilityScore: Int? = nil, 
         isFromVerifiedSeller: Bool = false) {
        
        let seller = User(
            id: sellerId,
            username: sellerName,
            email: "",
            phone: nil,
            profileImageURL: sellerAvatar,
            address: nil,
            rating: 0,
            reviewCount: 0,
            dateJoined: Date(),
            isVerified: isFromVerifiedSeller
        )
        
        self.id = id
        self.name = name
        self.description = description
        self.price = price
        self.originalPrice = originalPrice
        self.category = category
        self.condition = condition
        self.images = images
        self.seller = seller
        self.location = location
        self.datePosted = datePosted
        self.isSold = false
        self.sustainabilityScore = sustainabilityScore
        self.isAuthenticated = false
        self.isPromoted = false
        self.tags = nil
        self.brand = nil
        self.size = nil
        self.color = nil
        self.views = 0
        self.isFromVerifiedSeller = isFromVerifiedSeller
    }
    
    enum Category: String, Codable, CaseIterable {
        case clothing = "Clothing"
        case traditionalAttire = "Traditional Attire"
        case accessories = "Accessories"
        case homeGoods = "Home Goods"
        case electronics = "Electronics"
        case furniture = "Furniture"
        case books = "Books"
        case beauty = "Beauty Products"
        case toys = "Toys & Games"
        case sports = "Sports Equipment"
        case other = "Other"
    }
    
    enum Condition: String, Codable, CaseIterable {
        case new = "New with tags"
        case likeNew = "Like new"
        case good = "Good"
        case fair = "Fair"
        case poor = "Poor"
    }
    
    // Computed property for searchable content
    var searchableContent: String {
        var content = "\(name) \(description) \(category.rawValue) \(condition.rawValue) \(location)"
        
        if let brand = brand {
            content += " \(brand)"
        }
        
        if let size = size {
            content += " \(size)"
        }
        
        if let color = color {
            content += " \(color)"
        }
        
        if let tags = tags {
            content += " \(tags.joined(separator: " "))"
        }
        
        return content.lowercased()
    }
    
    // Helper to calculate discount percentage
    var discountPercentage: Int? {
        guard let original = originalPrice, original > price else {
            return nil
        }
        
        let percentage = ((original - price) / original) * 100
        return Int(percentage)
    }
    
    // Sample data for previews and testing
    static var sampleData: [Product] {
        let mockUser = User(
            id: "user123",
            username: "Maya Sharma",
            email: "maya@example.com",
            phone: "+977 986-4531789",
            profileImageURL: "https://images.unsplash.com/photo-1534528741775-53994a69daeb",
            address: User.Address(
                street: "Durbar Marg",
                city: "Kathmandu",
                province: "Bagmati",
                postalCode: "44600"
            ),
            rating: 4.8,
            reviewCount: 26,
            dateJoined: Date().addingTimeInterval(-15768000),
            isVerified: true
        )
        
        return [
            Product(
                id: "p1",
                name: "Vintage Denim Jacket",
                description: "Classic vintage denim jacket in excellent condition. Size L with minimal wear.",
                price: 1200,
                originalPrice: 2000,
                category: .clothing,
                condition: .good,
                images: [
                    "https://images.unsplash.com/photo-1576871337622-98d48d1cf531",
                    "https://images.unsplash.com/photo-1592878904946-b3cd8ae243d0"
                ],
                seller: mockUser,
                location: "Kathmandu",
                datePosted: Date().addingTimeInterval(-172800),
                sustainabilityScore: 4,
                isFromVerifiedSeller: true
            ),
            
            Product(
                id: "p2",
                name: "Hand-woven Nepali Shawl",
                description: "Beautiful traditional Nepali shawl hand-woven with natural dyes. Perfect condition.",
                price: 850,
                originalPrice: 1200,
                category: .traditionalAttire,
                condition: .likeNew,
                images: [
                    "https://images.unsplash.com/photo-1603251579711-3165bf02e5b4",
                    "https://images.unsplash.com/photo-1610288311735-39b7facbd095"
                ],
                seller: mockUser,
                location: "Lalitpur",
                datePosted: Date().addingTimeInterval(-86400),
                sustainabilityScore: 3,
                isFromVerifiedSeller: true
            )
        ]
    }
} 