import SwiftUI

struct ProfileView: View {
    @ObservedObject var authService: AuthService
    @StateObject private var orderService = OrderService()
    @State private var showingSettings = false
    @State private var showingListings = false
    @State private var showingPurchases = false
    @State private var showingSales = false
    @State private var showingFavorites = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Profile Header
                    profileHeader
                    
                    Divider()
                        .padding(.horizontal)
                    
                    // Stats
                    statsSection
                    
                    Divider()
                        .padding(.horizontal)
                    
                    // Menu Options
                    menuOptions
                    
                    Divider()
                        .padding(.horizontal)
                    
                    // Logout Button
                    Button {
                        authService.logout()
                    } label: {
                        Text("Log Out")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                            .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("My Profile")
            .background(Color.Thrift.backgroundFallback.edgesIgnoringSafeArea(.all))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .foregroundColor(.primary)
                    }
                }
            }
            .sheet(isPresented: $showingPurchases) {
                OrdersView(orderService: orderService, authService: authService)
            }
        }
    }
    
    private var profileHeader: some View {
        HStack(spacing: 20) {
            // Profile Image
            if let imageURL = authService.currentUser?.profileImageURL, !imageURL.isEmpty {
                AsyncImage(url: URL(string: imageURL)) { phase in
                    switch phase {
                    case .empty, .failure:
                        Circle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 80, height: 80)
                            .overlay(
                                Text(String(authService.currentUser?.username.prefix(1).uppercased() ?? "U"))
                                    .foregroundColor(.gray)
                                    .font(.system(size: 32, weight: .medium))
                            )
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 80, height: 80)
                            .clipShape(Circle())
                    @unknown default:
                        EmptyView()
                    }
                }
            } else {
                Circle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Text(String(authService.currentUser?.username.prefix(1).uppercased() ?? "U"))
                            .foregroundColor(.gray)
                            .font(.system(size: 32, weight: .medium))
                    )
            }
            
            // User info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(authService.currentUser?.username ?? "User")
                        .font(.system(size: 20, weight: .bold))
                    
                    if authService.currentUser?.isVerified == true {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundColor(.blue)
                            .font(.system(size: 14))
                    }
                }
                
                Text(authService.currentUser?.email ?? "user@example.com")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                // Rating
                HStack {
                    ForEach(0..<5) { index in
                        Image(systemName: index < Int(authService.currentUser?.rating ?? 0) ? "star.fill" : "star")
                            .font(.system(size: 12))
                            .foregroundColor(.yellow)
                    }
                    
                    Text("(\(authService.currentUser?.reviewCount ?? 0))")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                Text("Member since \(formatDate(authService.currentUser?.dateJoined ?? Date()))")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding(.horizontal)
    }
    
    private var statsSection: some View {
        HStack {
            Spacer()
            
            statItem(count: 12, label: "Listings")
                .onTapGesture {
                    showingListings = true
                }
            
            Spacer()
            
            statItem(count: 8, label: "Purchases")
                .onTapGesture {
                    showingPurchases = true
                }
            
            Spacer()
            
            statItem(count: 5, label: "Sales")
                .onTapGesture {
                    showingSales = true
                }
            
            Spacer()
            
            statItem(count: 15, label: "Favorites")
                .onTapGesture {
                    showingFavorites = true
                }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
    
    private var menuOptions: some View {
        VStack(spacing: 0) {
            menuItem(icon: "tag", title: "My Listings", subtitle: "Manage your products") {
                showingListings = true
            }
            
            menuItem(icon: "bag", title: "Purchases & Orders", subtitle: "View your order history") {
                if let user = authService.currentUser {
                    // Fetch the latest data when showing the orders view
                    orderService.fetchCurrentOrders(for: user.id)
                    orderService.fetchPastOrders(for: user.id)
                }
                showingPurchases = true
            }
            
            menuItem(icon: "creditcard", title: "Payment Methods", subtitle: "Manage your payment options") {
                // Action
            }
            
            menuItem(icon: "mappin.and.ellipse", title: "Saved Addresses", subtitle: "Manage your delivery addresses") {
                // Action
            }
            
            menuItem(icon: "heart", title: "Favorites", subtitle: "Items you've saved") {
                showingFavorites = true
            }
            
            menuItem(icon: "bell", title: "Notifications", subtitle: "Manage your alerts and notifications") {
                // Action
            }
            
            menuItem(icon: "shield", title: "Privacy & Security", subtitle: "Manage your account security") {
                // Action
            }
            
            menuItem(icon: "questionmark.circle", title: "Help & Support", subtitle: "Get assistance") {
                // Action
            }
        }
        .background(Color.white)
        .cornerRadius(12)
        .padding(.horizontal)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private func menuItem(icon: String, title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 15) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundColor(.Thrift.primaryFallback)
                    .frame(width: 24, height: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            .padding()
        }
        .background(Color.white)
        
        return Divider()
            .padding(.leading, 60)
    }
    
    private func statItem(count: Int, label: String) -> some View {
        VStack(spacing: 4) {
            Text("\(count)")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.Thrift.primaryFallback)
            
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.gray)
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: date)
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        ProfileView(authService: AuthService())
    }
} 
