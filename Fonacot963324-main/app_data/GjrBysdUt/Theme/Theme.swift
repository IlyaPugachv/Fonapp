import SwiftUI

enum AppColor {
    private static let baseWhite = Color(red: 1, green: 1, blue: 1)
    private static let baseAccent = Color(red: 0.647, green: 0.529, blue: 0.353)

    static let surfacePrimary = baseWhite
    static let surfaceSecondary = baseWhite
    static let surfaceTertiary = baseWhite
    static let accentPrimary = baseAccent
    static let textOnPrimary = baseAccent
    static let textOnSecondary = baseAccent
    static let textOnAccent = baseWhite
    static let border = baseAccent
    static let warning = baseAccent
    static let success = baseAccent
}

enum AppSpacing {
    static let xs: CGFloat = 6
    static let s: CGFloat = 10
    static let m: CGFloat = 16
    static let l: CGFloat = 22
    static let xl: CGFloat = 30
}

enum AppRadii {
    static let s: CGFloat = 10
    static let m: CGFloat = 16
    static let l: CGFloat = 22
}

enum AppShadows {
    static let soft = Shadow(color: AppColor.border.opacity(0.35), radius: 10, x: 0, y: 4)
}

struct Shadow {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

struct AppTypography {
    static let titleLarge = Font.system(size: 28, weight: .semibold, design: .rounded)
    static let titleMedium = Font.system(size: 20, weight: .semibold, design: .rounded)
    static let body = Font.system(size: 16, weight: .regular, design: .rounded)
    static let caption = Font.system(size: 12, weight: .medium, design: .rounded)
    static let chip = Font.system(size: 13, weight: .semibold, design: .rounded)
    static let button = Font.system(size: 16, weight: .semibold, design: .rounded)
}

extension View {
    func appShadow(_ shadow: Shadow) -> some View {
        self.shadow(color: shadow.color, radius: shadow.radius, x: shadow.x, y: shadow.y)
    }
}
