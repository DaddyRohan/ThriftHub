import SwiftUI
import UIKit

struct HomeView: View {
    @ObservedObject var productService: ProductService
    @EnvironmentObject var wishlistService: WishlistService
    @State private var searchText = ""
    @State private var selectedCategory: Product.Category?
    @State private var showingAllCategories = false
    @State private var showingProductDetail = false
    @State private var selectedProduct: Product?
    @State private var scrollOffset: CGFloat = 0
    @State private var isRefreshing = false
    @State private var showingSearchResults = false
    
    // Animation properties
    @State private var animateHeader = false
    @State private var isSearchActive = false
    @State private var headerOpacity = 1.0
    
    private let columns = [
        GridItem(.flexible(), spacing: 20),
        GridItem(.flexible(), spacing: 20)
    ]
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                backgroundView
                
                // Main ScrollView
                ScrollView {
                    GeometryReader { geometry in
                        Color.clear.preference(
                            key: ScrollOffsetPreferenceKey.self,
                            value: geometry.frame(in: .named("scrollView")).minY
                        )
                    }
                    .frame(height: 0)
                    
                    mainContent
                }
                .coordinateSpace(name: "scrollView")
                .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
                    scrollOffset = value
                    
                    // Pull to refresh
                    if scrollOffset > 80 && !isRefreshing {
                        let impact = UIImpactFeedbackGenerator(style: .medium)
                        impact.impactOccurred()
                        
                        isRefreshing = true
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            productService.fetchFeaturedProductsImmediate()
                            productService.fetchRecommendedProducts()
                            
                            withAnimation(.spring()) {
                                isRefreshing = false
                            }
                        }
                    }
                    
                    // Header animation
                    let scrollValue = abs(scrollOffset)
                    withAnimation(.easeOut(duration: 0.2)) {
                        animateHeader = scrollOffset < -20
                        headerOpacity = max(0.3, 1.0 - (scrollValue / 150.0))
                    }
                }
                
                // Enhanced Fixed Header
                fixedHeader
            }
            .navigationBarHidden(true)
            .onAppear {
                productService.fetchFeaturedProductsImmediate()
                productService.fetchRecommendedProducts()
            }
            .sheet(isPresented: $showingProductDetail) {
                if let product = selectedProduct {
                    ProductDetailView(product: product)
                        .environmentObject(wishlistService)
                }
            }
            .sheet(isPresented: $showingSearchResults) {
                NavigationView {
                    SearchView(productService: productService, searchText: $searchText)
                }
            }
        }
    }
    
    // MARK: - View Components
    
    private var backgroundView: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.Thrift.backgroundFallback,
                Color.white
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
        .edgesIgnoringSafeArea(.all)
    }
    
    private var mainContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Spacer for fixed header
            Color.clear
                .frame(height: 80)
            
            // Welcome Header
            welcomeHeader
                .padding(.horizontal)
                .opacity(1.0 - min(abs(scrollOffset) / CGFloat(100), 0.7))
            
            // Pull to refresh indicator
            if isRefreshing {
                refreshIndicator
            }
            
            // Quick Actions
            quickActions
                .padding(.horizontal)
            
            // Featured Section
            featuredSection
                .padding(.horizontal)
            
            // Categories
            categoriesSection
                .padding(.horizontal)
            
            // Recommended Products
            recommendedProductsSection
                .padding(.horizontal)
                .padding(.bottom, 40)
        }
    }
    
    private var fixedHeader: some View {
        VStack(spacing: 0) {
            modernSearchBar
                .padding(.horizontal)
                .padding(.vertical, 12)
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: animateHeader ? 0 : 20)
                )
                .shadow(
                    color: Color.black.opacity(animateHeader ? 0.1 : 0.05),
                    radius: animateHeader ? 8 : 4,
                    x: 0,
                    y: 2
                )
            
            Spacer()
        }
        .opacity(headerOpacity)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: animateHeader)
    }
    
    private var refreshIndicator: some View {
        HStack {
            Spacer()
            VStack(spacing: 8) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .Thrift.primaryFallback))
                    .scaleEffect(1.2)
                Text("Refreshing...")
                    .font(.system(size: 14))
                    .foregroundColor(.Thrift.primaryFallback)
            }
            .padding()
            Spacer()
        }
    }
    
    // Welcome Header
    private var welcomeHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Hello! 👋")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gray)
                    
                    Text("Find amazing thrift treasures")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.Thrift.textFallback)
                }
                
                Spacer()
                
                // Notification Bell
                Button(action: {
                    // Handle notifications
                }) {
                    ZStack {
                        Circle()
                            .fill(Color.white)
                            .frame(width: 44, height: 44)
                            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                        
                        Image(systemName: "bell")
                            .font(.system(size: 18))
                            .foregroundColor(.Thrift.textFallback)
                    }
                }
            }
        }
    }
    
    // Quick Actions
    private var quickActions: some View {
        HStack(spacing: 16) {
            QuickActionButton(
                icon: "plus.circle.fill",
                title: "Sell Item",
                color: .Thrift.primaryFallback
            ) {
                // Navigate to sell screen
            }
            
            QuickActionButton(
                icon: "heart.fill",
                title: "Wishlist",
                color: .Thrift.accentFallback
            ) {
                // Navigate to wishlist
            }
            
            QuickActionButton(
                icon: "leaf.fill",
                title: "Eco Impact",
                color: .Thrift.successFallback
            ) {
                // Show sustainability metrics
            }
        }
    }
    
    // Modern Search Bar
    private var modernSearchBar: some View {
        HStack(spacing: 12) {
            searchField
            
            if isSearchActive {
                Button("Cancel") {
                    searchText = ""
                    hideKeyboard()
                    
                    withAnimation(.spring()) {
                        isSearchActive = false
                        showingSearchResults = false
                    }
                }
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.Thrift.primaryFallback)
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
    }
    
    private var searchField: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.Thrift.primaryFallback)
                .font(.system(size: 18))
            
            TextField("Search for treasures...", text: $searchText)
                .foregroundColor(.Thrift.textFallback)
                .font(.system(size: 16))
                .onTapGesture {
                    withAnimation(.spring()) {
                        isSearchActive = true
                    }
                }
                .onSubmit {
                    if !searchText.isEmpty {
                        productService.searchProducts(query: searchText)
                        showingSearchResults = true
                    }
                }
                .submitLabel(.search)
            
            if !searchText.isEmpty {
                Button(action: {
                    searchText = ""
                    hideKeyboard()
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                        .font(.system(size: 16))
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
    }
    
    // Enhanced Featured Section
    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(
                title: "Featured Items",
                subtitle: "Handpicked for you",
                icon: "star.fill"
            )
            
            featuredContent
        }
    }
    
    private var featuredContent: some View {
        Group {
            if productService.isLoading {
                loadingView
            } else if productService.featuredProducts.isEmpty {
                emptyStateView(
                    icon: "star",
                    title: "No featured items",
                    subtitle: "Check back later for new arrivals"
                )
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(productService.featuredProducts) { product in
                            ProductCard(product: product, width: 180)
                                .onTapGesture {
                                    selectedProduct = product
                                    showingProductDetail = true
                                }
                        }
                    }
                    .padding(.horizontal, 4)
                }
            }
        }
    }
    
    // Enhanced Categories Section
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(
                title: "Categories",
                subtitle: "Browse by type",
                icon: "square.grid.2x2"
            ) {
                showingAllCategories = true
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(Product.Category.allCases.prefix(6), id: \.self) { category in
                        ModernCategoryCard(
                            category: category,
                            isSelected: selectedCategory == category
                        ) {
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                            
                            withAnimation(.spring()) {
                                if selectedCategory == category {
                                    selectedCategory = nil
                                } else {
                                    selectedCategory = category
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }
    
    // Enhanced Recommended Products Section
    private var recommendedProductsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(
                title: selectedCategory?.rawValue ?? "Recommended",
                subtitle: "Just for you",
                icon: "heart.fill"
            ) {
                if selectedCategory != nil {
                    withAnimation(.spring()) {
                        selectedCategory = nil
                    }
                }
            }
            
            recommendedContent
        }
    }
    
    private var recommendedContent: some View {
        Group {
            if productService.isLoading {
                loadingView
            } else if filteredProducts.isEmpty {
                emptyStateView(
                    icon: "magnifyingglass",
                    title: "No items found",
                    subtitle: selectedCategory != nil ? "Try a different category" : "Check back later"
                )
            } else {
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(filteredProducts.prefix(6)) { product in
                        ProductCard(product: product)
                            .onTapGesture {
                                selectedProduct = product
                                showingProductDetail = true
                            }
                    }
                }
            }
        }
    }
    
    // Helper Views
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .Thrift.primaryFallback))
                .scaleEffect(1.2)
            
            Text("Loading amazing items...")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.Thrift.primaryFallback)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
    
    private func emptyStateView(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(.Thrift.primaryFallback.opacity(0.6))
            
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.Thrift.textFallback)
            
            Text(subtitle)
                .font(.system(size: 14))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
        )
    }
    
    // Filter products based on category selection
    private var filteredProducts: [Product] {
        if let category = selectedCategory {
            return productService.recommendedProducts.filter { $0.category == category }
        } else {
            return productService.recommendedProducts
        }
    }
    
    private func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

