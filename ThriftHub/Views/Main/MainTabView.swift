  import SwiftUI

struct MainTabView: View {
    @ObservedObject var authService: AuthService
    @State private var selectedTab = 0
    @StateObject private var productService = ProductService()
    @StateObject private var messageService = MessageService()
    @EnvironmentObject var wishlistService: WishlistService
    @Namespace private var namespace
    @State private var tabBarOffset: CGFloat = 0
    @State private var previousScrollOffset: CGFloat = 0
    @State private var tabBarVisible = true
    
    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                // Home Tab
                HomeView(productService: productService)
                    .tag(0)
                    .onPreferenceChange(ScrollOffsetPreferenceKey.self) { offset in
                        handleScrollOffset(offset)
                    }
                
                // Explore Tab
                CategoriesView(productService: productService)
                    .tag(1)
                    .onPreferenceChange(ScrollOffsetPreferenceKey.self) { offset in
                        handleScrollOffset(offset)
                    }
                
                // Sell Tab
                SellView(productService: productService)
                    .tag(2)
                
                // Wishlist Tab
                WishlistView(wishlistService: wishlistService)
                    .tag(3)
                    .onPreferenceChange(ScrollOffsetPreferenceKey.self) { offset in
                        handleScrollOffset(offset)
                    }
                
                // Combined Messages & Profile Tab
                TabMenuView(messageService: messageService, authService: authService)
                    .tag(4)
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            
            // Custom Liquid Glass Tab Bar
            LiquidGlassComponents.LiquidTabBar(
                items: [
                    LiquidGlassComponents.LiquidTabBar.TabItem(
                        title: "Home",
                        icon: "house",
                        selectedIcon: "house.fill",
                        namespace: namespace
                    ),
                    LiquidGlassComponents.LiquidTabBar.TabItem(
                        title: "Explore",
                        icon: "magnifyingglass",
                        selectedIcon: "magnifyingglass",
                        namespace: namespace
                    ),
                    LiquidGlassComponents.LiquidTabBar.TabItem(
                        title: "Sell",
                        icon: "plus.circle",
                        selectedIcon: "plus.circle.fill",
                        namespace: namespace,
                        glowColor: Color.Thrift.primaryFallback.opacity(0.5)
                    ),
                    LiquidGlassComponents.LiquidTabBar.TabItem(
                        title: "Wishlist",
                        icon: "heart",
                        selectedIcon: "heart.fill",
                        namespace: namespace
                    ),
                    LiquidGlassComponents.LiquidTabBar.TabItem(
                        title: "More",
                        icon: "ellipsis",
                        selectedIcon: "ellipsis",
                        namespace: namespace
                    )
                ],
                selectedTab: $selectedTab,
                glowEffect: true
            )
            .padding(.bottom, 8)
            .offset(y: tabBarOffset)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: tabBarOffset)
        }
    }
    
    private func handleScrollOffset(_ offset: CGFloat) {
        let scrollDifference = offset - previousScrollOffset
        
        // Hide tab bar when scrolling down, show when scrolling up
        if scrollDifference < -20 && tabBarVisible {
            tabBarVisible = false
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                tabBarOffset = 100 // Move tab bar off screen
            }
        } else if (scrollDifference > 20 || offset > -10) && !tabBarVisible {
            tabBarVisible = true
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                tabBarOffset = 0 // Show tab bar
            }
        }
        
        // Update previous offset
        if abs(scrollDifference) > 5 {
            previousScrollOffset = offset
        }
    }
}

// Tab Menu View - Combined Messages & Profile
struct TabMenuView: View {
    @ObservedObject var messageService: MessageService
    @ObservedObject var authService: AuthService
    @State private var selectedOption = 0
    @Namespace private var segmentNamespace
    @State private var animateGlow = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.Thrift.backgroundFallback,
                        Color.Thrift.backgroundFallback.opacity(0.95)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                // Animated bubble effect in background
                ZStack {
                    ForEach(0..<8) { index in
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.Thrift.primaryFallback.opacity(0.05),
                                        Color.Thrift.secondaryFallback.opacity(0.03)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: CGFloat.random(in: 100...200))
                            .position(
                                x: CGFloat.random(in: -50...UIScreen.main.bounds.width + 50),
                                y: CGFloat.random(in: -50...UIScreen.main.bounds.height + 50)
                            )
                            .blur(radius: 20)
                            .opacity(animateGlow ? 0.7 : 0.3)
                            .animation(
                                Animation.easeInOut(duration: Double.random(in: 5...8))
                                    .repeatForever(autoreverses: true)
                                    .delay(Double.random(in: 0...3)),
                                value: animateGlow
                            )
                    }
                }
                .onAppear {
                    animateGlow = true
                }
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Custom segmented control with enhanced Liquid Glass effect
                    HStack(spacing: 0) {
                        segmentButton(title: "Messages", index: 0)
                        segmentButton(title: "Profile", index: 1)
                    }
                    .frame(height: 50)
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .background(
                        ZStack {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(.ultraThinMaterial)
                                .opacity(0.7)
                            
                            // Subtle border
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [
                                            .white.opacity(0.6),
                                            .white.opacity(0.2),
                                            .white.opacity(0.1),
                                            .clear
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 0.5
                                )
                        }
                    )
                    .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    
                    // Content based on selected option
                    if selectedOption == 0 {
                        ConversationsView(messageService: messageService, authService: authService)
                            .navigationBarHidden(true)
                    } else {
                        ProfileView(authService: authService)
                            .navigationBarHidden(true)
                    }
                }
                .navigationTitle(selectedOption == 0 ? "Messages" : "Profile")
            }
        }
    }
    
    private func segmentButton(title: String, index: Int) -> some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedOption = index
            }
        }) {
            VStack {
                Text(title)
                    .font(.system(size: 16, weight: selectedOption == index ? .semibold : .medium))
                    .foregroundColor(selectedOption == index ? Color.Thrift.primaryFallback : .secondary)
                    .padding(.top, 4)
                
                ZStack {
                    if selectedOption == index {
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        Color.Thrift.primaryFallback,
                                        Color.Thrift.primaryFallback.opacity(0.7)
                                    ]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(height: 3)
                            .matchedGeometryEffect(id: "SEGMENT_INDICATOR", in: segmentNamespace)
                            .shadow(color: Color.Thrift.primaryFallback.opacity(0.3), radius: 3, x: 0, y: 1)
                    } else {
                        Rectangle()
                            .fill(Color.clear)
                            .frame(height: 3)
                    }
                }
                .padding(.top, 6)
            }
            .padding(.horizontal)
        }
        .buttonStyle(PlainButtonStyle())
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
    }
}

