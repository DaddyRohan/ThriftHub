import SwiftUI

struct ProductDetailView: View {
    let product: Product
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedImageIndex = 0
    @State private var isExpanded = false
    @State private var showingFullDescription = false
    @State private var showingContact = false
    @State private var showingCheckout = false
    @State private var scrollOffset: CGFloat = 0
    @EnvironmentObject var wishlistService: WishlistService
    
    var body: some View {
        ZStack(alignment: .top) {
            // Background
            Color.Thrift.backgroundFallback.ignoresSafeArea()
            
            // Main scroll content with offset tracking
            ScrollView {
                GeometryReader { geometry in
                    Color.clear.preference(
                        key: ScrollOffsetPreferenceKey.self,
                        value: geometry.frame(in: .named("scrollView")).minY
                    )
                }
                .frame(height: 0)
                
                VStack(alignment: .leading, spacing: 0) {
                    // Product Images with parallax
                    imageCarousel
                        .scaleEffect(max(1, min(1.1, 1 + (scrollOffset / 1000))))
                    
                    // Product details with staggered animation
                    VStack(alignment: .leading, spacing: 20) {
                        // Product name and price
                        productHeader
                            .staggeredAppear(index: 0, baseDelay: 0.1)
                        
                        // Seller info
                        sellerInfoSection
                            .staggeredAppear(index: 1, baseDelay: 0.1)
                        
                        // Product description
                        descriptionSection
                            .staggeredAppear(index: 2, baseDelay: 0.1)
                        
                        // Product details (condition, etc)
                        productDetailsSection
                            .staggeredAppear(index: 3, baseDelay: 0.1)
                        
                        // Sustainability impact card
                        if let sustainabilityScore = product.sustainabilityScore {
                            sustainabilitySection(score: sustainabilityScore)
                                .staggeredAppear(index: 4, baseDelay: 0.1)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 16)
                    .padding(.bottom, 100) // Space for the fixed bottom bar
                    .background(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.Thrift.surfaceFallback)
                            .shadow(color: Color.black.opacity(0.05), radius: 15, x: 0, y: -5)
                            .offset(y: -20)
                    )
                    .offset(y: -20)
                }
            }
            .coordinateSpace(name: "scrollView")
            .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                scrollOffset = value
            }
            
            // Custom back button
            VStack {
                HStack(spacing: 16) {
                    Button {
                        withAnimation(.spring()) {
                            presentationMode.wrappedValue.dismiss()
                        }
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(Circle().fill(.ultraThinMaterial))
                            .shadow(color: Color.black.opacity(0.15), radius: 5, x: 0, y: 2)
                    }
                    
                    Spacer()
                    
                    Button {
                        withAnimation(.spring()) {
                            _ = wishlistService.toggleWishlist(product)
                        }
                    } label: {
                        Image(systemName: wishlistService.isInWishlist(product) ? "heart.fill" : "heart")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(wishlistService.isInWishlist(product) ? .Thrift.accentFallback : .white)
                            .padding(12)
                            .background(Circle().fill(.ultraThinMaterial))
                            .shadow(color: Color.black.opacity(0.15), radius: 5, x: 0, y: 2)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                Spacer()
            }
            
            // Bottom action bar with glass effect
            VStack {
                Spacer()
                
                HStack(spacing: 16) {
                    // Price display
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Price")
                            .font(.system(size: 12))
                            .foregroundColor(.Thrift.textFallback.opacity(0.7))
                        
                        Text("रू\(Int(product.price))")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.Thrift.textFallback)
                    }
                    
                    Spacer()
                    
                    // Contact button
                    Button {
                        showingContact = true
                    } label: {
                        Text("Contact")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.Thrift.primaryFallback)
                            .frame(height: 50)
                            .frame(minWidth: 100)
                            .background(
                                Capsule()
                                    .stroke(Color.Thrift.primaryFallback, lineWidth: 1.5)
                            )
                    }
                    
                    // Buy Now button
                    Button {
                        showingCheckout = true
                    } label: {
                        Text("Buy Now")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(height: 50)
                            .frame(minWidth: 120)
                            .background(
                                Capsule()
                                    .fill(Color.Thrift.primaryFallback)
                                    .shadow(color: Color.Thrift.primaryFallback.opacity(0.3), radius: 10, x: 0, y: 5)
                            )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .background(
                    Rectangle()
                        .fill(Material.ultraThinMaterial)
                        .overlay(
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(height: 0.5),
                            alignment: .top
                        )
                )
            }
            .ignoresSafeArea(.all, edges: .bottom)
        }
        .navigationBarHidden(true)
        .sheet(isPresented: $showingContact) {
            ExtendedContactView(product: product)
        }
        .sheet(isPresented: $showingCheckout) {
            // Pass the current user from AuthService as the buyer in a real app
            // For now, we're using a mock buyer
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
            CheckoutView(product: product, buyer: mockBuyer)
        }
    }
    
