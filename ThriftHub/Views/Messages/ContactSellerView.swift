import SwiftUI

struct ExtendedContactView: View {
    let product: Product
    @StateObject private var messageService = MessageService()
    @Environment(\.presentationMode) var presentationMode
    @State private var messageText = ""
    @State private var isSending = false
    @State private var showingChat = false
    @State private var conversationStarted = false
    @State private var errorMessage: String?
    
    // Mock current user (in a real app, this would come from AuthService)
    private let currentUser = User(
        id: "ROHAN263",
        username: "Rohan_thrifter",
        email: "user@example.com",
        phone: "+977 986-0401478",
        profileImageURL: "https://example.com/profile.jpg",
        address: User.Address(
            street: "Durbar Marg",
            city: "Kathmandu",
            province: "Bagmati",
            postalCode: "44600"
        ),
        rating: 4.5,
        reviewCount: 12,
        dateJoined: Date().addingTimeInterval(-15768000),
        isVerified: true
    )
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Product and seller info
                HStack(spacing: 16) {
                    // Product image
                    AsyncImage(url: URL(string: product.images.first ?? "")) { phase in
                        switch phase {
                        case .empty:
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 60, height: 60)
                                .cornerRadius(8)
                        case .success(let image):
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 60, height: 60)
                                .cornerRadius(8)
                        case .failure:
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 60, height: 60)
                                .cornerRadius(8)
                                .overlay(
                                    Image(systemName: "photo")
                                        .foregroundColor(.gray)
                                )
                        @unknown default:
                            Rectangle()
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 60, height: 60)
                                .cornerRadius(8)
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(product.name)
                            .font(.system(size: 16, weight: .semibold))
                        
                        Text("रू\(Int(product.price))")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.Thrift.primaryFallback)
                        
                        HStack {
                            Text("Seller:")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                            
                            Text(product.seller.username)
                                .font(.system(size: 14, weight: .medium))
                            
                            if product.seller.isVerified {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.blue)
                                    .font(.system(size: 12))
                            }
                        }
                    }
                    
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 16)
                
                Divider()
                    .padding(.horizontal)
                
                // Message input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Message")
                        .font(.system(size: 16, weight: .semibold))
                        .padding(.horizontal)
                    
                    TextEditor(text: $messageText)
                        .frame(minHeight: 100)
                        .padding(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                        .padding(.horizontal)
                        .overlay(
                            Group {
                                if messageText.isEmpty {
                                    Text("Ask about availability, details, or arrange meetup...")
                                        .foregroundColor(.gray.opacity(0.8))
                                        .padding(.horizontal, 24)
                                        .padding(.top, 16)
                                        .allowsHitTesting(false)
                                }
                            }
                        )
                }
                
                // Quick messages
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        quickMessage("Is this still available?")
                        quickMessage("Can you deliver to my location?")
                        quickMessage("Would you accept रू\(Int(product.price * 0.9))?")
                        quickMessage("Can I see more photos?")
                    }
                    .padding(.horizontal)
                }
                
                Spacer()
                
                // Send button
                Button {
                    startConversation()
                } label: {
                    Text("Send Message")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 
                                     Color.gray : Color.Thrift.primaryFallback)
                        )
                        .padding(.horizontal)
                }
                .disabled(messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending)
                .padding(.bottom, 30)
            }
            .navigationTitle("Contact Seller")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(trailing: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            })
            .overlay {
                if isSending {
                    Color.black.opacity(0.4)
                        .edgesIgnoringSafeArea(.all)
                        .overlay(
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .scaleEffect(1.5)
                        )
                }
            }
            .sheet(isPresented: $showingChat) {
                if conversationStarted {
                    ChatView(
                        messageService: messageService,
                        conversationId: "conv1", // In a real app, this would be the conversation ID returned from the API
                        otherUser: product.seller,
                        currentUser: currentUser
                    )
                }
            }
            .alert(item: Binding<AlertItem?>(
                get: { errorMessage != nil ? AlertItem(message: errorMessage ?? "") : nil },
                set: { _ in errorMessage = nil }
            )) { alertItem in
                Alert(
                    title: Text("Error"),
                    message: Text(alertItem.message),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }
    
    private func quickMessage(_ text: String) -> some View {
        Button {
            messageText = text
        } label: {
            Text(text)
                .font(.system(size: 14))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.gray.opacity(0.1))
                )
        }
        .foregroundColor(.Thrift.primaryFallback)
    }
    
    private func startConversation() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        isSending = true
        
        // Use the correct method from MessageService
        messageService.startConversation(
            with: product.seller.id,
            about: product.id,
            initialMessage: messageText,
            from: currentUser.id
        )
        
        // Simulate a delay for the conversation to start
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isSending = false
            conversationStarted = true
            
            // Show the chat view after a small delay to allow for smooth transition
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                showingChat = true
            }
        }
    }
}

// Helper for displaying alerts
struct AlertItem: Identifiable {
    let id = UUID()
    let message: String
}

struct ExtendedContactView_Previews: PreviewProvider {
    static var previews: some View {
        let mockProduct = Product(
            id: "prod1",
            name: "Vintage Nepali Kurta",
            description: "Beautiful hand-embroidered traditional Nepali kurta",
            price: 1200.0,
            originalPrice: 3500.0,
            category: .traditionalAttire,
            condition: .good,
            images: ["https://example.com/kurta1.jpg"],
            seller: User(
                id: "seller456",
                username: "vintage_nepal",
                email: "seller@example.com",
                phone: "+977 981-9876543",
                profileImageURL: "https://example.com/seller.jpg",
                address: User.Address(
                    street: "Thamel",
                    city: "Kathmandu",
                    province: "Bagmati",
                    postalCode: "44600"
                ),
                rating: 4.8,
                reviewCount: 47,
                dateJoined: Date().addingTimeInterval(-31536000),
                isVerified: true
            ),
            location: "Kathmandu",
            datePosted: Date().addingTimeInterval(-604800),
            isSold: false,
            sustainabilityScore: 18,
            isAuthenticated: true,
            isPromoted: true,
            isFromVerifiedSeller: true
        )
        
        ExtendedContactView(product: mockProduct)
    }
} 
