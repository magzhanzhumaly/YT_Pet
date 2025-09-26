import UIKit

enum RobotoWeight {
    case roboto100
    case roboto200
    case roboto300
    case roboto400
    case roboto500
    case roboto600
    case roboto700
    case roboto800
    case roboto900
}

extension UIFont {
    static func roboto(_ weight: RobotoWeight, size: CGFloat) -> UIFont {
        let fontName: String
        switch weight {
        case .roboto100: fontName = "Roboto-Thin"
        case .roboto200: fontName = "Roboto-ExtraLight"
        case .roboto300: fontName = "Roboto-Light"
        case .roboto400: fontName = "Roboto-Regular"
        case .roboto500: fontName = "Roboto-Medium"
        case .roboto600: fontName = "Roboto-SemiBold"
        case .roboto700: fontName = "Roboto-Bold"
        case .roboto800: fontName = "Roboto-ExtraBold"
        case .roboto900: fontName = "Roboto-Black"
        }
        return UIFont(name: fontName, size: size) ?? UIFont.systemFont(ofSize: size)
    }
}
