import SwiftUI

// MARK: - Advanced Liquid Glass Components and Effects
struct LiquidGlassComponents {
    
    // MARK: - Enhanced Liquid Glass Background
    struct LiquidBackground: ViewModifier {
        var cornerRadius: CGFloat = 16
        var blurRadius: CGFloat = 10
        var opacity: CGFloat = 0.6
        var isInteractive: Bool = false
        var glowColor: Color? = nil
        @State private var animateGradient = false
        
        func body(content: Content) -> some View {
            content
                .background {
                    ZStack {
                        // Base layer with blur
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(Color.black.opacity(0.1))
                            .opacity(opacity)
                        
                        // Optional glow effect
                        if let color = glowColor {
                            RoundedRectangle(cornerRadius: cornerRadius)
                                .fill(color)
                                .blur(radius: blurRadius)
                                .opacity(animateGradient ? 0.6 : 0.3)
                                .animation(
                                    Animation.easeInOut(duration: 2.0)
                                        .repeatForever(autoreverses: true),
                                    value: animateGradient
                                )
                                .onAppear {
                                    animateGradient = true
                                }
                        }
                        
                        // Subtle animated gradient overlay for depth
                        if isInteractive {
                            RoundedRectangle(cornerRadius: cornerRadius)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            .white.opacity(0.1),
                                            .white.opacity(0.2),
                                            .white.opacity(0.1)
                                        ],
                                        startPoint: animateGradient ? .topLeading : .bottomTrailing,
                                        endPoint: animateGradient ? .bottomTrailing : .topLeading
                                    )
                                )
                                .onAppear {
                                    withAnimation(.linear(duration: 3).repeatForever(autoreverses: true)) {
                                        animateGradient.toggle()
                                    }
                                }
                        }
                        
