import SwiftUI

struct SearchView: View {
    @ObservedObject var productService: ProductService
    @Binding var searchText: String
    @State private var selectedCategory: Product.Category?
    @State private var selectedCondition: Product.Condition?
    @State private var maxPrice: Double = 50000
    @State private var minPrice: Double = 0
    @State private var showingFilters = false
    @State private var showingProductDetail = false
    @State private var selectedProduct: Product?
    @State private var sortOption: SortOption = .newest
    @State private var showRecentSearches = false
    
    // Common search suggestions
    private let searchSuggestions = [
        "Festival clothing", 
        "Electronics", 
        "Traditional", 
        "Home decor", 
        "Vintage"
    ]
    
    // Sort options
    enum SortOption: String, CaseIterable, Identifiable {
        case newest = "Newest"
        case priceHighToLow = "Price High to Low"
        case priceLowToHigh = "Price Low to High"
        
        var id: String { self.rawValue }
    }
    
    private var filteredResults: [Product] {
        var results = productService.searchResults
        
        // Apply category filter if selected
        if let category = selectedCategory {
            results = results.filter { $0.category == category }
        }
        
        // Apply condition filter if selected
        if let condition = selectedCondition {
            results = results.filter { $0.condition == condition }
        }
        
        // Apply price range filter
        results = results.filter { $0.price >= minPrice && $0.price <= maxPrice }
        
        // Apply sorting
        switch sortOption {
        case .newest:
            results.sort { $0.datePosted > $1.datePosted }
        case .priceHighToLow:
            results.sort { $0.price > $1.price }
        case .priceLowToHigh:
            results.sort { $0.price < $1.price }
        }
        
        return results
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Enhanced search field
            searchField
            
            // Recent searches and suggestions
            if searchText.isEmpty {
                recentSearchesAndSuggestionsView
                    .padding(.top, 10)
            } else {
                // Filter and sort bar
                filterSortBar
                
                // Filter options (collapsible)
                if showingFilters {
                    filtersView
                }
                
                // Results count
                HStack {
                    Text("\(filteredResults.count) item\(filteredResults.count == 1 ? "" : "s") found")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
                
                // Search results
                if productService.isLoading {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(1.5)
                    Spacer()
                } else if filteredResults.isEmpty {
                    emptyResultsView
                } else {
                    resultsGrid
                }
            }
        }
        .navigationTitle("Search")
        .navigationBarItems(trailing: clearButton)
        .sheet(isPresented: $showingProductDetail) {
            if let product = selectedProduct {
                ProductDetailView(product: product)
            }
        }
        .onChange(of: searchText) { newValue in
            if !newValue.isEmpty {
                showRecentSearches = false
                productService.searchProducts(query: newValue)
            } else {
                showRecentSearches = true
            }
        }
        .onAppear {
            // If there's a search text on appear, perform the search
            if !searchText.isEmpty {
                productService.searchProducts(query: searchText)
            } else {
                showRecentSearches = true
            }
        }
    }
    