    // MARK: - Component Views
    
    private var imageCarousel: some View {
        TabView(selection: $selectedImageIndex) {
            ForEach(0..<max(1, product.images.count), id: \.self) { index in
                ZStack {
                    if !product.images.isEmpty && index < product.images.count {
                        AsyncImage(url: URL(string: product.images[index])) { phase in
                            switch phase {
                            case .empty:
                                Rectangle()
                                    .fill(Color.gray.opacity(0.2))
                                    .shimmer()
                            case .success(let image):
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            case .failure:
                                Rectangle()
                                    .fill(Color.gray.opacity(0.2))
                                    .overlay(
                                        Image(systemName: "photo")
                                            .foregroundColor(.gray)
                                    )
                            @unknown default:
                                Rectangle()
                                    .fill(Color.gray.opacity(0.2))
                            }
                        }
                    } else {
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .overlay(
                                Image(systemName: "photo")
                                    .foregroundColor(.gray)
                            )
                    }
                }
            }
        }
        .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        .frame(height: 400)
    }
    
    private var productHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(product.name)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.Thrift.textFallback)
                
                Spacer()
                
                if product.isAuthenticated {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.seal.fill")
                            .symbolRenderingMode(.multicolor)
                            .font(.system(size: 14))
                        
                        Text("Verified")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.Thrift.primaryFallback)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.Thrift.primaryFallback.opacity(0.1))
                    )
                }
            }
            
            HStack(spacing: 6) {
                Text("रू\(Int(product.price))")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.Thrift.primaryFallback)
                
                if let originalPrice = product.originalPrice, originalPrice > product.price {
                    Text("रू\(Int(originalPrice))")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                        .strikethrough()
                    
                    let discount = Int((1 - (product.price / originalPrice)) * 100)
                    Text("\(discount)% off")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.Thrift.accentFallback)
                }
            }
        }
    }
    
    private var sellerInfoSection: some View {
        HStack(spacing: 12) {
            // Seller avatar
            Circle()
                .fill(Color.Thrift.primaryFallback.opacity(0.1))
                .frame(width: 50, height: 50)
                .overlay(
                    Text(String(product.seller.username.prefix(1).uppercased()))
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.Thrift.primaryFallback)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(product.seller.username)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.Thrift.textFallback)
                    
                    if product.seller.isVerified {
                        Image(systemName: "checkmark.circle.fill")
                            .symbolRenderingMode(.multicolor)
                            .font(.system(size: 12))
                    }
                }
                
                HStack(spacing: 4) {
                    // Star rating
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: star <= Int(product.seller.rating) ? "star.fill" : "star")
                                .font(.system(size: 12))
                                .foregroundColor(.Thrift.secondaryFallback)
                        }
                    }
                    
                    Text("\(product.seller.rating, specifier: "%.1f")")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.Thrift.textFallback)
                }
            }
            
            Spacer()
            
            Button(action: {
                // View seller profile
            }) {
                Text("View Profile")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.Thrift.primaryFallback)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.Thrift.primaryFallback, lineWidth: 1)
                    )
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        )
    }
    
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Description")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.Thrift.textFallback)
            
            if showingFullDescription || product.description.count <= 150 {
                Text(product.description)
                    .font(.system(size: 16))
                    .foregroundColor(.Thrift.textFallback.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
                    .animation(.easeIn, value: showingFullDescription)
            } else {
                Text(product.description.prefix(150) + "...")
                    .font(.system(size: 16))
                    .foregroundColor(.Thrift.textFallback.opacity(0.8))
                    .fixedSize(horizontal: false, vertical: true)
                    .animation(.easeIn, value: showingFullDescription)
                
                Button(action: {
                    withAnimation(.easeInOut) {
                        showingFullDescription = true
                    }
                }) {
                    Text("Read more")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.Thrift.primaryFallback)
                }
            }
        }
    }
    
    private var productDetailsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Details")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.Thrift.textFallback)
            
            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 16) {
                    detailRow(title: "Condition", value: product.condition.rawValue)
                    detailRow(title: "Category", value: product.category.rawValue)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                VStack(alignment: .leading, spacing: 16) {
                    detailRow(title: "Posted", value: timeAgo(from: product.datePosted))
                    detailRow(title: "Status", value: product.isSold ? "Sold" : "Available")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
    
    private func sustainabilitySection(score: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "leaf.circle.fill")
                    .symbolRenderingMode(.multicolor)
                    .foregroundStyle(Color.Thrift.primaryFallback, Color.green.opacity(0.5))
                    .font(.system(size: 24))
                
                Text("Sustainability Impact")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.Thrift.textFallback)
            }
            
            HStack(spacing: 20) {
                VStack(alignment: .center, spacing: 10) {
                    Text("\(score)")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.Thrift.primaryFallback)
                    
                    Text("kg CO₂ saved")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                }
                .frame(width: 100)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.Thrift.primaryFallback.opacity(0.1))
                )
                
                VStack(alignment: .leading, spacing: 10) {
                    Text("By purchasing this pre-loved item instead of a new one, you're helping reduce carbon emissions and waste.")
                        .font(.system(size: 14))
                        .foregroundColor(.Thrift.textFallback.opacity(0.8))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
        )
    }
    
    private func detailRow(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.gray)
            
            Text(value)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.Thrift.textFallback)
        }
    }
    
    // MARK: - Helper Functions
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
    
    private func timeAgo(from date: Date) -> String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.day, .hour, .minute], from: date, to: now)
        
        if let day = components.day, day > 0 {
            return day == 1 ? "1 day ago" : "\(day) days ago"
        } else if let hour = components.hour, hour > 0 {
            return hour == 1 ? "1 hour ago" : "\(hour) hours ago"
        } else if let minute = components.minute, minute > 0 {
            return minute == 1 ? "1 minute ago" : "\(minute) minutes ago"
        } else {
            return "Just now"
        }
    }
}

