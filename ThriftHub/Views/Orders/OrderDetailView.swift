import SwiftUI

struct OrderDetailView: View {
    let order: Order
    @ObservedObject var orderService: OrderService
    @Environment(\.presentationMode) var presentationMode
    @State private var showingCancelConfirmation = false
    @State private var showingReviewSheet = false
    @State private var isUpdatingStatus = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Order status header
                orderStatusHeader
                
                // Product details card
                productDetailsCard
                
                // Order details card
                orderDetailsCard
                
                // Shipping address card
                shippingAddressCard
                
                // Payment details card
                paymentDetailsCard
                
                // Action buttons based on order status
                actionButtons
                
                Spacer(minLength: 30)
            }
            .padding(.horizontal)
            .padding(.top, 10)
            .padding(.bottom, 40)
        }
        .background(Color.Thrift.backgroundFallback.edgesIgnoringSafeArea(.all))
        .navigationTitle("Order Details")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.Thrift.primaryFallback)
                }
            }
        }
        .alert(isPresented: $showingCancelConfirmation) {
            Alert(
                title: Text("Cancel Order"),
                message: Text("Are you sure you want to cancel this order?"),
                primaryButton: .destructive(Text("Cancel Order")) {
                    updateOrderStatus(.cancelled)
                },
                secondaryButton: .cancel()
            )
        }
        .sheet(isPresented: $showingReviewSheet) {
            ReviewView(order: order) { success in
                if success {
                    orderService.submitOrderReview(orderId: order.id) { success in
                        if success {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                }
            }
            .presentationDetents([.medium, .large])
        }
        .overlay {
            if isUpdatingStatus {
                Color.black.opacity(0.3)
                    .edgesIgnoringSafeArea(.all)
                    .overlay(
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.5)
                    )
            }
        }
    }
    
    private var orderStatusHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Order #\(String(order.id.suffix(8)))")
                    .font(.system(size: 18, weight: .bold))
                
                Spacer()
                
                StatusBadge(status: order.status)
            }
            
            Text("Placed on \(formattedDate(order.dateOrdered))")
                .font(.system(size: 14))
                .foregroundColor(.gray)
            
            if let trackingNumber = order.trackingNumber, order.status != .pending {
                HStack {
                    Image(systemName: "shippingbox")
                        .font(.system(size: 14))
                    
                    Text("Tracking #: \(trackingNumber)")
                        .font(.system(size: 14))
                }
                .foregroundColor(.gray)
                .padding(.top, 2)
            }
            
            if let dateDelivered = order.dateDelivered {
                Text("Delivered on \(formattedDate(dateDelivered))")
                    .font(.system(size: 14))
                    .foregroundColor(.green)
                    .padding(.top, 2)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private var productDetailsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Product Details")
                .font(.system(size: 16, weight: .semibold))
            
            HStack(spacing: 16) {
                // Product image
                AsyncImage(url: URL(string: order.product.images.first ?? "")) { phase in
                    switch phase {
                    case .empty:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 90, height: 90)
                            .cornerRadius(10)
                            .shimmer()
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 90, height: 90)
                            .cornerRadius(10)
                    case .failure:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 90, height: 90)
                            .cornerRadius(10)
                            .overlay(
                                Image(systemName: "photo")
                                    .foregroundColor(.gray)
                            )
                    @unknown default:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 90, height: 90)
                            .cornerRadius(10)
                    }
                }
                
                // Product info
                VStack(alignment: .leading, spacing: 6) {
                    Text(order.product.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.Thrift.textFallback)
                    
                    Text("Condition: \(order.product.condition.rawValue)")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    Text("रू\(Int(order.product.price))")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.Thrift.primaryFallback)
                        .padding(.top, 2)
                }
            }
            
            Divider()
            
            // Seller info
            HStack {
                Text("Sold by:")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                Text(order.product.seller.username)
                    .font(.system(size: 14, weight: .medium))
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private var orderDetailsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Order Summary")
                .font(.system(size: 16, weight: .semibold))
            
            VStack(spacing: 12) {
                detailRow(title: "Product Price", value: "रू\(Int(order.product.price))")
                
                let deliveryFee = order.totalAmount - order.product.price
                detailRow(title: "Delivery Fee", value: "रू\(Int(deliveryFee))")
                
                Divider()
                
                detailRow(
                    title: "Total Amount",
                    value: "रू\(Int(order.totalAmount))",
                    isBold: true
                )
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private var shippingAddressCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Shipping Address")
                .font(.system(size: 16, weight: .semibold))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(order.buyer.username)
                    .font(.system(size: 14, weight: .medium))
                
                Text(order.shippingAddress.street)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                Text("\(order.shippingAddress.city), \(order.shippingAddress.province) \(order.shippingAddress.postalCode)")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                if let phone = order.buyer.phone {
                    Text(phone)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .padding(.top, 4)
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private var paymentDetailsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Payment Details")
                .font(.system(size: 16, weight: .semibold))
            
            VStack(spacing: 12) {
                detailRow(title: "Payment Method", value: order.paymentMethod.rawValue)
                detailRow(title: "Delivery Method", value: order.deliveryMethod.rawValue)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Cancel button - only for pending/processing orders
            if order.status == .pending || order.status == .processing {
                Button {
                    showingCancelConfirmation = true
                } label: {
                    Text("Cancel Order")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.red, lineWidth: 1)
                        )
                }
            }
            
            // Review product button - only for delivered orders
            if order.status == .delivered && !order.isReviewed {
                Button {
                    showingReviewSheet = true
                } label: {
                    Text("Review Product")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.Thrift.primaryFallback)
                        )
                }
            }
            
            // Contact seller button
            Button {
                // Implement contact action
            } label: {
                Text("Contact Seller")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(Color.Thrift.primaryFallback)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.Thrift.primaryFallback, lineWidth: 1)
                    )
            }
        }
        .padding(.top, 10)
    }
    
    // Helper function to create consistent detail rows
    private func detailRow(title: String, value: String, isBold: Bool = false) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.gray)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 14, weight: isBold ? .bold : .regular))
                .foregroundColor(isBold ? .Thrift.textFallback : .Thrift.textFallback)
        }
    }
    
    // Helper function to format dates
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    // Function to update order status
    private func updateOrderStatus(_ status: Order.OrderStatus) {
        isUpdatingStatus = true
        orderService.updateOrderStatus(orderId: order.id, newStatus: status) { success in
            isUpdatingStatus = false
            if success {
                presentationMode.wrappedValue.dismiss()
            }
        }
    }
}

