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

extension UIColor {
    static func fromHex(_ hex: String, alpha: CGFloat = 1.0) -> UIColor {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if hexSanitized.hasPrefix("#") {
            hexSanitized.remove(at: hexSanitized.startIndex)
        }

        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        let r = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let g = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let b = CGFloat(rgb & 0x0000FF) / 255.0

        return UIColor(red: r, green: g, blue: b, alpha: alpha)
    }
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


func formatNumber(_ value: Int, shorten: Bool) -> String {
    if shorten {
        let absValue = Double(abs(value))
        let sign = value < 0 ? "-" : ""
        switch absValue {
        case 1_000_000_000...: return "\(sign)\(String(format: "%.0f", absValue / 1_000_000_000))B"
        case 1_000_000...:     return "\(sign)\(String(format: "%.0f", absValue / 1_000_000))M"
        case 1_000...:          return "\(sign)\(String(format: "%.0f", absValue / 1_000))K"
        default:                 return "\(value)"
        }
    } else {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}
