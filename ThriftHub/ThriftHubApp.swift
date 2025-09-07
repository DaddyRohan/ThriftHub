//
//  ThriftHubApp.swift
//  ThriftHub
//
//  Created by Rohan Khadka    on 17/06/2025.
//

import SwiftUI
// Add Firebase import
// Note: This is a placeholder. You'll need to add the Firebase SDK via Swift Package Manager
// and uncomment this line after adding the Firebase SDK
// import Firebase

@main
struct ThriftHubApp: App {
    @StateObject private var authService = AuthService()
    @StateObject private var wishlistService = WishlistService()
    @AppStorage("isOnboardingCompleted") private var isOnboardingCompleted: Bool = false
    @State private var isAppLoaded = false
    @State private var showSplash = true
    
    // Add app delegate for Firebase initialization
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                // Splash screen - always on top and shown first
                if showSplash {
                    SplashView()
                        .zIndex(100) // Ensure it's always on top
                        .transition(.opacity.animation(.easeOut(duration: 0.6)))
                        .onAppear {
                            // Remove splash after animation completes
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                                withAnimation(.easeOut(duration: 0.6)) {
                                    showSplash = false
                                }
                            }
                        }
                } else {
                    // Main content - only shown after splash completes
                    if !isOnboardingCompleted {
                        OnboardingView(isOnboardingCompleted: $isOnboardingCompleted)
                            .transition(.opacity.animation(.easeIn(duration: 0.5)))
                    } else if authService.isAuthenticated {
                        MainTabView(authService: authService)
                            .transition(.opacity.animation(.easeIn(duration: 0.5)))
                            .environmentObject(wishlistService)
                    } else {
                        LoginView(authService: authService)
                            .transition(.opacity.animation(.easeIn(duration: 0.5)))
                    }
                }
            }
            .onChange(of: isOnboardingCompleted) { completed in
                if completed {
                    // Simulate loading user preferences
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        isAppLoaded = true
                    }
                }
            }
            .environmentObject(wishlistService)
        }
    }
}

// App Delegate for Firebase initialization
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // Configure Firebase
        // Note: This is a placeholder. You'll need to add the Firebase SDK via Swift Package Manager
        // and uncomment this line after adding the Firebase SDK
        // FirebaseApp.configure()
        
        return true
    }
}

// Splash screen view with enhanced 3D animations
struct SplashView: View {
    @State private var animateIcon = false
    @State private var animateText = false
    @State private var animateBackground = false
    @State private var rotateIcon = false
    @State private var scaleEffect = false
    @State private var perspective = false
    
