import UIKit

final class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground


        let homeVC = YouTubeTopBarViewController()// DemoViewController(text: "Home", background: .systemGray6)

        let shortsVC = UIViewController()
        shortsVC.view.backgroundColor = .systemYellow
        let lbl2 = makeCenteredLabel(text: "Shorts (empty)")
        shortsVC.view.addSubview(lbl2)

        let vc3 = UIViewController()
        vc3.view.backgroundColor = .systemBlue
        let lbl3 = makeCenteredLabel(text: "Create (empty)")
        vc3.view.addSubview(lbl3)

        let vc4 = UIViewController()
        vc4.view.backgroundColor = .systemGreen
        let lbl4 = makeCenteredLabel(text: "Subs (empty)")
        vc4.view.addSubview(lbl4)

        let vc5 = UIViewController()
        vc5.view.backgroundColor = .systemPurple
        let lbl5 = makeCenteredLabel(text: "Library (empty)")
        vc5.view.addSubview(lbl5)

        // layout the labels (center)
        [lbl2, lbl3, lbl4, lbl5].forEach { lbl in
            lbl.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                lbl.centerXAnchor.constraint(equalTo: lbl.superview!.centerXAnchor),
                lbl.centerYAnchor.constraint(equalTo: lbl.superview!.centerYAnchor)
            ])
        }
        
        let lhsItems: [(TabItem, UIViewController)]
        let rhsItems: [(TabItem, UIViewController)]
        
        lhsItems = [(.home, homeVC), (.shorts, shortsVC)]
        rhsItems = [(.subscriptions, vc4), (.library, vc5)]

        // 3) Put them into the custom tab controller
        let viewControllers: [UIViewController] = [homeVC, shortsVC, vc3, vc4, vc5]
        let customTab = CustomTabBarController(lhsItems: lhsItems, rhsItems: rhsItems)

        // 4) Add customTab as a child view controller (embed)
        addChild(customTab)
        view.addSubview(customTab.view)
        customTab.view.translatesAutoresizingMaskIntoConstraints = false

        // pin to edges so the custom tab controller fills this ViewController's view
        NSLayoutConstraint.activate([
            customTab.view.topAnchor.constraint(equalTo: view.topAnchor),
            customTab.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            customTab.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            customTab.view.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        customTab.didMove(toParent: self)

        // Now the first tab (Home) will be shown automatically (CustomTabBarController does initial selection)
    }

    // Small helper to produce centered label for placeholder VCs
    private func makeCenteredLabel(text: String) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        l.textColor = .label
        return l
    }
}
