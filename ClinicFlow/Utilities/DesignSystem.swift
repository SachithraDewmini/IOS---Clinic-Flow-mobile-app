//
//  DesignSystem.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

// MARK: - Color Palette
extension Color {
    static let cfPrimaryDark   = Color(hex: "#0A1628")   // Deep navy background
    static let cfPrimary       = Color(hex: "#1A2B4A")   // Card navy
    static let cfAccent        = Color(hex: "#2D5BE3")   // Blue accent
    static let cfAccentLight   = Color(hex: "#4B7BFF")   // Light blue
    static let cfTeal          = Color(hex: "#00C6B8")   // Teal highlight
    static let cfGreen         = Color(hex: "#2ECC71")   // Success green
    static let cfOrange        = Color(hex: "#FF6B35")   // Warning orange
    static let cfRed           = Color(hex: "#E74C3C")   // Error/cancel
    static let cfCardBG        = Color(hex: "#1E2D4A")   // Card background
    static let cfInputBG       = Color(hex: "#F5F7FA")   // Light input
    static let cfTextPrimary   = Color.white
    static let cfTextSecondary = Color(hex: "#8A9BBE")
    static let cfTextDark      = Color(hex: "#1A2B4A")
    static let cfDivider       = Color(hex: "#2A3F6A")
    static let cfLightBG       = Color(hex: "#F8FAFF")
    static let cfTagBG         = Color(hex: "#E8EDFF")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

// MARK: - Typography
struct CFFont {
    static func bold(_ size: CGFloat) -> Font { .system(size: size, weight: .bold, design: .rounded) }
    static func semibold(_ size: CGFloat) -> Font { .system(size: size, weight: .semibold, design: .rounded) }
    static func medium(_ size: CGFloat) -> Font { .system(size: size, weight: .medium, design: .rounded) }
    static func regular(_ size: CGFloat) -> Font { .system(size: size, weight: .regular, design: .rounded) }
}

// MARK: - Spacing
struct CFSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 16
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
}

// MARK: - Corner Radius
struct CFRadius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let pill: CGFloat = 100
}

// MARK: - Gradient
extension LinearGradient {
    
    static let cfPrimaryGradient = LinearGradient(
        colors: [
            Color.white.opacity(0.9),
            Color(hex: "#00468b"),
            Color(hex: "#0A1628")
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let cfAccentGradient = LinearGradient(
        colors: [
            Color(hex: "#2D5BE3"),
            Color(hex: "#4B7BFF")
        ],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let cfCardGradient = LinearGradient(
        colors: [
            Color.white.opacity(0.85),
            Color(hex: "#1E3A6E"),
            Color(hex: "#0D1F3C")
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
