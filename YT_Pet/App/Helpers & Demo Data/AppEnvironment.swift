import UIKit
import Combine

final class AppEnvironment {
    @Published var isTopbarVisible: Bool = true
    @Published var isBottombarVisible: Bool = true

    @Published var themeAccent: UIColor = .systemRed
    
    @Published var selectedTab: TabItem = .home
}
