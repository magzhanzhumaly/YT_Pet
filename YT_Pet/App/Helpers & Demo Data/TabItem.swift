import UIKit

enum TabItem {
    case home, shorts, subscriptions, library
    
    static let lhsCases: [TabItem] = [.home, .shorts]
    static let rhsCases: [TabItem] = [.subscriptions, .library]

    var title: String {
        switch self {
            
        case .home:
            return "Home"
        case .shorts:
            return "Shorts"
        case .subscriptions:
            return "Subscriptions"
        case .library:
            return "Library"
        }
    }
    
    var activeIcon: UIImage {
        switch self {
            
        case .home:
            return UIImage(resource: .homeTabActive)
        case .shorts:
            return UIImage(resource: .shortsTabInactive)
        case .subscriptions:
            return UIImage(resource: .subscriptionsTabActive)
        case .library:
            return UIImage(resource: .libraryTabActive)
        }
    }

    var inactiveIcon: UIImage {
        switch self {
            
        case .home:
            return UIImage(resource: .homeTabInactive)
        case .shorts:
            return UIImage(resource: .shortsTabInactive)
        case .subscriptions:
            return UIImage(resource: .subscriptionsTabInactive)
        case .library:
            return UIImage(resource: .libraryTabInactive)
        }
    }
}
