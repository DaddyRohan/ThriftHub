import SwiftUI

struct OnboardingView: View {
    @Binding var isOnboardingCompleted: Bool
    @State private var currentPage = 0
    @State private var animateBackground = false
    @State private var dragOffset = CGSize.zero
    @State private var backHapticsEnabled = true
    @State private var animateGradient = false
    @State private var animateIcon = false
    @State private var showSplashOverlay = true
    @State private var revealContent = false
    
    private let pages = [
        OnboardingPage(
            image: "tshirt.fill",
            title: "Sustainable Fashion",
            description: "Buy and sell pre-loved clothing and reduce your environmental footprint"
        ),
        OnboardingPage(
            image: "shippingbox.fill",
            title: "Local Marketplace",
            description: "Connect with thrift enthusiasts in your community and find unique treasures"
        ),
        OnboardingPage(
            image: "leaf.fill",
            title: "Track Impact",
            description: "See how much CO₂ you've saved by choosing pre-loved items over new ones"
        ),
        OnboardingPage(
            image: "person.2.fill",
            title: "Join Our Community",
            description: "Become part of Nepal's growing thrift community and make a difference"
        )
    ]
    
    private let backgroundColorPairs: [(Color, Color)] = [
        (Color.Thrift.primaryFallback, Color.Thrift.tertiaryFallback.opacity(0.6)),
        (Color.Thrift.secondaryFallback, Color.Thrift.tertiaryFallback.opacity(0.5)),
        (Color.Thrift.tertiaryFallback, Color.Thrift.primaryFallback.opacity(0.5)),
        (Color.Thrift.accentFallback, Color.Thrift.primaryFallback.opacity(0.6))
    ]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Enhanced animated gradient background with radial effect
                ZStack {
                    // Base gradient
                    LinearGradient(
                        gradient: Gradient(colors: [
                            backgroundColorPairs[currentPage].0,
                            backgroundColorPairs[currentPage].1
                        ]),
                        startPoint: animateBackground ? .topLeading : .bottomTrailing,
                        endPoint: animateBackground ? .bottomTrailing : .topLeading
                    )
                    .edgesIgnoringSafeArea(.all)
                    
                    // Subtle radial overlay
                    RadialGradient(
                        gradient: Gradient(colors: [
                            backgroundColorPairs[currentPage].0.opacity(0.7),
                            backgroundColorPairs[currentPage].0.opacity(0.0)
                        ]),
                        center: .center,
                        startRadius: geometry.size.width * 0.1,
                        endRadius: geometry.size.width * 0.8
                    )
                    .opacity(animateBackground ? 0.7 : 0.3)
                    .blendMode(.softLight)
                    .edgesIgnoringSafeArea(.all)
                }
                .animation(.easeInOut(duration: 1.2), value: currentPage)
                .animation(.liquidPulse(duration: 8), value: animateBackground)
                .onAppear {
                    animateBackground = true
                }
                
