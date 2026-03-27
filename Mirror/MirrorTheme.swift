import SwiftUI

// MARK: — Mirror App Theme
enum MirrorTheme {
    
    // MARK: — Colors
    enum Colors {
        static let background = Color(hex: "#EEECEA")
        static let cream = Color(hex: "#FAF5DB")
        static let navy = Color(hex: "#1C1C3B")
        static let coral = Color(hex: "#FF5738")
        static let cobalt = Color(hex: "#4752D6")
        static let periwinkle = Color(hex: "#96A8FF")
        static let citrus = Color(hex: "#CFCF3D")
        static let citrusDark = Color(hex: "#7a6f00")
        static let blush = Color(hex: "#FCDBC7")
        
        // Progress bar colors
        static let progressDone = coral
        static let progressActive = cobalt
        static let progressUpcoming = navy.opacity(0.12)
    }
    
    // MARK: — Fonts
    enum Fonts {
        static func lora(_ size: CGFloat, italic: Bool = false) -> Font {
            if italic {
                return .custom("Lora-Italic", size: size)
            }
            return .custom("Lora-Regular", size: size)
        }
        
        static func workSans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
            switch weight {
            case .medium:
                return .custom("WorkSans-Medium", size: size)
            case .semibold:
                return .custom("WorkSans-SemiBold", size: size)
            case .bold:
                return .custom("WorkSans-Bold", size: size)
            default:
                return .custom("WorkSans-Regular", size: size)
            }
        }
    }
    
    // MARK: — Spacing
    enum Spacing {
        static let screenPadding: CGFloat = 28
        static let cardPadding: CGFloat = 20
    }
}

// MARK: — Color Extension for Hex
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
