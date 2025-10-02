import UIKit

extension UIViewController {
    func presentShort(video: Video, env: AppEnvironment) {
        let vc = ShortsViewController(env: env, video: video)
        vc.modalPresentationStyle = .overFullScreen
        present(vc, animated: true)
    }

    var customTabsController: CustomTabBarController? {
        var p = parent
        while let current = p {
            if let tabs = current as? CustomTabBarController { return tabs }
            p = current.parent
        }
        return nil
    }
}
