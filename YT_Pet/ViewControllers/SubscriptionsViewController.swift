import UIKit

class SubscriptionsViewController: UIViewController {
    private let env: AppEnvironment
    
    init(
        env: AppEnvironment
    ) {
        self.env = env
        
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidAppear(_ animated: Bool) {
        self.customTabsController?.setTopbarVisible(true, animated: true)
        self.customTabsController?.setBottombarVisible(true, animated: true)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
}
