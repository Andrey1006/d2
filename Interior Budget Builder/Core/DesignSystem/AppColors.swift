import SwiftUI

enum AppColors {
    static let canvas = Color(hex: 0xF5F7FB)
    static let deepBlue = Color(hex: 0x195082)
    static let softBlue = Color(hex: 0x5685C1)
    static let gold = Color(hex: 0xD59814)
    static let amber = Color(hex: 0xECA342)
    static let borderSubtle = Color(hex: 0x195082).opacity(0.12)
    static let textPrimary = Color(hex: 0x1A2B3C)
    static let textSecondary = Color(hex: 0x1A2B3C).opacity(0.55)
    static let danger = Color(hex: 0xC44B4B)
    static let success = Color(hex: 0x2E8B57)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let r = Double((hex >> 16) & 0xFF) / 255
        let g = Double((hex >> 8) & 0xFF) / 255
        let b = Double(hex & 0xFF) / 255
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