                        // Subtle border for definition
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.5),
                                        .white.opacity(0.2),
                                        .white.opacity(0.1),
                                        .clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.5
                            )
                    }
                }
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        }
    }
    
    // MARK: - Liquid Glass Card
    struct LiquidCard: View {
        var title: String
        var subtitle: String? = nil
        var icon: String? = nil
        var cornerRadius: CGFloat = 16
        var height: CGFloat? = nil
        var glowColor: Color? = nil
        var action: (() -> Void)? = nil
        
        @State private var isPressed = false
        @State private var animateGlow = false
        
        var body: some View {
            Button(action: {
                let feedback = UIImpactFeedbackGenerator(style: .medium)
                feedback.impactOccurred()
                
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = true
                }
                
                // Slight delay to show press effect before executing action
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    action?()
                    
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        isPressed = false
                    }
                }
            }) {
                HStack(spacing: 16) {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 24, weight: .medium))
                            .foregroundStyle(.primary)
                            .opacity(0.8)
                            .frame(width: 40, height: 40)
                            .background(
                                ZStack {
                                    Circle()
                                        .fill(Color.black.opacity(0.1))
                                        .opacity(0.7)
                                    
                                    // Optional glow effect for icon
                                    if let glow = glowColor {
                                        Circle()
                                            .fill(glow)
                                            .blur(radius: 5)
                                            .opacity(animateGlow ? 0.5 : 0.2)
                                            .animation(
                                                Animation.easeInOut(duration: 1.5)
                                                    .repeatForever(autoreverses: true),
                                                value: animateGlow
                                            )
                                    }
                                }
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(.primary)
                        
                        if let subtitle = subtitle {
                            Text(subtitle)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity)
                .if(height != nil) { view in
                    view.frame(height: height)
                }
                .background {
                    ZStack {
                        // Base material
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(Color.black.opacity(0.1))
                            .opacity(0.8)
                        
                        // Optional glow
                        if let glow = glowColor {
                            RoundedRectangle(cornerRadius: cornerRadius)
                                .fill(glow)
                                .blur(radius: 8)
                                .opacity(animateGlow ? 0.4 : 0.2)
                                .animation(
                                    Animation.easeInOut(duration: 1.5)
                                        .repeatForever(autoreverses: true),
                                    value: animateGlow
                                )
                        }
                        
                        // Border
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.5),
                                        .white.opacity(0.2),
                                        .white.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.5
                            )
                    }
                }
                .onAppear {
                    animateGlow = true
                }
                .scaleEffect(isPressed ? 0.97 : 1)
                .shadow(
                    color: .black.opacity(isPressed ? 0.1 : 0.15),
                    radius: isPressed ? 5 : 10,
                    x: 0,
                    y: isPressed ? 2 : 5
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - Liquid Glass Tab Bar
    struct LiquidTabBar: View {
        var items: [TabItem]
        @Binding var selectedTab: Int
        var height: CGFloat = 70
        var glowEffect: Bool = false
        
        @State private var animateGlow = false
        
        var body: some View {
            ZStack {
                // Background blur with enhanced effects
                RoundedRectangle(cornerRadius: 30)
                    .fill(Color.black.opacity(0.1))
                    .opacity(0.8)
                    .shadow(color: .black.opacity(0.15), radius: 12, x: 0, y: -5)
                    .overlay(
                        RoundedRectangle(cornerRadius: 30)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.5),
                                        .white.opacity(0.2),
                                        .white.opacity(0.1)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 0.5
                            )
                    )
                
                // Tab items
                HStack(spacing: 0) {
                    ForEach(items.indices, id: \.self) { index in
                        let item = items[index]
                        let isSelected = selectedTab == index
                        
                        Button {
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                            
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedTab = index
                            }
                        } label: {
                            VStack(spacing: 4) {
                                ZStack {
                                    // Background highlight for selected tab
                                    if isSelected {
                                        Circle()
                                            .fill(Color.Thrift.primaryFallback.opacity(0.2))
                                            .frame(width: 50, height: 50)
                                            .matchedGeometryEffect(id: "TAB_BACKGROUND", in: item.namespace)
                                        
                                        // Optional glow effect for selected tab
                                        if let glowColor = item.glowColor, glowEffect {
                                            Circle()
                                                .fill(glowColor)
                                                .blur(radius: 10)
                                                .opacity(animateGlow ? 0.7 : 0.3)
                                                .frame(width: 50, height: 50)
                                                .matchedGeometryEffect(id: "TAB_GLOW", in: item.namespace)
                                        }
                                    }
                                    
                                    Image(systemName: isSelected ? item.selectedIcon : item.icon)
                                        .font(.system(size: 20, weight: isSelected ? .semibold : .regular))
                                        .foregroundStyle(isSelected ? Color.Thrift.primaryFallback : .secondary)
                                        .frame(width: 50, height: 50)
                                        .scaleEffect(isSelected ? 1.1 : 1.0)
                                        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isSelected)
                                }
                                
                                Text(item.title)
                                    .font(.caption2)
                                    .fontWeight(isSelected ? .medium : .regular)
                                    .foregroundStyle(isSelected ? Color.Thrift.primaryFallback : .secondary)
                                    .opacity(isSelected ? 1 : 0.7)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
            }
            .frame(height: height)
            .padding(.horizontal, 20)
            .onAppear {
                if glowEffect {
                    withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                        animateGlow = true
                    }
                }
            }
        }
        
        struct TabItem {
            var title: String
            var icon: String
            var selectedIcon: String
            var namespace: Namespace.ID
            var glowColor: Color? = nil
        }
    }
    
    // MARK: - Liquid Glass Button
    struct LiquidButton: View {
        var title: String
        var icon: String? = nil
        var isPrimary: Bool = true
        var cornerRadius: CGFloat = 20
        var glowColor: Color? = nil
        var action: () -> Void
        
        @State private var isPressed = false
        @State private var animateGlow = false
        
        var body: some View {
            Button(action: {
                let feedback = UIImpactFeedbackGenerator(style: .medium)
                feedback.impactOccurred()
                
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = true
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    action()
                    
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        isPressed = false
                    }
                }
            }) {
                HStack(spacing: 12) {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(isPrimary ? .white : Color.Thrift.primaryFallback)
                    }
                    
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(isPrimary ? .white : Color.Thrift.primaryFallback)
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity)
                .background {
                    ZStack {
                        // Base shape
                        Capsule()
                            .fill(isPrimary ? Color.Thrift.primaryFallback : Color.black.opacity(0.1))
                        
                        // Glow effect
                        if let glow = glowColor ?? (isPrimary ? Color.Thrift.primaryFallback : nil) {
                            Capsule()
                                .fill(glow)
                                .blur(radius: 8)
                                .opacity(animateGlow ? 0.6 : 0.3)
                        }
                        
                        // Gradient overlay for shine effect
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.3),
                                        .white.opacity(0.1),
                                        .clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .opacity(isPrimary ? 1 : 0.5)
                        
                        // Border
                        Capsule()
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(isPrimary ? 0.5 : 0.7),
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
                .onAppear {
                    withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                        animateGlow = true
                    }
                }
                .scaleEffect(isPressed ? 0.97 : 1)
                .shadow(
                    color: isPrimary ? Color.Thrift.primaryFallback.opacity(isPressed ? 0.3 : 0.5) : Color.black.opacity(isPressed ? 0.05 : 0.1),
                    radius: isPressed ? 5 : 10,
                    x: 0,
                    y: isPressed ? 2 : 4
                )
            }
            .buttonStyle(PlainButtonStyle())
        }
    }
    
    // MARK: - New Component: Liquid Glass Card Carousel
    struct LiquidCardCarousel<Content: View, Item: Identifiable>: View {
        var items: [Item]
        var spacing: CGFloat = 16
        var cardWidth: CGFloat = UIScreen.main.bounds.width * 0.8
        var cardHeight: CGFloat = 180
        var cornerRadius: CGFloat = 20
        var itemContent: (Item) -> Content
        
        @State private var currentIndex: Int = 0
        @State private var offset: CGFloat = 0
        @State private var dragging = false
        
        init(
            items: [Item], 
            spacing: CGFloat = 16, 
            cardWidth: CGFloat = UIScreen.main.bounds.width * 0.8,
            cardHeight: CGFloat = 180,
            cornerRadius: CGFloat = 20,
            @ViewBuilder itemContent: @escaping (Item) -> Content
        ) {
            self.items = items
            self.spacing = spacing
            self.cardWidth = cardWidth
            self.cardHeight = cardHeight
            self.cornerRadius = cornerRadius
            self.itemContent = itemContent
        }
        
        var body: some View {
            ZStack {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    cardView(for: item, index: index)
                        .offset(x: xOffset(for: index))
                        .scaleEffect(scale(for: index))
                        .zIndex(zIndex(for: index))
                        .opacity(opacity(for: index))
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentIndex)
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: dragging)
                }
            }
            .gesture(
                DragGesture()
                    .onChanged { value in
                        dragging = true
                        offset = value.translation.width
                    }
                    .onEnded { value in
                        dragging = false
                        
                        // Calculate how much the user dragged as a percentage of the card width
                        let dragPercentage = value.translation.width / cardWidth
                        
                        // If the drag was significant enough, update the current index
                        if dragPercentage < -0.3 && currentIndex < items.count - 1 {
                            withAnimation(.spring()) {
                                currentIndex += 1
                            }
                        } else if dragPercentage > 0.3 && currentIndex > 0 {
                            withAnimation(.spring()) {
                                currentIndex -= 1
                            }
                        }
                        
                        offset = 0
                    }
            )
            .frame(height: cardHeight)
        }
        
        private func cardView(for item: Item, index: Int) -> some View {
            itemContent(item)
                .frame(width: cardWidth, height: cardHeight)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(Color.white.opacity(0.8))
                            .opacity(0.8)
                        
                        // Border
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(0.6),
                                        .white.opacity(0.3),
                                        .white.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.5
                            )
                    }
                )
                .shadow(
                    color: Color.black.opacity(currentIndex == index ? 0.15 : 0.1), 
                    radius: currentIndex == index ? 15 : 10, 
                    x: 0, 
                    y: currentIndex == index ? 5 : 3
                )
        }
        
        private func xOffset(for index: Int) -> CGFloat {
            let adjustedIndex = CGFloat(index - currentIndex)
            let baseOffset = adjustedIndex * (cardWidth + spacing)
            
            // Add the current drag offset only for the visible cards
            if abs(adjustedIndex) <= 2 {
                return baseOffset + (dragging ? offset : 0)
            }
            
            return baseOffset
        }
        
        private func scale(for index: Int) -> CGFloat {
            let adjustedIndex = abs(CGFloat(index - currentIndex))
            if adjustedIndex <= 1 {
                return 1.0 - (adjustedIndex * 0.1)
            }
            return 0.9 - ((adjustedIndex - 1) * 0.05)
        }
        
        private func zIndex(for index: Int) -> Double {
            return Double(items.count - abs(index - currentIndex))
        }
        
        private func opacity(for index: Int) -> Double {
            let adjustedIndex = abs(CGFloat(index - currentIndex))
            if adjustedIndex <= 1 {
                return 1.0
            }
            return 1.0 - ((adjustedIndex - 1) * 0.5)
        }
    }
}

// MARK: - View Extensions
extension View {
    func liquidBackground(cornerRadius: CGFloat = 16, opacity: CGFloat = 0.6, isInteractive: Bool = false, glowColor: Color? = nil) -> some View {
        self.modifier(LiquidGlassComponents.LiquidBackground(cornerRadius: cornerRadius, opacity: opacity, isInteractive: isInteractive, glowColor: glowColor))
    }
    
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            return AnyView(transform(self))
        } else {
            return AnyView(self)
        }
    }
    
    func glassCard(cornerRadius: CGFloat = 16) -> some View {
        self.background(
            ZStack {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.black.opacity(0.1))
                    .opacity(0.7)
                
                RoundedRectangle(cornerRadius: cornerRadius)
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.6),
                                .white.opacity(0.2),
                                .clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.5
                    )
            }
        )
        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
} 
