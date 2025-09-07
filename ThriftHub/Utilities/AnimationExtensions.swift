import SwiftUI

// MARK: - Custom Animations
extension Animation {
    static var smoothAppear: Animation {
        .spring(response: 0.6, dampingFraction: 0.8)
    }
    
    static var bouncy: Animation {
        .spring(response: 0.5, dampingFraction: 0.5)
    }
    
    static var gentle: Animation {
        .spring(response: 0.7, dampingFraction: 0.9)
    }
    
    static func staggered(index: Int, baseDelay: Double = 0.05) -> Animation {
        .spring(response: 0.5, dampingFraction: 0.7)
            .delay(Double(index) * baseDelay)
    }
}

// MARK: - Custom Transitions
extension AnyTransition {
    static var slideAndFade: AnyTransition {
        .asymmetric(
            insertion: .scale(scale: 0.9)
                .combined(with: .opacity)
                .combined(with: .move(edge: .bottom))
                .animation(.spring(response: 0.4, dampingFraction: 0.7)),
            removal: .scale(scale: 0.9)
                .combined(with: .opacity)
                .animation(.easeOut(duration: 0.2))
        )
    }
    
    static var scaleUp: AnyTransition {
        .modifier(
            active: ScaleModifier(scale: 0.8, opacity: 0),
            identity: ScaleModifier(scale: 1, opacity: 1)
        )
    }
    
    // Liquid card transition
    static var liquidCard: AnyTransition {
        .modifier(
            active: LiquidCardModifier(percent: 0),
            identity: LiquidCardModifier(percent: 1)
        )
    }
}

// MARK: - Custom Modifiers
struct ScaleModifier: ViewModifier {
    let scale: CGFloat
    let opacity: Double
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .opacity(opacity)
    }
}

struct LiquidCardModifier: ViewModifier {
    let percent: Double
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(CGFloat(0.8 + (0.2 * percent)))
            .opacity(percent)
            .offset(y: CGFloat(20 * (1 - percent)))
            .blur(radius: CGFloat(10 * (1 - percent)))
    }
}

// MARK: - Custom View Extensions for Animations
extension View {
    // Smooth fade in animation on appear
    func fadeInOnAppear(delay: Double = 0) -> some View {
        self.opacity(0)
            .onAppear {
                withAnimation(.easeOut(duration: 0.8).delay(delay)) {
                    _ = self.opacity(1)
                }
            }
    }
    
    // Staggered list item animation
    func staggeredAppear(index: Int, baseDelay: Double = 0.1) -> some View {
        self.opacity(0)
            .offset(y: 20)
            .onAppear {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(index) * baseDelay)) {
                    _ = self.opacity(1)
                        .offset(y: 0)
                }
            }
    }
    
    // Shimmer loading effect
    func shimmer(isActive: Bool = true, duration: Double = 1.5) -> some View {
        self.modifier(AdvancedShimmerEffect(duration: duration, delay: 0, startPoint: .leading, endPoint: .trailing))
    }
}

// MARK: - ScrollOffsetPreferenceKey
struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - Animation Extensions
extension Animation {
    static func liquidSpring(dampingFraction: Double = 0.7) -> Animation {
        .spring(response: 0.4, dampingFraction: dampingFraction)
    }
    
    static func liquidEasing(duration: Double = 0.6) -> Animation {
        .easeInOut(duration: duration)
    }
    
    static func liquidAppear(delay: Double = 0) -> Animation {
        .spring(response: 0.5, dampingFraction: 0.7).delay(delay)
    }
    
    static func liquidTransition() -> Animation {
        .spring(response: 0.5, dampingFraction: 0.8)
    }
    
    static func liquidPulse(duration: Double = 2.0) -> Animation {
        .easeInOut(duration: duration).repeatForever(autoreverses: true)
    }
    
    static func staggeredAppear(index: Int, baseDelay: Double = 0.1) -> Animation {
        .spring(response: 0.5, dampingFraction: 0.7)
        .delay(baseDelay * Double(index))
    }
}

// MARK: - View Extensions for Animation Effects
extension View {
    // Create a shimmer effect across the view
    func shimmerEffect(
        duration: Double = 1.5,
        delay: Double = 0.0,
        startPoint: UnitPoint = .leading,
        endPoint: UnitPoint = .trailing
    ) -> some View {
        modifier(AdvancedShimmerEffect(duration: duration, delay: delay, startPoint: startPoint, endPoint: endPoint))
    }
    
