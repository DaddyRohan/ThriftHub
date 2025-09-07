import SwiftUI

extension Color {
    struct Thrift {
        static let primaryFallback = Color("ThriftPrimaryColor")
        static let secondaryFallback = Color("ThriftSecondaryColor")
        static let tertiaryFallback = Color.purple
        static let accentFallback = Color("ThriftAccentColor")
        static let textFallback = Color("ThriftTextColor")
        static let backgroundFallback = Color("ThriftBackgroundColor")
        
        // Gradient colors
        static let gradientStart = Color.blue
        static let gradientEnd = Color.purple
        
        // Card styling
        static let cardBackground = Color.white
        static let cardShadow = Color.black.opacity(0.05)
        static let cardBorder = Color.gray.opacity(0.2)
        static let surfaceFallback = Color.white
        
        // Category colors
        static let clothingColor = Color.blue
        static let homeColor = Color.green
        static let electronicsColor = Color.red
        static let booksColor = Color.teal
        static let beautyColor = Color.pink
        static let sportsColor = Color.orange
        
        // Status colors
        static let successFallback = Color.green
        static let warningFallback = Color.orange
        static let errorFallback = Color.red
        static let infoFallback = Color.blue
    }
}

extension UIColor {
    static func thriftColor(_ name: String) -> UIColor {
        return UIColor(named: name) ?? .systemGray
    }
}

// MARK: - Card Styles
extension View {
    func cardStyle(
        cornerRadius: CGFloat = 16,
        shadowRadius: CGFloat = 5,
        shadowOffset: CGFloat = 2,
        shadowOpacity: Double = 0.05,
        borderWidth: CGFloat = 0.5,
        includeBorder: Bool = true
    ) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.Thrift.cardBackground)
                    .shadow(
                        color: Color.Thrift.cardShadow.opacity(shadowOpacity),
                        radius: shadowRadius,
                        x: 0,
                        y: shadowOffset
                    )
                    .overlay(
                        includeBorder ?
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(Color.Thrift.cardBorder, lineWidth: 0.5)
                        : nil
                    )
            )
    }
    
    // Glass card effect
    func glassCardStyle(
        cornerRadius: CGFloat = 16,
        opacity: Double = 0.7,
        shadowRadius: CGFloat = 5,
        shadowOpacity: Double = 0.1
    ) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial.opacity(opacity))
                    .shadow(
                        color: Color.black.opacity(shadowOpacity),
                        radius: shadowRadius,
                        x: 0, 
                        y: 2
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.5),
                                        .white.opacity(0.2),
                                        .clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.5
                            )
                    )
            )
    }
}

// MARK: - Gradient Styles
struct GradientBackground: ViewModifier {
    var startColor: Color = Color.Thrift.gradientStart
    var endColor: Color = Color.Thrift.gradientEnd
    var cornerRadius: CGFloat = 16
    
    func body(content: Content) -> some View {
        content
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [startColor, endColor]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .cornerRadius(cornerRadius)
            )
    }
}

struct GlassOverlay: ViewModifier {
    var cornerRadius: CGFloat = 16
    var opacity: Double = 0.7
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial.opacity(opacity))
            )
    }
}

// MARK: - View Extensions
extension View {
    // Add gradient background to view
    func gradientBackground(startColor: Color = Color.Thrift.gradientStart, endColor: Color = Color.Thrift.gradientEnd, cornerRadius: CGFloat = 16) -> some View {
        self.modifier(GradientBackground(startColor: startColor, endColor: endColor, cornerRadius: cornerRadius))
    }
    
    // Add glass overlay
    func glassOverlay(cornerRadius: CGFloat = 16, opacity: Double = 0.7) -> some View {
        self.modifier(GlassOverlay(cornerRadius: cornerRadius, opacity: opacity))
    }
}