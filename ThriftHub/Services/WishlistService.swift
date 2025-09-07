import Foundation
import Combine

class WishlistService: ObservableObject {
    @Published var wishlistItems: [Product] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadWishlist()
    }
    
    func loadWishlist() {
        isLoading = true
        
        // In a real app, this would load from an API or local storage
        // For now, we'll simulate with a delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            
            // Load from UserDefaults for persistence between app launches
            if let savedData = UserDefaults.standard.data(forKey: "userWishlist") {
                let decoder = JSONDecoder()
                do {
                    let savedItems = try decoder.decode([Product].self, from: savedData)
                    self.wishlistItems = savedItems
                } catch {
                    self.errorMessage = "Failed to load wishlist: \(error.localizedDescription)"
                    print("Error loading wishlist: \(error)")
                }
            }
            
            self.isLoading = false
        }
    }
    
    func saveWishlist() {
        let encoder = JSONEncoder()
        do {
            let data = try encoder.encode(wishlistItems)
            UserDefaults.standard.set(data, forKey: "userWishlist")
        } catch {
            errorMessage = "Failed to save wishlist: \(error.localizedDescription)"
            print("Error saving wishlist: \(error)")
        }
    }
    
    func addToWishlist(_ product: Product) {
        // Check if product already exists in wishlist
        if !isInWishlist(product) {
            wishlistItems.append(product)
            saveWishlist()
        }
    }
    
    func removeFromWishlist(_ product: Product) {
        wishlistItems.removeAll { $0.id == product.id }
        saveWishlist()
    }
    
    func isInWishlist(_ product: Product) -> Bool {
        return wishlistItems.contains { $0.id == product.id }
    }
    
    func toggleWishlist(_ product: Product) -> Bool {
        if isInWishlist(product) {
            removeFromWishlist(product)
            return false
        } else {
            addToWishlist(product)
            return true
        }
    }
    
    func clearWishlist() {
        wishlistItems.removeAll()
        saveWishlist()
    }
} 