                // Enhanced decorative liquid glass elements with animation
                ZStack {
                    // Floating glass shapes with different animations
                    ForEach(0..<6) { index in
                        let size = [140.0, 180.0, 110.0, 90.0, 60.0, 40.0][index]
                        let positions = [
                            CGPoint(x: -geometry.size.width/3, y: -geometry.size.height/4),
                            CGPoint(x: geometry.size.width/3, y: geometry.size.height/3),
                            CGPoint(x: -geometry.size.width/4, y: geometry.size.height/3.5),
                            CGPoint(x: geometry.size.width/2.5, y: -geometry.size.height/3.5),
                            CGPoint(x: -geometry.size.width/5, y: geometry.size.height/6),
                            CGPoint(x: geometry.size.width/4, y: -geometry.size.height/8)
                        ][index]
                        
                        Circle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        backgroundColorPairs[currentPage].0.opacity(0.2),
                                        backgroundColorPairs[currentPage].1.opacity(0.1)
                                    ]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: size, height: size)
                            .blur(radius: 20)
                            .offset(
                                x: positions.x + (animateGradient ? [-20, 30, -15, 25, -10, 15][index] : 0),
                                y: positions.y + (animateGradient ? [30, -20, -25, 15, 20, -30][index] : 0)
                            )
                            .opacity(0.3)
                            .animation(
                                Animation.easeInOut(duration: Double.random(in: 6...10))
                                    .repeatForever(autoreverses: true)
                                    .delay(Double(index) * 0.5),
                                value: animateGradient
                            )
                    }
                }
                .onAppear {
                    // Start animations with a slight delay
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        animateGradient = true
                    }
                }
                
                // Main content with staggered reveal animation
                VStack {
                    // Skip button with liquid glass effect
                    HStack {
                        Spacer()
                        
                        Button {
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                            
                            withAnimation(.liquidSpring()) {
                                isOnboardingCompleted = true
                            }
                        } label: {
                            Text("Skip")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    ZStack {
                                        Capsule()
                                            .fill(.ultraThinMaterial)
                                            .opacity(0.7)
                                        
                                        Capsule()
                                            .strokeBorder(
                                                LinearGradient(
                                                    colors: [.white.opacity(0.8), .white.opacity(0.2)],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: 0.5
                                            )
                                    }
                                )
                                .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 3)
                        }
                        .padding()
                        .opacity(currentPage == pages.count - 1 ? 0 : 1)
                        .scaleEffect(currentPage == pages.count - 1 ? 0.8 : 1)
                        .animation(.liquidEasing(duration: 0.3), value: currentPage)
                        .fadeTransition(isVisible: revealContent && currentPage < pages.count - 1)
                    }
                    
                    Spacer()
                    
                    // Page content with drag gesture and enhanced animations
                    ZStack {
                        ForEach(0..<pages.count, id: \.self) { index in
                            if index == currentPage {
                                pageView(for: pages[index], size: geometry.size)
                                    .offset(x: dragOffset.width)
                                    .gesture(
                                        DragGesture()
                                            .onChanged { value in
                                                // Limit backward swipe on first page with haptic feedback
                                                if currentPage == 0 && value.translation.width > 0 {
                                                    dragOffset = CGSize(width: value.translation.width / 5, height: 0)
                                                    if backHapticsEnabled && value.translation.width > 50 {
                                                        backHapticsEnabled = false
                                                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                                            backHapticsEnabled = true
                                                        }
                                                    }
                                                } else {
                                                    dragOffset = CGSize(width: value.translation.width, height: 0)
                                                }
                                            }
                                            .onEnded { value in
                                                withAnimation(.liquidSpring()) {
                                                    if value.translation.width < -geometry.size.width * 0.2 && currentPage < pages.count - 1 {
                                                        let impact = UIImpactFeedbackGenerator(style: .light)
                                                        impact.impactOccurred()
                                                        currentPage += 1
                                                    } else if value.translation.width > geometry.size.width * 0.2 && currentPage > 0 {
                                                        let impact = UIImpactFeedbackGenerator(style: .light)
                                                        impact.impactOccurred()
                                                        currentPage -= 1
                                                    }
                                                    dragOffset = .zero
                                                }
                                            }
                                    )
                                    .transition(
                                        .asymmetric(
                                            insertion: .move(edge: .trailing).combined(with: .opacity),
                                            removal: .move(edge: .leading).combined(with: .opacity)
                                        )
                                    )
                                    .zIndex(1)
                                    .animation(.liquidSpring(), value: dragOffset)
                                    .fadeTransition(isVisible: revealContent)
                            }
                        }
                    }
                    
                    Spacer()
                    
                    // Page indicator and buttons with enhanced Liquid Glass effect
                    VStack(spacing: 24) {
                        // Page indicator with liquid glass capsule
                        HStack(spacing: 8) {
                            ForEach(0..<pages.count, id: \.self) { index in
                                Circle()
                                    .fill(index == currentPage ? Color.white : Color.white.opacity(0.4))
                                    .frame(width: index == currentPage ? 10 : 8, height: index == currentPage ? 10 : 8)
                                    .scaleEffect(index == currentPage ? 1.2 : 1.0)
                                    .overlay(
                                        Circle()
                                            .stroke(
                                                LinearGradient(
                                                    colors: [.white.opacity(0.8), .clear],
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                ),
                                                lineWidth: index == currentPage ? 0.7 : 0
                                            )
                                    )
                                    .animation(.liquidSpring(), value: currentPage)
                            }
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 24)
                        .background(
                            ZStack {
                                Capsule()
                                    .fill(.ultraThinMaterial)
                                    .opacity(0.4)
                                
                                Capsule()
                                    .strokeBorder(
                                        LinearGradient(
                                            colors: [.white.opacity(0.8), .white.opacity(0.2), .clear],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 0.7
                                    )
                            }
                        )
                        .shadow(color: Color.black.opacity(0.15), radius: 8, x: 0, y: 4)
                        .fadeTransition(isVisible: revealContent)
                        
                        // Next/Get Started Button with enhanced liquid glass effect
                        Button {
                            let impact = UIImpactFeedbackGenerator(style: .medium)
                            impact.impactOccurred()
                            
                            if currentPage < pages.count - 1 {
                                withAnimation(.liquidSpring()) {
                                    currentPage += 1
                                }
                            } else {
                                withAnimation(.liquidSpring()) {
                                    isOnboardingCompleted = true
                                }
                            }
                        } label: {
                            HStack {
                                Text(currentPage == pages.count - 1 ? "Get Started" : "Next")
                                    .font(.system(size: 18, weight: .bold))
                                
                                if currentPage < pages.count - 1 {
                                    Image(systemName: "arrow.right")
                                        .font(.system(size: 16, weight: .bold))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundColor(.white)
                            .background(
                                Group {
                                    if currentPage == pages.count - 1 {
                                        // Primary button with enhanced glow effect
                                        ZStack {
                                            // Glow effect
                                            Capsule()
                                                .fill(Color.white.opacity(0.3))
                                                .blur(radius: 8)
                                                .opacity(animateIcon ? 0.7 : 0.3)
                                                .animation(.liquidPulse(duration: 2), value: animateIcon)
                                                .onAppear { animateIcon = true }
                                            
                                            // Main button background
                                            Capsule()
                                                .fill(
                                                    LinearGradient(
                                                        gradient: Gradient(colors: [
                                                            Color.Thrift.primaryFallback,
                                                            Color.Thrift.primaryFallback.opacity(0.8)
                                                        ]),
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    )
                                                )
                                                .overlay(
                                                    Capsule()
                                                        .strokeBorder(
                                                            LinearGradient(
                                                                colors: [
                                                                    .white.opacity(0.6),
                                                                    .clear
                                                                ],
                                                                startPoint: .topLeading,
                                                                endPoint: .bottomTrailing
                                                            ),
                                                            lineWidth: 1
                                                        )
                                                )
                                        }
                                    } else {
                                        // Secondary button with liquid glass effect
                                        ZStack {
                                            Capsule()
                                                .fill(.ultraThinMaterial)
                                                .opacity(0.8)
                                            
                                            Capsule()
                                                .strokeBorder(
                                                    LinearGradient(
                                                        colors: [
                                                            .white.opacity(0.8),
                                                            .white.opacity(0.2),
                                                            .clear
                                                        ],
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    ),
                                                    lineWidth: 1
                                                )
                                        }
                                    }
                                }
                            )
                            .shadow(color: currentPage == pages.count - 1 ? Color.Thrift.primaryFallback.opacity(0.5) : Color.black.opacity(0.15), radius: 15, x: 0, y: 5)
                            .scaleEffect(animateIcon && currentPage == pages.count - 1 ? 1.02 : 1.0)
                            .animation(.liquidPulse(duration: 2), value: animateIcon)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, geometry.safeAreaInsets.bottom > 0 ? 0 : 20)
                        .fadeTransition(isVisible: revealContent)
                    }
                }
                .padding(.vertical, 20)
                
                // Initial splash overlay that animates away
                if showSplashOverlay {
                    ZStack {
                        // Background
                        backgroundColorPairs[0].0
                            .ignoresSafeArea()
                        
                        // App logo with animations
                        VStack(spacing: 30) {
                            ZStack {
                                // Outer glow
                                Circle()
                                    .fill(backgroundColorPairs[0].0.opacity(0.5))
                                    .frame(width: 160, height: 160)
                                    .blur(radius: 20)
                                    .scaleEffect(animateIcon ? 1.2 : 0.8)
                                
                                // Main logo container
                                Circle()
                                    .fill(.ultraThinMaterial)
                                    .frame(width: 130, height: 130)
                                    .overlay(
                                        ZStack {
                                            // Logo background
                                            Circle()
                                                .fill(
                                                    LinearGradient(
                                                        gradient: Gradient(colors: [
                                                            backgroundColorPairs[0].0.opacity(0.7),
                                                            backgroundColorPairs[0].1.opacity(0.5)
                                                        ]),
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    )
                                                )
                                                .overlay(
                                                    Circle()
                                                        .stroke(
                                                            LinearGradient(
                                                                colors: [
                                                                    .white.opacity(0.8),
                                                                    .white.opacity(0.2),
                                                                    .clear
                                                                ],
                                                                startPoint: .topLeading,
                                                                endPoint: .bottomTrailing
                                                            ),
                                                            lineWidth: 1
                                                        )
                                                )
                                                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
                                            
                                            // Logo icon
                                            Image(systemName: "leaf.circle.fill")
                                                .resizable()
                                                .aspectRatio(contentMode: .fit)
                                                .frame(width: 70, height: 70)
                                                .foregroundColor(.white)
                                                .shadow(color: Color.white.opacity(0.5), radius: 10, x: 0, y: 0)
                                        }
                                    )
                                    .scaleEffect(animateIcon ? 1.0 : 0.3)
                            }
                            .rotation3DEffect(
                                .degrees(animateIcon ? 0 : 30),
                                axis: (x: 1, y: 0, z: 0),
                                perspective: 0.5
                            )
                            
                            // App name text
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
                                .shadow(color: Color.black.opacity(0.25), radius: 2, x: 1, y: 1)
                                .opacity(animateIcon ? 1 : 0)
                                .offset(y: animateIcon ? 0 : 20)
                        }
                    }
                    .opacity(showSplashOverlay ? 1 : 0)
                    .onAppear {
                        // Animate splash elements
                        withAnimation(.spring(response: 0.7, dampingFraction: 0.7).delay(0.3)) {
                            animateIcon = true
                        }
                        
                        // Begin transition out after delay
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                            withAnimation(.easeOut(duration: 0.8)) {
                                showSplashOverlay = false
                            }
                            
                            // Reveal main content with staggered animation
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                withAnimation(.liquidAppear()) {
                                    revealContent = true
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func pageView(for page: OnboardingPage, size: CGSize) -> some View {
        VStack(spacing: 30) {
            // Improved icon container with animations
            ZStack {
                // Background glow
                Circle()
                    .fill(backgroundColorPairs[currentPage].0.opacity(0.3))
                    .frame(width: 160, height: 160)
                    .blur(radius: 20)
                
                // Frosted glass container
                Circle()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Circle()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.8),
                                        .white.opacity(0.2),
                                        .clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.7
                            )
                    )
                    .frame(width: 130, height: 130)
                    .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 5)
                
                // Icon with shine effect
                Image(systemName: page.image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 60, height: 60)
                    .foregroundColor(.white)
                    .shadow(color: Color.white.opacity(0.5), radius: 5, x: 0, y: 0)
                    .overlay(
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.7),
                                        .clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 60, height: 60)
                            .blendMode(.softLight)
                            .opacity(animateIcon ? 0.7 : 0)
                    )
            }
            .floatingAnimation(yOffset: 8, duration: 4)
            
            // Text content with liquid glass panel
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .shadow(color: Color.black.opacity(0.15), radius: 2, x: 0, y: 1)
                
                Text(page.description)
                    .font(.system(size: 17))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 20)
            }
            .padding(.vertical, 30)
            .padding(.horizontal, 20)
            .frame(width: size.width - 60)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.ultraThinMaterial)
                        .opacity(0.7)
                    
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(
                            LinearGradient(
                                colors: [
                                    .white.opacity(0.8),
                                    .white.opacity(0.2),
                                    .clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 0.7
                        )
                }
            )
            .shadow(color: Color.black.opacity(0.15), radius: 15, x: 0, y: 10)
        }
        .frame(width: size.width)
    }
}

struct OnboardingPage {
    let image: String
    let title: String
    let description: String
}

// The app will now use the implementation from AnimationExtensions.swift

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(isOnboardingCompleted: .constant(false))
    }
}
