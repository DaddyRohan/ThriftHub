import SwiftUI

struct WishlistView: View {
    @ObservedObject var wishlistService: WishlistService
    @State private var showingProductDetail = false
    @State private var selectedProduct: Product?
    @State private var showingClearConfirmation = false
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.Thrift.backgroundFallback.ignoresSafeArea()
                
                if wishlistService.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(1.5)
                } else if wishlistService.wishlistItems.isEmpty {
                    emptyWishlistView
                } else {
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            ForEach(wishlistService.wishlistItems) { product in
                                ProductCard(product: product)
                                    .onTapGesture {
                                        selectedProduct = product
                                        showingProductDetail = true
                                    }
                                    .contextMenu {
                                        Button(action: {
                                            wishlistService.removeFromWishlist(product)
                                        }) {
                                            Label("Remove from Wishlist", systemImage: "heart.slash")
                                        }
                                        
                                        Button(action: {
                                            selectedProduct = product
                                            showingProductDetail = true
                                        }) {
                                            Label("View Details", systemImage: "info.circle")
                                        }
                                    }
                            }
                        }
                        .padding()
                    }
                    .refreshable {
                        wishlistService.loadWishlist()
                    }
                }
            }
            .navigationTitle("Wishlist")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !wishlistService.wishlistItems.isEmpty {
                        Button(action: {
                            showingClearConfirmation = true
                        }) {
                            Text("Clear")
                                .foregroundColor(.Thrift.primaryFallback)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingProductDetail) {
                if let product = selectedProduct {
                    ProductDetailView(product: product)
                }
            }
            .alert("Clear Wishlist?", isPresented: $showingClearConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Clear", role: .destructive) {
                    withAnimation {
                        wishlistService.clearWishlist()
                    }
                }
            } message: {
                Text("Are you sure you want to remove all items from your wishlist?")
            }
            .onAppear {
                wishlistService.loadWishlist()
            }
        }
    }
    
    private var emptyWishlistView: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart.slash")
                .font(.system(size: 70))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("Your Wishlist is Empty")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Items you save will appear here")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: {
                // Navigate to home or explore
            }) {
                Text("Explore Products")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.Thrift.primaryFallback)
                    .cornerRadius(10)
            }
            .padding(.top, 10)
        }
        .padding()
    }
}

struct WishlistView_Previews: PreviewProvider {
    static var previews: some View {
        WishlistView(wishlistService: WishlistService())
    }
} 