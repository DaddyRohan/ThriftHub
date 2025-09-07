import Foundation

struct Order: Identifiable, Codable {
    var id: String
    var buyer: User
    var product: Product
    var status: OrderStatus
    var paymentMethod: PaymentMethod
    var deliveryMethod: DeliveryMethod
    var shippingAddress: User.Address
    var dateOrdered: Date
    var dateDelivered: Date?
    var trackingNumber: String?
    var totalAmount: Double
    var isReviewed: Bool
    
    enum OrderStatus: String, Codable, CaseIterable {
        case pending = "Pending"
        case processing = "Processing"
        case shipped = "Shipped"
        case delivered = "Delivered"
        case cancelled = "Cancelled"
        case returned = "Returned"
    }
    
    enum PaymentMethod: String, Codable, CaseIterable {
        case eSewa = "eSewa"
        case khalti = "Khalti"
        case fonepay = "Fonepay"
        case cashOnDelivery = "Cash On Delivery"
        case paypal = "PayPal"
        case creditCard = "Credit Card"
    }
    
    enum DeliveryMethod: String, Codable, CaseIterable {
        case standardDelivery = "Standard Delivery"
        case expressDelivery = "Express Delivery"
        case localPickup = "Local Pickup"
    }
} 
