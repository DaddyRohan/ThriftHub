import Foundation

struct User: Identifiable, Codable {
    var id: String
    var username: String
    var email: String
    var phone: String?
    var profileImageURL: String?
    var address: Address?
    var rating: Double
    var reviewCount: Int
    var dateJoined: Date
    var isVerified: Bool
    
    struct Address: Codable {
        var street: String
        var city: String
        var province: String
        var postalCode: String
    }
} 