    // Enhanced search field
    private var searchField: some View {
        HStack {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                    .padding(.leading, 8)
                
                TextField("Search for items...", text: $searchText)
                    .foregroundColor(.primary)
                    .padding(.vertical, 10)
                    .submitLabel(.search)
                    .onSubmit {
                        if !searchText.isEmpty {
                            productService.searchProducts(query: searchText)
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
        }
        .padding()
        .background(Color.Thrift.backgroundFallback)
    }
    
    // Recent searches and suggestions
    private var recentSearchesAndSuggestionsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Recent searches
            if !productService.recentSearches.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Recent Searches")
                            .font(.system(size: 16, weight: .semibold))
                        
                        Spacer()
                        
                        Button(action: {
                            productService.clearRecentSearches()
                        }) {
                            Text("Clear")
                                .font(.system(size: 14))
                                .foregroundColor(.Thrift.primaryFallback)
                        }
                    }
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(productService.recentSearches, id: \.self) { search in
                                Button(action: {
                                    searchText = search
                                    productService.searchProducts(query: search)
                                }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "clock.arrow.circlepath")
                                            .font(.system(size: 12))
                                        
                                        Text(search)
                                            .font(.system(size: 14))
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                                }
                                .foregroundColor(.primary)
                            }
                        }
                    }
                }
                
                Divider()
            }
            
            // Search suggestions
            VStack(alignment: .leading, spacing: 10) {
                Text("Popular Searches")
                    .font(.system(size: 16, weight: .semibold))
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(searchSuggestions, id: \.self) { suggestion in
                            Button(action: {
                                searchText = suggestion
                                productService.searchProducts(query: suggestion)
                            }) {
                                HStack(spacing: 6) {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 12))
                                    
                                    Text(suggestion)
                                        .font(.system(size: 14))
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                            }
                            .foregroundColor(.primary)
                        }
                    }
                }
            }
            
            // Browse by category
            VStack(alignment: .leading, spacing: 10) {
                Text("Browse By Category")
                    .font(.system(size: 16, weight: .semibold))
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(Product.Category.allCases.prefix(8), id: \.self) { category in
                            VStack(spacing: 8) {
                                ZStack {
                                    Circle()
                                        .fill(Color.Thrift.primaryFallback.opacity(0.1))
                                        .frame(width: 60, height: 60)
                                    
                                    Image(systemName: categoryIcon(for: category))
                                        .font(.system(size: 24))
                                        .foregroundColor(.Thrift.primaryFallback)
                                }
                                
                                Text(category.rawValue)
                                    .font(.system(size: 12))
                                    .foregroundColor(.primary)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                                    .frame(width: 80)
                            }
                            .onTapGesture {
                                searchText = category.rawValue
                                productService.searchProducts(query: category.rawValue)
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.bottom, 10)
                }
            }
            
            Spacer()
        }
        .padding(.horizontal)
    }
    
    // Filter and sort bar
    private var filterSortBar: some View {
        HStack(spacing: 20) {
            // Filter button
            Button {
                withAnimation {
                    showingFilters.toggle()
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                    Text("Filter")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(hasActiveFilters ? .Thrift.primaryFallback : .gray)
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(hasActiveFilters ? Color.Thrift.primaryFallback : Color.gray.opacity(0.5), lineWidth: 1)
                )
            }
            
            Spacer()
            
            // Sort menu
            Menu {
                ForEach(SortOption.allCases) { option in
                    Button {
                        sortOption = option
                    } label: {
                        HStack {
                            Text(option.rawValue)
                            if sortOption == option {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text("Sort: \(sortOption.rawValue)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(Color.Thrift.surfaceFallback)
    }
    
    // Clear button for search
    private var clearButton: some View {
        Button(action: {
            searchText = ""
        }) {
            Text("Clear")
                .foregroundColor(.Thrift.primaryFallback)
        }
        .opacity(searchText.isEmpty ? 0 : 1)
    }
    
    // Collapsible filters view
    private var filtersView: some View {
        VStack(spacing: 16) {
            // Categories filter
            categoryFilter
            
            Divider()
            
            // Condition filter
            conditionFilter
            
            Divider()
            
            // Price range filter
            priceRangeFilter
            
            // Apply/Clear buttons
            HStack(spacing: 16) {
                Button {
                    resetFilters()
                } label: {
                    Text("Clear Filters")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                        )
                }
                
                Button {
                    withAnimation {
                        showingFilters = false
                    }
                } label: {
                    Text("Apply")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.Thrift.primaryFallback)
                        )
                }
            }
            .padding(.top, 8)
        }
        .padding()
        .background(Color.Thrift.surfaceFallback)
        .transition(.move(edge: .top))
    }
    
    private var categoryFilter: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Category")
                .font(.system(size: 16, weight: .semibold))
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Product.Category.allCases, id: \.self) { category in
                        Button {
                            if selectedCategory == category {
                                selectedCategory = nil
                            } else {
                                selectedCategory = category
                            }
                        } label: {
                            Text(category.rawValue)
                                .font(.system(size: 12))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(selectedCategory == category ? 
                                             Color.Thrift.primaryFallback.opacity(0.2) : 
                                             Color.gray.opacity(0.1))
                                )
                                .foregroundColor(selectedCategory == category ? 
                                                .Thrift.primaryFallback : .gray)
                        }
                    }
                }
            }
        }
    }
    
    private var conditionFilter: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Condition")
                .font(.system(size: 16, weight: .semibold))
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Product.Condition.allCases, id: \.self) { condition in
                        Button {
                            if selectedCondition == condition {
                                selectedCondition = nil
                            } else {
                                selectedCondition = condition
                            }
                        } label: {
                            Text(condition.rawValue)
                                .font(.system(size: 12))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(selectedCondition == condition ? 
                                             Color.Thrift.primaryFallback.opacity(0.2) : 
                                             Color.gray.opacity(0.1))
                                )
                                .foregroundColor(selectedCondition == condition ? 
                                                .Thrift.primaryFallback : .gray)
                        }
                    }
                }
            }
        }
    }
    
    private var priceRangeFilter: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Price Range")
                    .font(.system(size: 16, weight: .semibold))
                
                Spacer()
                
                Text("रू\(Int(minPrice)) - रू\(Int(maxPrice))")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            
            VStack(spacing: 4) {
                Slider(value: $minPrice, in: 0...maxPrice)
                    .accentColor(.Thrift.primaryFallback)
                
                Slider(value: $maxPrice, in: minPrice...50000)
                    .accentColor(.Thrift.primaryFallback)
            }
        }
    }
    
    private var resultsGrid: some View {
        ScrollView {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(filteredResults) { product in
                    ProductCard(product: product)
                        .onTapGesture {
                            selectedProduct = product
                            showingProductDetail = true
                        }
                }
            }
            .padding()
        }
    }
    
    private var emptyResultsView: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("No Results Found")
                .font(.system(size: 18, weight: .semibold))
            
            Text("Try adjusting your search or filters to find what you're looking for.")
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func resetFilters() {
        selectedCategory = nil
        selectedCondition = nil
        minPrice = 0
        maxPrice = 50000
    }
    
    private var hasActiveFilters: Bool {
        selectedCategory != nil ||
        selectedCondition != nil ||
        minPrice > 0 ||
        maxPrice < 50000
    }
    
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

struct SearchView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            SearchView(
                productService: {
                    let service = ProductService()
                    // Create some sample products for preview
                    service.searchProducts(query: "kurta")
                    return service
                }(),
                searchText: .constant("kurta")
            )
        }
    }
} 
