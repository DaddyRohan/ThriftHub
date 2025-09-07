import SwiftUI

// Reference the ProductDetailView from the Products folder
// This ensures that we're using the right one for the sheet
struct HomeView: View {
    @ObservedObject var productService: ProductService
    @State private var searchText = ""
    @State private var selectedCategory: Product.Category?
    @State private var showingAllCategories = false
    @State private var showingProductDetail = false
    @State private var selectedProduct: Product?
    @State private var scrollOffset: CGFloat = 0
    @State private var isRefreshing = false
    
    // Animation properties
    @State private var animateHeader = false
    @State private var isSearchActive = false
    
    // Floating action button state
    @State private var showingAddProduct = false
    
    var body: some View {
        ZStack {
            NavigationStack {
                ZStack {
                    // Main content
                    ScrollView {
                        VStack(spacing: 24) {
                            // Categories section with liquid glass effect
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Categories")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .padding(.horizontal)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 15) {
                                        ForEach(Product.Category.allCases, id: \.self) { category in
                                            categoryButton(for: category)
                                        }
                                    }
                                    .padding(.horizontal)
                                    .padding(.bottom, 5)
                                }
                            }
                            .liquidBackground(cornerRadius: 20, isInteractive: true)
                            .padding(.horizontal)
                            
                            // Featured items with liquid glass cards
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Featured Items")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .padding(.horizontal)
                                
                                ForEach(productService.featuredProducts) { product in
                                    featuredProductCard(for: product)
                                        .onTapGesture {
                                            selectedProduct = product
                                            showingProductDetail = true
                                        }
                                }
                            }
                            .padding(.horizontal)
                            
                            // Recent listings
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Recent Listings")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .padding(.horizontal)
                                
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                                    ForEach(productService.recentProducts) { product in
                                        recentProductCard(for: product)
                                            .onTapGesture {
                                                selectedProduct = product
                                                showingProductDetail = true
                                            }
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                        .padding(.top, 16)
                        .padding(.bottom, 100)
                    }
                    
                    // Liquid Glass Search Bar that floats and blurs on scroll
                    VStack {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.secondary)
                                .padding(.leading, 8)
                            
                            TextField("Search for items...", text: $searchText)
                                .padding(10)
                            
                            if !searchText.isEmpty {
                                Button(action: {
                                    searchText = ""
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.secondary)
                                        .padding(.trailing, 8)
                                }
                            }
                        }
                        .liquidBackground(cornerRadius: 12)
                        .padding(.horizontal)
                        .frame(height: 50)
                    }
                    .padding(.top, 10)
                    .background(
                        Rectangle()
                            .fill(.ultraThinMaterial)
                            .opacity(scrollOffset > 20 ? 0.9 : 0)
                            .ignoresSafeArea()
                    )
                    .frame(maxHeight: 60)
                    .frame(maxWidth: .infinity)
                    .animation(.easeInOut(duration: 0.2), value: scrollOffset > 20)
                }
                .navigationTitle("ThriftHub")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            // Show notifications
                        }) {
                            ZStack {
                                Image(systemName: "bell")
                                    .symbolRenderingMode(.hierarchical)
                                    .font(.system(size: 16))
                                    .foregroundColor(.Thrift.textFallback)
                                
                                // Notification indicator
                                Circle()
                                    .fill(Color.Thrift.accentFallback)
                                    .frame(width: 8, height: 8)
                                    .offset(x: 6, y: -6)
                            }
                        }
                    }
                }
                .sheet(isPresented: $showingProductDetail) {
                    if let product = selectedProduct {
                        ProductDetailView(product: product)
                    }
                }
            }
            
            // Floating Action Button with Liquid Glass effect
            VStack {
                Spacer()
                
                HStack {
                    Spacer()
                    
                    LiquidGlassComponents.FloatingActionButton(
                        icon: "plus",
                        action: {
                            showingAddProduct = true
                        }
                    )
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .sheet(isPresented: $showingAddProduct) {
            // Add Product View would go here
            Text("Add New Listing")
                .font(.title2)
                .fontWeight(.bold)
                .padding()
        }
        .onAppear {
            // Initial load animation
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6).delay(0.1)) {
                animateHeader = true
            }
        }
    }
    
    // MARK: - Component Builders
    
    private func categoryButton(for category: Product.Category) -> some View {
        let isSelected = selectedCategory == category
        
        return Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedCategory = selectedCategory == category ? nil : category
            }
        }) {
            VStack {
                ZStack {
                    Circle()
                        .fill(categoryColor(for: category).opacity(0.15))
                        .frame(width: 65, height: 65)
                    
                    Image(systemName: categoryIcon(for: category))
                        .font(.system(size: 26))
                        .foregroundColor(categoryColor(for: category))
                }
                .overlay(
                    Circle()
                        .stroke(categoryColor(for: category).opacity(isSelected ? 0.7 : 0), lineWidth: 2)
                )
                
                Text(category.rawValue)
                    .font(.caption)
                    .fontWeight(isSelected ? .medium : .regular)
                    .foregroundColor(isSelected ? categoryColor(for: category) : .primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(width: 75)
            .scaleEffect(isSelected ? 1.05 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func featuredProductCard(for product: Product) -> some View {
        LiquidGlassComponents.LiquidCard(
            title: product.name,
            subtitle: "NPR \(product.price)",
            icon: "leaf.circle",
            action: {
                selectedProduct = product
                showingProductDetail = true
            }
        )
    }
    
    private func recentProductCard(for product: Product) -> some View {
        VStack(alignment: .leading) {
            ZStack(alignment: .topTrailing) {
                Rectangle()
                    .fill(Color.gray.opacity(0.2))
                    .aspectRatio(1, contentMode: .fit)
                    .cornerRadius(12)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.system(size: 30))
                            .foregroundColor(.gray)
                    )
                
                // Sustainability score badge
                ZStack {
                    Circle()
                        .fill(.ultraThinMaterial)
                        .frame(width: 36, height: 36)
                    
                    Text("\(Int(product.sustainabilityScore))")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.Thrift.successFallback)
                }
                .padding(8)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Text("NPR \(product.price)")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.Thrift.primaryFallback)
            }
            .padding(.horizontal, 4)
            .padding(.top, 6)
        }
        .liquidBackground(cornerRadius: 14)
    }
    
    // MARK: - Helper Methods
    
    private func categoryColor(for category: Product.Category) -> Color {
        switch category {
        case .clothing:
            return .Thrift.clothingColor
        case .electronics:
            return .Thrift.electronicsColor
        case .homeGoods:
            return .Thrift.homeColor
        case .books:
            return .Thrift.booksColor
        case .accessories:
            return .Thrift.accentFallback
        case .furniture:
            return .Thrift.tertiaryFallback
        case .beautyProducts:
            return .Thrift.beautyColor
        case .sportsEquipment:
            return .Thrift.sportsColor
        case .toys:
            return .Thrift.secondaryFallback
        case .other:
            return .Thrift.disabledFallback
        }
    }
    
    private func categoryIcon(for category: Product.Category) -> String {
        switch category {
        case .clothing:
            return "tshirt"
        case .electronics:
            return "desktopcomputer"
        case .homeGoods:
            return "house"
        case .books:
            return "book"
        case .accessories:
            return "handbag"
        case .furniture:
            return "chair"
        case .beautyProducts:
            return "sparkles"
        case .sportsEquipment:
            return "sportscourt"
        case .toys:
            return "gamecontroller"
        case .other:
            return "ellipsis.circle"
        }
    }
} 