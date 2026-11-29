import SwiftUI

struct AppColors {
    // Primary Vibrant Palette
    static let primaryPink = Color(hex: "#FF4081")
    static let primaryPinkDark = Color(hex: "#E91E63")
    static let primaryPinkLight = Color(hex: "#FF80AB")
    static let primaryPinkBg = Color(hex: "#FFF0F5")

    static let skyBlue = Color(hex: "#00B0FF")
    static let skyBlueDark = Color(hex: "#0288D1")
    static let skyBlueLight = Color(hex: "#80D8FF")
    static let skyBlueBg = Color(hex: "#E0F7FA")

    static let sunnyYellow = Color(hex: "#FFD54F")
    static let sunnyYellowDark = Color(hex: "#FFA000")
    static let sunnyYellowLight = Color(hex: "#FFF9C4")
    static let goldStar = Color(hex: "#FFC107")

    static let mintGreen = Color(hex: "#00E676")
    static let mintGreenDark = Color(hex: "#00C853")
    static let mintGreenLight = Color(hex: "#B9F6CA")
    static let mintGreenBg = Color(hex: "#E8F5E9")

    static let lavenderPurple = Color(hex: "#7C4DFF")
    static let lavenderPurpleDark = Color(hex: "#651FFF")
    static let lavenderPurpleLight = Color(hex: "#B388FF")
    static let lavenderPurpleBg = Color(hex: "#EDE7F6")

    static let coralRed = Color(hex: "#FF5252")
    static let coralRedDark = Color(hex: "#D50000")

    // Neutrals & Surface
    static let bgMain = Color(hex: "#FFF9FB")
    static let cardBg = Color.white
    static let textPrimary = Color(hex: "#1E293B")
    static let textSecondary = Color(hex: "#64748B")
    static let textMuted = Color(hex: "#94A3B8")
    static let divider = Color(hex: "#E2E8F0")

    // Gradient Presets
    static let pinkOrangeGradient = LinearGradient(
        colors: [Color(hex: "#FF4081"), Color(hex: "#FF9100")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let blueCyanGradient = LinearGradient(
        colors: [Color(hex: "#00B0FF"), Color(hex: "#00E5FF")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let purplePinkGradient = LinearGradient(
        colors: [Color(hex: "#7C4DFF"), Color(hex: "#FF4081")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let greenLimeGradient = LinearGradient(
        colors: [Color(hex: "#00E676"), Color(hex: "#76FF03")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let yellowAmberGradient = LinearGradient(
        colors: [Color(hex: "#FFD54F"), Color(hex: "#FF9100")],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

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
            (a, r, g, b) = (1, 1, 1, 0)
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