// Enhanced Explore View (formerly Categories View)
struct CategoriesView: View {
    let productService: ProductService
    @State private var selectedCategory: Product.Category?
    @State private var searchText = ""
    @State private var showingSearchResults = false
    @State private var showingProductDetail = false
    @State private var selectedProduct: Product?
    @EnvironmentObject var wishlistService: WishlistService
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.Thrift.backgroundFallback.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Search bar
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.gray)
                                .padding(.leading, 8)
                            
                            TextField("Search for items...", text: $searchText)
                                .padding(.vertical, 10)
                                .submitLabel(.search)
                                .onSubmit {
                                    if !searchText.isEmpty {
                                        productService.searchProducts(query: searchText)
                                        showingSearchResults = true
                                    }
                                }
                            
                            if !searchText.isEmpty {
                                Button(action: {
                                    searchText = ""
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.gray)
                                        .padding(.trailing, 8)
                                }
                            }
                        }
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .padding(.horizontal)
                        
                        // Featured categories section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Browse Categories")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                            
                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(Product.Category.allCases, id: \.self) { category in
                                    CategoryCard(category: category) {
                                        selectedCategory = category
                                        searchText = category.rawValue
                                        productService.searchProducts(query: category.rawValue)
                                        showingSearchResults = true
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        // Popular items section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Popular Items")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(productService.featuredProducts.prefix(5)) { product in
                                        ProductCard(product: product, width: 160)
                                            .onTapGesture {
                                                selectedProduct = product
                                                showingProductDetail = true
                                            }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding(.top, 10)
                        
                        // Recently viewed section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Trending Now")
                                .font(.title2)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 16) {
                                    ForEach(productService.recommendedProducts.prefix(5)) { product in
                                        ProductCard(product: product, width: 160)
                                            .onTapGesture {
                                                selectedProduct = product
                                                showingProductDetail = true
                                            }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding(.top, 10)
                        .padding(.bottom, 20)
                    }
                }
            }
            .navigationTitle("Explore")
            .onAppear {
                productService.fetchFeaturedProducts()
                productService.fetchRecommendedProducts()
            }
            .sheet(isPresented: $showingSearchResults) {
                NavigationView {
                    SearchView(productService: productService, searchText: $searchText)
                }
            }
            .sheet(isPresented: $showingProductDetail) {
                if let product = selectedProduct {
                    ProductDetailView(product: product)
                        .environmentObject(wishlistService)
                }
            }
        }
    }
}

// Enhanced Category Card
struct CategoryCard: View {
    let category: Product.Category
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack {
                ZStack {
                    Circle()
                        .fill(Color.Thrift.primaryFallback.opacity(0.1))
                        .frame(width: 70, height: 70)
                    
                    Image(systemName: categoryIcon(for: category))
                        .font(.system(size: 30))
                        .foregroundColor(.Thrift.primaryFallback)
                }
                
                Text(category.rawValue)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.Thrift.textFallback)
                    .padding(.top, 8)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .frame(height: 40)
            }
            .padding(.vertical)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
            )
        }
    }
    
    // Mapping categories to SF Symbols icons
    private func categoryIcon(for category: Product.Category) -> String {
        switch category {
        case .clothing:
            return "tshirt"
        case .traditionalAttire:
            return "theatermasks.fill"
        case .accessories:
            return "eyeglasses"
        case .homeGoods:
            return "house"
        case .electronics:
            return "desktopcomputer"
        case .furniture:
            return "bed.double"
        case .books:
            return "book"
        case .beauty:
            return "sparkles"
        case .toys:
            return "gamecontroller"
        case .sports:
            return "sportscourt"
        case .other:
            return "ellipsis.circle"
        }
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView(authService: AuthService())
            .environmentObject(WishlistService())
    }
}

 
