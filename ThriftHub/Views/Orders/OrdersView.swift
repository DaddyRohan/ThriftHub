import SwiftUI

struct OrdersView: View {
    @ObservedObject var orderService: OrderService
    @ObservedObject var authService: AuthService
    @State private var selectedTab = 0
    @State private var showingOrderDetails = false
    @State private var selectedOrder: Order?
    
    var body: some View {
        NavigationView {
            VStack {
                // Custom segmented control for Current/Past orders
                HStack {
                    ForEach(0..<2) { index in
                        Button(action: {
                            withAnimation {
                                self.selectedTab = index
                            }
                        }) {
                            Text(index == 0 ? "Current Orders" : "Past Orders")
                                .font(.system(size: 14, weight: selectedTab == index ? .semibold : .regular))
                                .foregroundColor(selectedTab == index ? .white : .Thrift.primaryFallback)
                                .padding(.vertical, 10)
                                .padding(.horizontal, 16)
                                .background(
                                    Capsule()
                                        .fill(selectedTab == index ? Color.Thrift.primaryFallback : Color.clear)
                                )
                        }
                    }
                }
                .padding(4)
                .background(
                    Capsule()
                        .fill(Color.Thrift.primaryFallback.opacity(0.1))
                )
                .padding(.horizontal)
                .padding(.top, 10)
                
                // TabView for Current/Past orders
                TabView(selection: $selectedTab) {
                    // Current Orders Tab
                    ordersListView(orders: orderService.currentOrders, emptyMessage: "No current orders")
                        .tag(0)
                    
                    // Past Orders Tab
                    ordersListView(orders: orderService.pastOrders, emptyMessage: "No past orders")
                        .tag(1)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.default, value: selectedTab)
            }
            .navigationTitle("My Orders")
            .background(Color.Thrift.backgroundFallback.ignoresSafeArea())
            .onAppear {
                if let user = authService.currentUser {
                    orderService.fetchCurrentOrders(for: user.id)
                    orderService.fetchPastOrders(for: user.id)
                }
            }
            .sheet(isPresented: $showingOrderDetails) {
                if let order = selectedOrder {
                    OrderDetailView(order: order, orderService: orderService)
                }
            }
        }
    }
    
    private func ordersListView(orders: [Order], emptyMessage: String) -> some View {
        Group {
            if orderService.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                    .scaleEffect(1.5)
                    .frame(maxHeight: .infinity)
            } else if orders.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "shippingbox")
                        .font(.system(size: 60))
                        .foregroundColor(.gray.opacity(0.5))
                    
                    Text(emptyMessage)
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                }
                .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(orders) { order in
                            OrderCard(order: order)
                                .onTapGesture {
                                    selectedOrder = order
                                    showingOrderDetails = true
                                }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .padding(.bottom, 20)
                }
            }
        }
    }
}

struct OrderCard: View {
    let order: Order
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Product image and basic info
            HStack(spacing: 15) {
                // Product image
                AsyncImage(url: URL(string: order.product.images.first ?? "")) { phase in
                    switch phase {
                    case .empty:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 80, height: 80)
                            .cornerRadius(8)
                            .shimmer()
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 80, height: 80)
                            .cornerRadius(8)
                    case .failure:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 80, height: 80)
                            .cornerRadius(8)
                            .overlay(
                                Image(systemName: "photo")
                                    .foregroundColor(.gray)
                            )
                    @unknown default:
                        Rectangle()
                            .fill(Color.gray.opacity(0.2))
                            .frame(width: 80, height: 80)
                            .cornerRadius(8)
                    }
                }
                
                // Order info
                VStack(alignment: .leading, spacing: 4) {
                    Text(order.product.name)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.Thrift.textFallback)
                    
                    HStack {
                        Text("Order #: \(String(order.id.suffix(8)))")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        Text(formatDate(order.dateOrdered))
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                    
                    HStack {
                        Text("रू\(Int(order.totalAmount))")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.Thrift.primaryFallback)
                        
                        Spacer()
                        
                        StatusBadge(status: order.status)
                    }
                }
            }
            
            Divider()
            
            // Tracking info if available
            if let trackingNumber = order.trackingNumber, order.status != .pending {
                HStack {
                    Image(systemName: "shippingbox")
                        .font(.system(size: 14))
                        .foregroundColor(.Thrift.secondaryFallback)
                    
                    Text("Tracking #: \(trackingNumber)")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
                .padding(.top, 4)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d, yyyy"
        return formatter.string(from: date)
    }
}

struct StatusBadge: View {
    let status: Order.OrderStatus
    
    var body: some View {
        Text(status.rawValue)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(statusColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(statusColor.opacity(0.15))
            )
    }
    
    private var statusColor: Color {
        switch status {
        case .pending:
            return .orange
        case .processing:
            return .blue
        case .shipped:
            return .purple
        case .delivered:
            return .green
        case .cancelled:
            return .red
        case .returned:
            return .gray
        }
    }
}

struct OrdersView_Previews: PreviewProvider {
    static var previews: some View {
        let authService = AuthService()
        let orderService = OrderService()
        OrdersView(orderService: orderService, authService: authService)
    }
} 