    // Apply a subtle floating animation
    func floatingAnimation(
        yOffset: CGFloat = 5.0,
        duration: Double = 2.0,
        delay: Double = 0.0
    ) -> some View {
        modifier(FloatingAnimation(yOffset: yOffset, duration: duration, delay: delay))
    }
    
    // Pulse animation that subtly scales the view
    func pulseEffect(
        minScale: CGFloat = 0.98,
        maxScale: CGFloat = 1.02,
        duration: Double = 2.0,
        delay: Double = 0.0
    ) -> some View {
        modifier(PulseEffect(minScale: minScale, maxScale: maxScale, duration: duration, delay: delay))
    }
    
    // Glow effect that adds a subtle colored glow behind the view
    func glowEffect(
        color: Color = .white,
        radius: CGFloat = 10,
        opacity: CGFloat = 0.6,
        duration: Double = 2.0
    ) -> some View {
        modifier(GlowEffect(color: color, radius: radius, opacity: opacity, duration: duration))
    }
    
    // Depth effect for interactive elements
    func depthEffect(isPressed: Bool) -> some View {
        self
            .scaleEffect(isPressed ? 0.97 : 1)
            .shadow(
                color: .black.opacity(isPressed ? 0.1 : 0.15),
                radius: isPressed ? 5 : 10,
                x: 0,
                y: isPressed ? 2 : 5
            )
    }
    
    // Staggered appearance animation with index
    func animateWithStagger(index: Int, baseDelay: Double = 0.1) -> some View {
        self.opacity(0)
            .animation(.none, value: 0)
            .overlay(
                self
                    .opacity(1)
                    .animation(.staggeredAppear(index: index, baseDelay: baseDelay), value: 1)
            )
    }
    
    // Fade transition that animates opacity and vertical position
    func fadeTransition(isVisible: Bool, offset: CGFloat = 20) -> some View {
        self
            .opacity(isVisible ? 1 : 0)
            .offset(y: isVisible ? 0 : offset)
            .animation(.liquidTransition(), value: isVisible)
    }
}

// MARK: - Animation Modifiers
struct AdvancedShimmerEffect: ViewModifier {
    let duration: Double
    let delay: Double
    let startPoint: UnitPoint
    let endPoint: UnitPoint
    @State private var phase: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: .clear, location: phase),
                            .init(color: .white.opacity(0.6), location: phase + 0.1),
                            .init(color: .clear, location: phase + 0.2)
                        ]),
                        startPoint: startPoint,
                        endPoint: endPoint
                    )
                    .mask(content)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                            withAnimation(Animation.linear(duration: duration).repeatForever(autoreverses: false)) {
                                phase = 0.8
                            }
                        }
                    }
                }
            )
    }
}

struct FloatingAnimation: ViewModifier {
    let yOffset: CGFloat
    let duration: Double
    let delay: Double
    @State private var isAnimating = false
    
    func body(content: Content) -> some View {
        content
            .offset(y: isAnimating ? -yOffset/2 : yOffset/2)
            .animation(Animation.easeInOut(duration: duration).repeatForever(autoreverses: true), value: isAnimating)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    isAnimating = true
                }
            }
    }
}

struct PulseEffect: ViewModifier {
    let minScale: CGFloat
    let maxScale: CGFloat
    let duration: Double
    let delay: Double
    @State private var isAnimating = false
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isAnimating ? maxScale : minScale)
            .animation(Animation.easeInOut(duration: duration).repeatForever(autoreverses: true), value: isAnimating)
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    isAnimating = true
                }
            }
    }
}

struct GlowEffect: ViewModifier {
    let color: Color
    let radius: CGFloat
    let opacity: CGFloat
    let duration: Double
    @State private var isAnimating = false
    
    func body(content: Content) -> some View {
        content
            .overlay(
                content
                    .blur(radius: radius)
                    .opacity(isAnimating ? opacity : opacity/2)
                    .foregroundColor(color)
                    .animation(Animation.easeInOut(duration: duration).repeatForever(autoreverses: true), value: isAnimating)
                    .onAppear {
                        isAnimating = true
                    }
            )
    }
}
