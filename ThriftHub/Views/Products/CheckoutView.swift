import SwiftUI

struct CheckoutView: View {
    let product: Product
    let buyer: User
    @StateObject private var orderService = OrderService()
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedPaymentMethod: Order.PaymentMethod = .eSewa
    @State private var selectedDeliveryMethod: Order.DeliveryMethod = .standardDelivery
    @State private var useDefaultAddress = true
    @State private var shippingAddress = User.Address(street: "", city: "", province: "", postalCode: "")
    @State private var showingAddressForm = false
    @State private var isPlacingOrder = false
    @State private var orderPlaced = false
    @State private var orderError: String? = nil
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Product summary
                    productSummaryCard
                    
                    // Delivery options
                    deliveryOptionsCard
                    
                    // Shipping address
                    shippingAddressCard
                    
                    // Payment methods
                    paymentMethodsCard
                    
                    // Order summary
                    orderSummaryCard
                    
                    // Place order button
                    placeOrderButton
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
            }
            .background(Color.Thrift.backgroundFallback.edgesIgnoringSafeArea(.all))
            .navigationTitle("Checkout")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(leading: Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "chevron.left")
                    .foregroundColor(.Thrift.primaryFallback)
                    .padding(8)
            })
            .alert(isPresented: $orderPlaced) {
                Alert(
                    title: Text("Order Placed!"),
                    message: Text("Your order has been successfully placed and will be processed shortly."),
                    dismissButton: .default(Text("OK")) {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            }
            .overlay {
                if isPlacingOrder {
                    Color.black.opacity(0.3)
                        .edgesIgnoringSafeArea(.all)
                        .overlay(
                            VStack(spacing: 15) {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(1.5)
                                
                                Text("Processing your order...")
                                    .foregroundColor(.white)
                                    .font(.system(size: 16, weight: .medium))
                            }
                        )
                }
            }
        }
    }
    
    private var productSummaryCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Product Summary")
                .font(.system(size: 16, weight: .semibold))
            
            HStack(spacing: 15) {
                // Product image
                AsyncImage(url: URL(string: product.images.first ?? "")) { phase in
                    switch phase {
                    case .empty:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 80, height: 80)
                            .cornerRadius(8)
                            .shimmer()
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 80, height: 80)
                            .cornerRadius(8)
                    case .failure:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 80, height: 80)
                            .cornerRadius(8)
                            .overlay(
                                Image(systemName: "photo")
                                    .foregroundColor(.gray)
                            )
                    @unknown default:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 80, height: 80)
                            .cornerRadius(8)
                            .overlay(
                                Image(systemName: "photo")
                                    .foregroundColor(.gray)
                            )
                    }
                }
                
                // Product info
                VStack(alignment: .leading, spacing: 6) {
                    Text(product.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.Thrift.textFallback)
                    
                    Text("Condition: \(product.condition.rawValue)")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    HStack(alignment: .bottom, spacing: 8) {
                        Text("रू\(Int(product.price))")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.Thrift.primaryFallback)
                        
                        if let originalPrice = product.originalPrice {
                            Text("रू\(Int(originalPrice))")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                                .strikethrough()
                        }
                    }
                }
                
                Spacer()
            }
            
            Divider()
            
            HStack {
                Text("Sold by:")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                Text(product.seller.username)
                    .font(.system(size: 14, weight: .medium))
                
                Spacer()
                
                if product.seller.isVerified {
                    Label("Verified", systemImage: "checkmark.seal.fill")
                        .font(.system(size: 12))
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private var deliveryOptionsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Delivery Options")
                .font(.system(size: 16, weight: .semibold))
            
            ForEach(Order.DeliveryMethod.allCases, id: \.self) { method in
                HStack {
                    Image(systemName: selectedDeliveryMethod == method ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 20))
                        .foregroundColor(selectedDeliveryMethod == method ? .Thrift.primaryFallback : .gray)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(method.rawValue)
                            .font(.system(size: 16, weight: .medium))
                        
                        switch method {
                        case .standardDelivery:
                            Text("2-4 business days • रू100")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        case .expressDelivery:
                            Text("1-2 business days • रू200")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        case .localPickup:
                            Text("Pick up at seller's location • Free")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                    }
                    .padding(.leading, 8)
                    
                    Spacer()
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedDeliveryMethod = method
                }
                .padding(.vertical, 8)
                
                if method != .localPickup {
                    Divider()
                }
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
            
            if useDefaultAddress {
                if let address = buyer.address {
                    // Show the default address
                    VStack(alignment: .leading, spacing: 4) {
                        Text(buyer.username)
                            .font(.system(size: 14, weight: .medium))
                        
                        Text(address.street)
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                        
                        Text("\(address.city), \(address.province) \(address.postalCode)")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                        
                        if let phone = buyer.phone {
                            Text(phone)
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                                .padding(.top, 4)
                        }
                    }
                    .padding(.bottom, 8)
                } else {
                    Text("No default address found")
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                        .padding(.bottom, 8)
                }
            } else {
                // Show custom address form
                if showingAddressForm {
                    VStack(spacing: 12) {
                        TextField("Street", text: $shippingAddress.street)
                            .font(.system(size: 14))
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                        
                        TextField("City", text: $shippingAddress.city)
                            .font(.system(size: 14))
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                        
                        HStack(spacing: 10) {
                            TextField("Province", text: $shippingAddress.province)
                                .font(.system(size: 14))
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                            
                            TextField("Postal Code", text: $shippingAddress.postalCode)
                                .font(.system(size: 14))
                                .padding()
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            
            HStack {
                Toggle("Use Default Address", isOn: $useDefaultAddress)
                    .toggleStyle(SwitchToggleStyle(tint: .Thrift.primaryFallback))
                    .font(.system(size: 14, weight: .medium))
                
                Spacer()
                
                Button(action: {
                    if useDefaultAddress {
                        useDefaultAddress = false
                    }
                    
                    withAnimation {
                        showingAddressForm.toggle()
                    }
                }) {
                    Text(useDefaultAddress ? "Use Different Address" : (showingAddressForm ? "Hide Form" : "Add Address"))
                        .font(.system(size: 14))
                        .foregroundColor(.Thrift.primaryFallback)
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private var paymentMethodsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Payment Method")
                .font(.system(size: 16, weight: .semibold))
            
            VStack(spacing: 0) {
                ForEach(Order.PaymentMethod.allCases, id: \.self) { method in
                    HStack {
                        Image(systemName: selectedPaymentMethod == method ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 20))
                            .foregroundColor(selectedPaymentMethod == method ? .Thrift.primaryFallback : .gray)
                        
                        Text(method.rawValue)
                            .font(.system(size: 16, weight: .medium))
                            .padding(.leading, 8)
                        
                        Spacer()
                        
                        // Payment method icons (would use actual icons in production)
                        Image(systemName: paymentIcon(for: method))
                            .font(.system(size: 20))
                            .foregroundColor(.gray)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedPaymentMethod = method
                    }
                    .padding(.vertical, 12)
                    
                    if method != .paypal {
                        Divider()
                    }
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private var orderSummaryCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Order Summary")
                .font(.system(size: 16, weight: .semibold))
            
            VStack(spacing: 12) {
                HStack {
                    Text("Product Price")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    Text("रू\(Int(product.price))")
                        .font(.system(size: 14))
                }
                
                HStack {
                    Text("Delivery Fee")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    Text("रू\(deliveryFee)")
                        .font(.system(size: 14))
                }
                
                Divider()
                
                HStack {
                    Text("Total")
                        .font(.system(size: 16, weight: .bold))
                    
                    Spacer()
                    
                    Text("रू\(totalAmount)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.Thrift.primaryFallback)
                }
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white))
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private var placeOrderButton: some View {
        Button {
            placeOrder()
        } label: {
            Text("Place Order")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isFormValid ? Color.Thrift.primaryFallback : Color.gray)
                )
                .padding(.top, 10)
                .padding(.bottom, 30)
        }
        .disabled(!isFormValid)
    }
    
    private var isFormValid: Bool {
        if useDefaultAddress {
            return buyer.address != nil
        } else {
            return !shippingAddress.street.isEmpty &&
                   !shippingAddress.city.isEmpty &&
                   !shippingAddress.province.isEmpty &&
                   !shippingAddress.postalCode.isEmpty
        }
    }
    
    private var deliveryFee: Int {
        switch selectedDeliveryMethod {
        case .standardDelivery:
            return 100
        case .expressDelivery:
            return 200
        case .localPickup:
            return 0
        }
    }
    
    private var totalAmount: Int {
        return Int(product.price) + deliveryFee
    }
    
    private func paymentIcon(for method: Order.PaymentMethod) -> String {
        switch method {
        case .eSewa:
            return "wallet.pass"
        case .khalti:
            return "creditcard"
        case .fonepay:
            return "phone"
        case .cashOnDelivery:
            return "banknote"
        case .paypal:
            return "p.square"
        case .creditCard:
            return "creditcard.fill"
        }
    }
    
    private func placeOrder() {
        isPlacingOrder = true
        
        // Get the appropriate shipping address
        let address: User.Address
        if useDefaultAddress, let userAddress = buyer.address {
            address = userAddress
        } else {
            address = shippingAddress
        }
        
        // Call the order service
        orderService.placeOrder(
            product: product,
            buyer: buyer,
            shippingAddress: address,
            paymentMethod: selectedPaymentMethod,
            deliveryMethod: selectedDeliveryMethod
        ) { success, error in
            isPlacingOrder = false
            
            if success {
                orderPlaced = true
            } else {
                orderError = error ?? "An unknown error occurred"
            }
        }
    }
}

struct CheckoutView_Previews: PreviewProvider {
    static var previews: some View {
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
            isSold: false,
            sustainabilityScore: 18,
            isAuthenticated: true,
            isPromoted: true,
            isFromVerifiedSeller: true
        )
        
        CheckoutView(product: mockProduct, buyer: mockBuyer)
    }
} 