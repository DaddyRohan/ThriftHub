import Foundation
import Combine
import UIKit // Added for UIDevice

class AuthService: ObservableObject {
    @Published var currentUser: User?
    @Published var isAuthenticated: Bool = false
    @Published var errorMessage: String?
    
    // For Firebase calls
    private let firebaseService = FirebaseService.shared
    private var cancellables = Set<AnyCancellable>()
    
    // Flag to use mock data (set to true during Firebase setup)
    private let useMockData = true
    
    // Mock data for development
    private let mockUser = User(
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
        dateJoined: Date().addingTimeInterval(-15768000), // ~6 months ago
        isVerified: true
    )
    
    init() {
        // Try to restore session on init (will be implemented with Firebase Auth)
        checkAuthState()
    }
    
    func login(email: String, password: String) {
        if useMockData {
            // Use mock data for development
            mockLogin(email: email, password: password)
            return
        }
        
        // Use Firebase Auth
        firebaseService.signIn(email: email, password: password)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] user in
                    self?.currentUser = user
                    self?.isAuthenticated = true
                    self?.errorMessage = nil
                }
            )
            .store(in: &cancellables)
    }
    
    func register(username: String, email: String, password: String, phone: String? = nil) {
        if useMockData {
            // Use mock data for development
            mockRegister(username: username, email: email, password: password)
            return
        }
        
        // Use Firebase Auth
        firebaseService.signUp(email: email, password: password, name: username)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] user in
                    self?.currentUser = user
                    self?.isAuthenticated = true
                    self?.errorMessage = nil
                }
            )
            .store(in: &cancellables)
    }
    
    func logout() {
        if useMockData {
            // Just clear local state
            clearLocalState()
            return
        }
        
        // Use Firebase Auth
        firebaseService.signOut()
        clearLocalState()
    }
    
    func resetPassword(email: String) {
        if useMockData {
            // Mock success
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                self?.errorMessage = nil
                // Simulate success
            }
            return
        }
        
        // This would be implemented with Firebase Auth
        // For now, just simulate success
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.errorMessage = nil
        }
    }
    
    // MARK: - Private Methods
    
    private func checkAuthState() {
        if useMockData {
            // Use mock data during Firebase setup
            // In a real app, you'd check Firebase Auth state here
            return
        }
        
        // This would be implemented with Firebase Auth listener
        // For now, just use mock data
        if useMockData {
            self.currentUser = self.mockUser
            self.isAuthenticated = true
        }
    }
    
    private func clearLocalState() {
        // Clear local state
        currentUser = nil
        isAuthenticated = false
    }
    
    // MARK: - Mock Methods
    
    private func mockLogin(email: String, password: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            if email.lowercased() == "khadkarohan263@gmail.com" && password == "lol boss" {
                self?.currentUser = self?.mockUser
                self?.isAuthenticated = true
                self?.errorMessage = nil
            } else {
                self?.errorMessage = "Invalid email or password"
            }
        }
    }
    
    private func mockRegister(username: String, email: String, password: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.currentUser = self?.mockUser
            self?.isAuthenticated = true
            self?.errorMessage = nil
        }
    }
} 
