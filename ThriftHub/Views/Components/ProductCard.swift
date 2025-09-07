import SwiftUI

struct ProductCard: View {
    let product: Product
    let width: CGFloat
    @State private var isPressed = false
    @State private var isLoading = true
    @State private var isFavorite = false
    @State private var animateGlow = false
    @EnvironmentObject var wishlistService: WishlistService
    
    init(product: Product, width: CGFloat = 170) {
        self.product = product
        self.width = width
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Product Image with enhanced styling
            ZStack(alignment: .topTrailing) {
                ZStack(alignment: .bottomLeading) {
                    // Modern image container with gradient overlay
                    ZStack {
                        if let imageUrl = URL(string: product.images.first ?? "") {
                            AsyncImage(url: imageUrl) { phase in
                                switch phase {
                                case .empty:
                                    Rectangle()
                                        .fill(
                                            LinearGradient(
                                                gradient: Gradient(colors: [
                                                    Color.gray.opacity(0.3),
                                                    Color.gray.opacity(0.1)
                                                ]),
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .shimmer()
                                        .frame(width: width, height: width * 1.2)
                                case .success(let image):
                                    image
                                        .resizable()
                                        .aspectRatio(contentMode: .fill)
                                        .frame(width: width, height: width * 1.2)
                                        .onAppear { isLoading = false }
                                        .overlay(
                                            // Subtle shine effect overlay
                                            Rectangle()
                                                .fill(
                                                    LinearGradient(
                                                        gradient: Gradient(colors: [
                                                            .white.opacity(animateGlow ? 0.1 : 0),
                                                            .white.opacity(animateGlow ? 0.3 : 0),
                                                            .white.opacity(animateGlow ? 0.1 : 0)
                                                        ]),
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    )
                                                )
                                                .onAppear {
                                                    withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                                                        animateGlow = true
                                                    }
                                                }
                                        )
                                case .failure:
                                    ZStack {
                                        Rectangle()
                                            .fill(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [
                                                        Color.Thrift.primaryFallback.opacity(0.3),
                                                        Color.Thrift.primaryFallback.opacity(0.1)
                                                    ]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .frame(width: width, height: width * 1.2)
                                        
                                        VStack(spacing: 8) {
                                            Image(systemName: "photo.artframe")
                                                .font(.system(size: 24))
                                                .foregroundColor(.Thrift.primaryFallback)
                                            Text("Image")
                                                .font(.system(size: 12, weight: .medium))
                                                .foregroundColor(.Thrift.primaryFallback)
                                        }
                                    }
                                @unknown default:
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(width: width, height: width * 1.2)
                                }
                            }
                        } else {
                            ZStack {
                                Rectangle()
                                    .fill(
                                        LinearGradient(
                                            gradient: Gradient(colors: [
                                                Color.Thrift.primaryFallback.opacity(0.3),
                                                Color.Thrift.primaryFallback.opacity(0.1)
                                            ]),
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: width, height: width * 1.2)
                                
                                VStack(spacing: 8) {
                                    Image(systemName: "photo.artframe")
                                        .font(.system(size: 24))
                                        .foregroundColor(.Thrift.primaryFallback)
                                    Text("Image")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(.Thrift.primaryFallback)
                                }
                            }
                        }
                        
                        // Subtle gradient overlay for better text readability
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.clear,
                                        Color.black.opacity(0.1)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: width, height: width * 1.2)
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    // Modern category badge
                    HStack {
                        Text(product.category.rawValue)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                Capsule()
                                    .fill(.ultraThinMaterial)
                                    .overlay(
                                        Capsule()
                                            .fill(categoryColor(for: product.category).opacity(0.7))
                                    )
                                    .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
                            )
                        
                        Spacer()
                    }
                    .padding(12)
                }
                
                // Enhanced favorite button with liquid glass effect
                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .medium)
                    impact.impactOccurred()
                    
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                        isFavorite = wishlistService.toggleWishlist(product)
                    }
                }) {
                    Image(systemName: wishlistService.isInWishlist(product) ? "heart.fill" : "heart")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(wishlistService.isInWishlist(product) ? .white : .white.opacity(0.8))
                        .frame(width: 36, height: 36)
                        .background(
                            ZStack {
                                Circle()
                                    .fill(.ultraThinMaterial)
                                Circle()
                                    .fill(wishlistService.isInWishlist(product) ? Color.Thrift.accentFallback.opacity(0.7) : Color.black.opacity(0.2))
                            }
                            .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
                        )
                        .scaleEffect(wishlistService.isInWishlist(product) ? 1.1 : 1.0)
                        .overlay(
                            wishlistService.isInWishlist(product) ?
                            Circle()
                                .stroke(
                                    LinearGradient(
                                        colors: [
                                            .white.opacity(0.6),
                                            .white.opacity(0.2),
                                            .clear
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1.5
                                )
                            : nil
                        )
                }
                .padding(12)
                
                // Enhanced sustainability badge with liquid glass effect
                if let score = product.sustainabilityScore, score > 0 {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            VStack(spacing: 2) {
                                Image(systemName: "leaf.fill")
                                    .font(.system(size: 12))
                                    .foregroundColor(.white)
                                Text("\(score)")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundColor(.white)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 6)
                            .background(
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(.ultraThinMaterial)
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.Thrift.successFallback.opacity(0.7))
                                }
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .stroke(
                                            LinearGradient(
                                                colors: [
                                                    .white.opacity(0.6),
                                                    .white.opacity(0.2),
                                                    .clear
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 1
                                        )
                                )
                                .shadow(color: Color.black.opacity(0.15), radius: 4, x: 0, y: 2)
                            )
                            .padding(12)
                        }
                    }
                }
            }
            .frame(height: width * 1.2)
            
            // Modern product details section with liquid glass effect
            VStack(alignment: .leading, spacing: 8) {
                // Product name
                Text(product.name)
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(2)
                    .foregroundColor(.Thrift.textFallback)
                    .multilineTextAlignment(.leading)
                
                // Enhanced price display
                HStack(alignment: .bottom, spacing: 6) {
                    Text("₹\(Int(product.price))")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.Thrift.primaryFallback)
                    
                    if let originalPrice = product.originalPrice, originalPrice > product.price {
                        Text("₹\(Int(originalPrice))")
                            .font(.system(size: 13))
                            .foregroundColor(.gray)
                            .strikethrough()
                        
                        // Display discount percentage with liquid glass effect
                        if let discount = product.discountPercentage {
                            Text("\(discount)% OFF")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(
                                    ZStack {
                                        Capsule()
                                            .fill(.ultraThinMaterial)
                                        Capsule()
                                            .fill(Color.Thrift.accentFallback.opacity(0.7))
                                    }
                                )
                        }
                    }
                    
                    Spacer()
                }
                
                // Location and timing info
                HStack(spacing: 4) {
                    Image(systemName: "location.fill")
                        .font(.system(size: 11))
                        .foregroundColor(.Thrift.primaryFallback)
                    
                    Text(product.location)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    Image(systemName: "clock.fill")
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                    
                    Text(timeAgo(from: product.datePosted))
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                // Enhanced condition indicator with liquid glass effect
                HStack(spacing: 6) {
                    HStack(spacing: 2) {
                        ForEach(0..<5, id: \.self) { index in
                            Circle()
                                .fill(index < conditionRating(for: product.condition) ? Color.Thrift.primaryFallback : Color.gray.opacity(0.3))
                                .frame(width: 6, height: 6)
                        }
                    }
                    
                    Text(product.condition.rawValue)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    // Verified seller badge with liquid glass effect
                    if product.isFromVerifiedSeller {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: 10))
                                .foregroundColor(.Thrift.primaryFallback)
                            
                            Text("Verified")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(.Thrift.primaryFallback)
                        }
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(
                            Capsule()
                                .fill(.ultraThinMaterial)
                                .opacity(0.5)
                                .overlay(
                                    Capsule()
                                        .stroke(
                                            LinearGradient(
                                                colors: [
                                                    Color.Thrift.primaryFallback.opacity(0.5),
                                                    Color.Thrift.primaryFallback.opacity(0.2),
                                                    .clear
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 1
                                        )
                                )
                        )
                    }
                }
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .opacity(0.7)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.6),
                                        .white.opacity(0.2),
                                        .clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.5
                            )
                    )
            )
        }
        .frame(width: width)
        .scaleEffect(isPressed ? 0.96 : 1)
        .shadow(
            color: Color.black.opacity(isPressed ? 0.1 : 0.15),
            radius: isPressed ? 5 : 10,
            x: 0,
            y: isPressed ? 2 : 5
        )
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                }
            }
        }
    }
    
    // Helper function for time formatting
    private func timeAgo(from date: Date) -> String {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.day, .hour, .minute], from: date, to: now)
        
        if let day = components.day, day > 0 {
            return day == 1 ? "1d" : "\(day)d"
        } else if let hour = components.hour, hour > 0 {
            return hour == 1 ? "1h" : "\(hour)h"
        } else if let minute = components.minute, minute > 0 {
            return minute == 1 ? "1m" : "\(minute)m"
        } else {
            return "now"
        }
    }
    
    // Helper function for condition rating
    private func conditionRating(for condition: Product.Condition) -> Int {
        switch condition {
        case .new: return 5
        case .likeNew: return 4
        case .good: return 3
        case .fair: return 2
        case .poor: return 1
        }
    }
    
    // Helper function for category color
    private func categoryColor(for category: Product.Category) -> Color {
        switch category {
        case .clothing:
            return Color.blue
        case .traditionalAttire:
            return Color.Thrift.secondaryFallback
        case .accessories:
            return Color.purple
        case .homeGoods:
            return Color.Thrift.homeColor
        case .electronics:
            return Color.red
        case .books:
            return Color.teal
        case .beauty:
            return Color.pink
        case .sports:
            return Color.Thrift.sportsColor
        case .toys:
            return Color.Thrift.primaryFallback
        case .furniture:
            return Color.Thrift.homeColor
        case .other:
            return Color.gray
        }
    }
}