// Contact seller sheet view
struct ContactSellerView: View {
    let product: Product
    @Environment(\.presentationMode) var presentationMode
    @State private var message = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Seller info
                HStack(spacing: 16) {
                    // Avatar
                    Circle()
                        .fill(Color.Thrift.primaryFallback.opacity(0.1))
                        .frame(width: 60, height: 60)
                        .overlay(
                            Text(String(product.seller.username.prefix(1).uppercased()))
                                .font(.system(size: 22, weight: .medium))
                                .foregroundColor(.Thrift.primaryFallback)
                        )
                    
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(product.seller.username)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.Thrift.textFallback)
                            
                            if product.seller.isVerified {
                                Image(systemName: "checkmark.circle.fill")
                                    .symbolRenderingMode(.multicolor)
                                    .font(.system(size: 14))
                            }
                        }
                        
                        Text("Usually responds within 2 hours")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                    }
                    
                    Spacer()
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
                )
                
                // Message options
                VStack(spacing: 16) {
                    // Message button
                    Button(action: {
                        // Send message action
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        HStack {
                            Image(systemName: "message.fill")
                                .font(.system(size: 16))
                            
                            Text("Send Message")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .foregroundColor(.white)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.Thrift.primaryFallback)
                        )
                    }
                    
                    // Phone call button
                    if let phone = product.seller.phone {
                        Button(action: {
                            if let url = URL(string: "tel://\(phone.replacingOccurrences(of: " ", with: ""))") {
                                UIApplication.shared.open(url)
                            }
                        }) {
                            HStack {
                                Image(systemName: "phone.fill")
                                    .font(.system(size: 16))
                                
                                Text("Call: \(phone)")
                                    .font(.system(size: 16, weight: .semibold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundColor(.Thrift.primaryFallback)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.Thrift.primaryFallback, lineWidth: 1)
                            )
                        }
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Contact Seller")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        presentationMode.wrappedValue.dismiss()
                    }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.Thrift.textFallback)
                    }
                }
            }
        }
    }
}