// MARK: - Helper Components

struct SectionHeader: View {
    let title: String
    let subtitle: String
    let icon: String
    let action: (() -> Void)?
    
    init(title: String, subtitle: String, icon: String, action: (() -> Void)? = nil) {
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.action = action
    }
    
    var body: some View {
        HStack {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(.Thrift.primaryFallback)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.Thrift.textFallback)
                    
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            if let action = action {
                Button(action: action) {
                    Text("See all")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.Thrift.primaryFallback)
                }
            }
        }
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(.white)
                    .frame(width: 50, height: 50)
                    .background(
                        Circle()
                            .fill(color)
                            .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 4)
                    )
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.Thrift.textFallback)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct ModernCategoryCard: View {
    let category: Product.Category
    let isSelected: Bool
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.Thrift.primaryFallback : Color.Thrift.primaryFallback.opacity(0.1))
                        .frame(width: 60, height: 60)
                        .shadow(color: isSelected ? Color.Thrift.primaryFallback.opacity(0.3) : Color.clear, radius: 8, x: 0, y: 4)
                    
                    Image(systemName: categoryIcon(for: category))
                        .font(.system(size: 24))
                        .foregroundColor(isSelected ? .white : .Thrift.primaryFallback)
                }
                
                Text(category.rawValue)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(isSelected ? .Thrift.primaryFallback : .Thrift.textFallback)
                    .lineLimit(1)
            }
            .padding(.vertical, 16)
            .frame(width: 100)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Color.Thrift.primaryFallback.opacity(0.1) : Color.white)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    isPressed = true
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
    }
    
    private func categoryIcon(for category: Product.Category) -> String {
        switch category {
        case .clothing: return "tshirt.fill"
        case .traditionalAttire: return "theatermasks.fill"
        case .accessories: return "eyeglasses"
        case .homeGoods: return "house.fill"
        case .electronics: return "desktopcomputer"
        case .furniture: return "bed.double.fill"
        case .books: return "book.fill"
        case .beauty: return "sparkles"
        case .toys: return "gamecontroller.fill"
        case .sports: return "sportscourt.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}