// MARK: - Preview
struct ProductCard_Previews: PreviewProvider {
    static var previews: some View {
        ProductCard(product: Product(
            id: "prod123",
            name: "Vintage Nepali Kurta",
            description: "Beautiful hand-embroidered traditional kurta",
            price: 1200.0,
            originalPrice: 3000.0,
            category: .traditionalAttire,
            condition: .good,
            images: ["https://example.com/kurta.jpg"],
            seller: User(
                id: "seller123",
                username: "preview_user",
                email: "preview@example.com",
                phone: "+977 123-4567890",
                profileImageURL: nil,
                address: nil,
                rating: 4.5,
                reviewCount: 10,
                dateJoined: Date(),
                isVerified: true
            ),
            location: "Kathmandu",
            datePosted: Date().addingTimeInterval(-86400),
            isSold: false,
            sustainabilityScore: 85,
            isAuthenticated: true,
            isPromoted: false
        ))
        .environmentObject(WishlistService())
        .padding()
        .previewLayout(.sizeThatFits)
    }
}

// MARK: - Shimmer Effect
extension View {
    func shimmer() -> some View {
        self.modifier(ShimmerEffect())
    }
}

struct ShimmerEffect: ViewModifier {
    @State private var phase: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: .clear, location: phase),
                            .init(color: .white.opacity(0.7), location: phase + 0.1),
                            .init(color: .clear, location: phase + 0.2)
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    .mask(content)
                    .onAppear {
                        withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                            phase = 0.8
                        }
                    }
                }
            )
    }
}