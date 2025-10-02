import UIKit
import Combine

final class YTTopBarViewModel {
    @Published private(set) var selectedCategory: Category = .all
    
    enum Action {
        case select(Category)
        case exploreTapped
    }
    
    func handle(_ action: Action) {
        switch action {
        case .select(let r): select(r)
        case .exploreTapped: explore()
        }
    }
    
    private func explore() {
        print("explore tapped")
    }
    
    private func select(_ r: Category) {
        selectedCategory = r
    }
}
