import UIKit

final class ViewController: UIViewController {

    var isTopbarVisible: Bool = true
    var isBottombarVisible: Bool = true
    
    let env = AppEnvironment()

    let shortVM = ShortsViewModel(
        video: Video(
            id: "",
            title: "",
            thumbnailImage: .avatar,
            isShort: true,
            authorID: "",
            videoURL: "",
            category: []
        )
    )
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        let homeVC = YouTubeTopBarViewController(
            env: env,
            shortVM: shortVM,
            isTopbarVisible: isTopbarVisible,
            isBottombarVisible: isBottombarVisible
        )
        

        let shortsVC = ShortsViewController(env: env, vm: shortVM)
        let lbl2 = makeCenteredLabel(text: "Shorts (empty)")
        shortsVC.view.addSubview(lbl2)

        let subscriptionsVC = SubscriptionsViewController(env: env)
        subscriptionsVC.view.backgroundColor = .systemGreen
        let lbl4 = makeCenteredLabel(text: "Subs (empty)")
        subscriptionsVC.view.addSubview(lbl4)

        let accountVC = AccountViewController(env: env)
        accountVC.view.backgroundColor = .systemPurple
        let lbl5 = makeCenteredLabel(text: "Library (empty)")
        accountVC.view.addSubview(lbl5)

        [lbl4, lbl5].forEach { lbl in
            lbl.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                lbl.centerXAnchor.constraint(equalTo: lbl.superview!.centerXAnchor),
                lbl.centerYAnchor.constraint(equalTo: lbl.superview!.centerYAnchor)
            ])
        }
        
        let lhsItems: [(TabItem, UIViewController)]
        let rhsItems: [(TabItem, UIViewController)]
        
        lhsItems = [
            (.home, homeVC),
            (.shorts, shortsVC)
        ]
        
        rhsItems = [
            (.subscriptions, subscriptionsVC),            
            (.library, accountVC)
        ]

        let customTab = CustomTabBarController(
            env: env,
            isTopBarVisible: isTopbarVisible,
            isBottombarVisible: isBottombarVisible,
            lhsItems: lhsItems,
            rhsItems: rhsItems
        )

        addChild(customTab)
        view.addSubview(customTab.view)
        customTab.view.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            customTab.view.topAnchor.constraint(equalTo: view.topAnchor),
            customTab.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            customTab.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            customTab.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        customTab.didMove(toParent: self)
    }

    private func makeCenteredLabel(text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        l.textColor = .label
        return l
    }
}