    var body: some View {
        ZStack {
            // Background gradient animation with radial effect
            RadialGradient(
                gradient: Gradient(colors: [
                    Color.Thrift.primaryFallback,
                    Color.Thrift.primaryFallback.opacity(0.6),
                    Color.Thrift.secondaryFallback.opacity(0.3)
                ]),
                center: animateBackground ? .bottomLeading : .topTrailing,
                startRadius: animateBackground ? 100 : 200,
                endRadius: 600
            )
            .edgesIgnoringSafeArea(.all)
            .opacity(animateBackground ? 1 : 0.5)
            .blur(radius: animateBackground ? 0 : 10)
            .animation(.easeInOut(duration: 2.0), value: animateBackground)
            
            // Animated particles (small circles)
            ZStack {
                ForEach(0..<12, id: \.self) { index in
                    Circle()
                        .fill(Color.white.opacity(0.4))
                        .frame(width: CGFloat.random(in: 4...8), height: CGFloat.random(in: 4...8))
                        .offset(
                            x: animateBackground ? CGFloat.random(in: -150...150) : 0,
                            y: animateBackground ? CGFloat.random(in: -200...200) : 0
                        )
                        .opacity(animateBackground ? Double.random(in: 0.3...0.7) : 0)
                        .animation(
                            Animation.spring(response: 1.0, dampingFraction: 0.7, blendDuration: 1.0)
                                .delay(0.1 * Double(index))
                                .repeatForever(autoreverses: true),
                            value: animateBackground
                        )
                }
            }
            
            VStack(spacing: 30) {
                // 3D rotating app icon
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(Color.Thrift.primaryFallback.opacity(0.3))
                        .frame(width: 160, height: 160)
                        .blur(radius: 20)
                        .opacity(animateIcon ? 1 : 0)
                        .scaleEffect(animateIcon ? 1.2 : 0.8)
                    
                    // Main circle container with 3D effect
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.Thrift.primaryFallback.opacity(0.9),
                                    Color.Thrift.primaryFallback.opacity(0.7)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 130, height: 130)
                        .shadow(color: Color.black.opacity(0.2), radius: 15, x: 5, y: 5)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.6), lineWidth: 2)
                                .blur(radius: 1)
                        )
                        .rotation3DEffect(
                            .degrees(rotateIcon ? 360 : 0),
                            axis: (x: rotateIcon ? 0 : 0.3, y: rotateIcon ? 1 : 0.2, z: 0),
                            anchor: .center,
                            perspective: rotateIcon ? 0.3 : 1
                        )
                        .scaleEffect(scaleEffect ? 1.0 : 0.3)
                    
                    // Icon
                    Image(systemName: "leaf.circle.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 70, height: 70)
                        .foregroundColor(.white)
                        .shadow(color: Color.white.opacity(0.5), radius: 10, x: 0, y: 0)
                        .rotation3DEffect(
                            .degrees(rotateIcon ? 0 : -30),
                            axis: (x: 0, y: 1, z: 0),
                            perspective: 1
                        )
                        .opacity(animateIcon ? 1 : 0)
                }
                .rotation3DEffect(
                    .degrees(perspective ? 0 : 30),
                    axis: (x: 1, y: 0, z: 0),
                    perspective: 0.5
                )
                
                // App name with 3D text animation
                VStack(spacing: 12) {
                    Text("ThriftHub")
                        .font(.system(size: 38, weight: .semibold, design: .default))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    .white,
                                    .white.opacity(0.95),
                                    .white.opacity(0.9)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .opacity(animateText ? 1 : 0)
                        .blur(radius: animateText ? 0 : 5)
                        .shadow(color: Color.black.opacity(0.25), radius: 2, x: 1, y: 1)
                        .overlay(
                            Text("ThriftHub")
                                .font(.system(size: 38, weight: .semibold, design: .default))
                                .foregroundStyle(.white.opacity(0.4))
                                .offset(x: 1, y: 1)
                                .opacity(animateText ? 0.4 : 0)
                                .blur(radius: 1)
                        )
                        .rotation3DEffect(
                            .degrees(animateText ? 0 : -20),
                            axis: (x: 1, y: 0, z: 0),
                            perspective: 0.5
                        )
                        .offset(y: animateText ? 0 : 30)
                    
                    Text("Sustainable Fashion for Everyone")
                        .font(.system(size: 16, weight: .regular, design: .default))
                        .tracking(0.5)
                        .foregroundColor(.white.opacity(0.9))
                        .opacity(animateText ? 1 : 0)
                        .blur(radius: animateText ? 0 : 3)
                        .shadow(color: Color.black.opacity(0.15), radius: 1, x: 0, y: 1)
                        .offset(y: animateText ? 0 : 20)
                        .padding(.top, 4)
                }
                .rotation3DEffect(
                    .degrees(perspective ? 0 : 15),
                    axis: (x: 1, y: 0, z: 0),
                    perspective: 0.5
                )
            }
        }
        .onAppear {
            // Sequence of animations
            
            // 1. Start background animation
            withAnimation(.easeInOut(duration: 2.0)) {
                animateBackground = true
            }
            
            // 2. Start perspective and scale animations
            withAnimation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.3)) {
                perspective = true
                scaleEffect = true
            }
            
            // 3. Start icon rotation
            withAnimation(Animation.easeInOut(duration: 1.5).delay(0.5)) {
                rotateIcon = true
            }
            
            // 4. Animate icon appearance
            withAnimation(.spring(response: 0.7, dampingFraction: 0.6).delay(0.7)) {
                animateIcon = true
            }
            
            // 5. Finally animate text
            withAnimation(.spring(response: 0.7, dampingFraction: 0.7).delay(1.2)) {
                animateText = true
            }
        }
    }
}