// Simple Review View
struct ReviewView: View {
    let order: Order
    let onSubmit: (Bool) -> Void
    
    @State private var rating: Int = 5
    @State private var reviewText: String = ""
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Review Your Purchase")
                    .font(.system(size: 20, weight: .bold))
                    .padding(.horizontal)
                
                // Product info
                HStack(spacing: 15) {
                    AsyncImage(url: URL(string: order.product.images.first ?? "")) { phase in
                        switch phase {
                        case .empty:
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 60, height: 60)
                                .cornerRadius(8)
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 60, height: 60)
                                .cornerRadius(8)
                                            case .failure:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 60, height: 60)
                            .cornerRadius(8)
                    @unknown default:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 60, height: 60)
                            .cornerRadius(8)
                        }
                    }
                    
                    Text(order.product.name)
                        .font(.system(size: 16, weight: .medium))
                }
                .padding(.horizontal)
                
                // Rating
                VStack(alignment: .leading, spacing: 8) {
                    Text("Rating")
                        .font(.system(size: 16, weight: .medium))
                    
                    HStack(spacing: 8) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= rating ? "star.fill" : "star")
                                .foregroundColor(.yellow)
                                .font(.system(size: 24))
                                .onTapGesture {
                                    rating = star
                                }
                        }
                    }
                }
                .padding(.horizontal)
                
                // Review text
                VStack(alignment: .leading, spacing: 8) {
                    Text("Your Review")
                        .font(.system(size: 16, weight: .medium))
                    
                    TextEditor(text: $reviewText)
                        .frame(minHeight: 100)
                        .padding(8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                        .overlay(
                            Group {
                                if reviewText.isEmpty {
                                    Text("Share your experience with this product...")
                                        .foregroundColor(.gray.opacity(0.8))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 12)
                                        .allowsHitTesting(false)
                                }
                            }
                        )
                }
                .padding(.horizontal)
                
                Spacer()
                
                // Submit button
                Button {
                    // In a real app, would send the review to the server
                    onSubmit(true)
                    presentationMode.wrappedValue.dismiss()
                } label: {
                    Text("Submit Review")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.Thrift.primaryFallback)
                        )
                }
                .padding(.horizontal)
                .padding(.bottom, 30)
            }
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .padding(.top, 20)
        }
    }
}

struct OrderDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let orderService = OrderService()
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
        
        let mockProduct = Product(
            id: "prod1",
            name: "Vintage Nepali Kurta",
            description: "Beautiful hand-embroidered traditional Nepali kurta",
            price: 1200.0,
            originalPrice: 3500.0,
            category: .traditionalAttire,
            condition: .good,
            images: ["https://example.com/kurta1.jpg"],
            seller: mockSeller,
            location: "Kathmandu",
            datePosted: Date().addingTimeInterval(-604800),
            isSold: true,
            sustainabilityScore: 18,
            isAuthenticated: true,
            isPromoted: true,
            isFromVerifiedSeller: true
        )
        
        let mockOrder = Order(
            id: "order12345",
            buyer: mockBuyer,
            product: mockProduct,
            status: .processing,
            paymentMethod: .eSewa,
            deliveryMethod: .standardDelivery,
            shippingAddress: mockBuyer.address!,
            dateOrdered: Date().addingTimeInterval(-86400),
            dateDelivered: nil,
            trackingNumber: "TH12345678",
            totalAmount: 1300.0,
            isReviewed: false
        )
        
        OrderDetailView(order: mockOrder, orderService: orderService)
    }
} 