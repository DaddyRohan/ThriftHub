import SwiftUI

struct ProfileView: View {
    @ObservedObject var authService: AuthService
    @State private var selectedSegment = 0
    @State private var showingSettings = false
    @State private var showingEditProfile = false
    @Namespace private var namespace
    
    // Mock user data - in real app this would come from a service
    let user = User(
        id: "1",
        username: "Rohan",
        email: "rohan@example.com",
        profileImageURL: nil,
        isVerified: true,
        joinDate: Date().addingTimeInterval(-86400 * 120), // 120 days ago
        rating: 4.8,
        reviewCount: 15,
        bio: "Sustainability enthusiast and thrift shopper. I enjoy finding unique items and giving them a second life."
    )
    
    // Mock listings - in real app this would come from a service
    let activeListings = [
        Product(
            id: "1",
            name: "Vintage Leather Jacket",
            price: 1200,
            originalPrice: 2500,
            description: "Genuine leather jacket in excellent condition. Barely worn.",
            condition: .excellent,
            category: .clothing,
            location: "Kathmandu",
            datePosted: Date().addingTimeInterval(-86400 * 3),
            images: [],
            seller: User(id: "1", username: "Rohan", email: "rohan@example.com", profileImageURL: nil, isVerified: true, joinDate: Date(), rating: 4.8, reviewCount: 15, bio: ""),
            sustainabilityScore: 2.5
        ),
        Product(
            id: "2",
            name: "Mechanical Watch",
            price: 800,
            originalPrice: nil,
            description: "Beautiful mechanical watch in working condition.",
            condition: .good,
            category: .accessories,
            location: "Lalitpur",
            datePosted: Date().addingTimeInterval(-86400 * 5),
            images: [],
            seller: User(id: "1", username: "Rohan", email: "rohan@example.com", profileImageURL: nil, isVerified: true, joinDate: Date(), rating: 4.8, reviewCount: 15, bio: ""),
            sustainabilityScore: 1.8
        )
    ]
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {
                    // Header with profile image and info with Liquid Glass effect
                    profileHeader
                        .padding(.top, 20)
                    
                    // Stats panel with Liquid Glass effect
                    statsPanel
                    
                    // Segmented control with Liquid Glass effect
                    segmentedControl
                        .padding(.top, 10)
                    
                    // Content based on selected segment
                    content
                        .padding(.bottom, 80)
                }
                .padding(.horizontal)
            }
            // Use liquidBackground for entire screen background
            .background(
                Color.Thrift.backgroundFallback
                    .ignoresSafeArea()
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingSettings = true
                    }) {
                        Image(systemName: "gear")
                            .foregroundColor(.Thrift.textFallback)
                    }
                }
            }
        }
    }
    
    private var profileHeader: some View {
        VStack(spacing: 16) {
            ZStack {
                // Background blur circle with gradient overlay
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 110, height: 110)
                    .overlay(
                        Circle()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.6),
                                        .white.opacity(0.3),
                                        .clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                
                // Profile image placeholder
                Image(systemName: "person.fill")
                    .font(.system(size: 45))
                    .foregroundColor(Color.Thrift.primaryFallback)
                
                // Verification badge with Liquid Glass effect
                if user.isVerified {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 30, height: 30)
                            .overlay(
                                Circle()
                                    .strokeBorder(
                                        LinearGradient(
                                            colors: [
                                                .white.opacity(0.7),
                                                .white.opacity(0.3)
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        ),
                                        lineWidth: 1.5
                                    )
                            )
                        
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.Thrift.successFallback)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    .offset(x: 35, y: 35)
                }
            }
            
            VStack(spacing: 6) {
                Text(user.username)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Member since \(formatDate(user.joinDate))")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            if !user.bio.isEmpty {
                Text(user.bio)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding(.top, 6)
                    .padding(.horizontal)
            }
            
            LiquidGlassComponents.LiquidButton(
                title: "Edit Profile",
                icon: "pencil",
                isPrimary: false,
                action: {
                    showingEditProfile = true
                }
            )
            .frame(width: 160)
            .padding(.top, 8)
        }
        .padding(.vertical, 24)
        .frame(maxWidth: .infinity)
        .liquidBackground(cornerRadius: 24, isInteractive: true)
    }
    
    private var statsPanel: some View {
        HStack(spacing: 20) {
            // Stat cards with Liquid Glass effect
            statCard(value: user.rating.description, label: "Rating", icon: "star.fill", iconColor: .yellow)
            statCard(value: "\(user.reviewCount)", label: "Reviews", icon: "text.bubble", iconColor: .Thrift.primaryFallback)
            statCard(value: "\(activeListings.count)", label: "Listings", icon: "tag", iconColor: .Thrift.accentFallback)
        }
    }
    
    private func statCard(value: String, label: String, icon: String, iconColor: Color) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Circle()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.6),
                                        .white.opacity(0.1)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 1
                            )
                    )
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(iconColor)
            }
            
            Text(value)
                .font(.system(size: 18, weight: .bold))
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .liquidBackground(cornerRadius: 16)
    }
    
    private var segmentedControl: some View {
        HStack(spacing: 0) {
            segmentButton(title: "Listings", index: 0)
            segmentButton(title: "Saved", index: 1)
            segmentButton(title: "Reviews", index: 2)
        }
        .frame(height: 48)
        .liquidBackground(cornerRadius: 12)
    }
    
    private func segmentButton(title: String, index: Int) -> some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedSegment = index
            }
        }) {
            VStack {
                Text(title)
                    .font(.system(size: 14, weight: selectedSegment == index ? .semibold : .medium))
                    .foregroundColor(selectedSegment == index ? Color.Thrift.primaryFallback : .secondary)
                
                ZStack {
                    if selectedSegment == index {
                        Rectangle()
                            .fill(Color.Thrift.primaryFallback)
                            .frame(height: 3)
                            .matchedGeometryEffect(id: "SEGMENT_INDICATOR", in: namespace)
                    } else {
                        Rectangle()
                            .fill(Color.clear)
                            .frame(height: 3)
                    }
                }
            }
            .padding(.horizontal)
        }
        .buttonStyle(PlainButtonStyle())
        .frame(maxWidth: .infinity)
    }
    
    private var content: some View {
        Group {
            switch selectedSegment {
            case 0:
                activeListingsView
            case 1:
                savedItemsView
            case 2:
                reviewsView
            default:
                EmptyView()
            }
        }
    }
    
    private var activeListingsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(activeListings) { product in
                LiquidGlassComponents.LiquidCard(
                    title: product.name,
                    subtitle: "NPR \(product.price) • \(formatDate(product.datePosted))",
                    icon: "tag.fill",
                    action: {
                        // Navigate to product detail
                    }
                )
            }
        }
        .padding(.top, 10)
    }
    
    private var savedItemsView: some View {
        VStack {
            Image(systemName: "heart.fill")
                .font(.system(size: 40))
                .foregroundColor(.Thrift.primaryFallback.opacity(0.3))
                .padding()
            
            Text("No saved items yet")
                .font(.headline)
            
            Text("Items you save will appear here")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 200)
        .liquidBackground(cornerRadius: 16)
        .padding(.top, 10)
    }
    
    private var reviewsView: some View {
        VStack {
            Image(systemName: "star.fill")
                .font(.system(size: 40))
                .foregroundColor(.Thrift.primaryFallback.opacity(0.3))
                .padding()
            
            Text("No reviews yet")
                .font(.headline)
            
            Text("When people review your items, they'll appear here")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 200)
        .liquidBackground(cornerRadius: 16)
        .padding(.top, 10)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView(authService: AuthService())
    }
} 