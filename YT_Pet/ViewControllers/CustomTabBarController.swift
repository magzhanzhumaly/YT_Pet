import UIKit
import Combine

final class CustomTabBarController: UIViewController {
    private(set) var isTopbarVisible: Bool
    private(set) var isBottombarVisible: Bool
    
    private let lhsItems: [(TabItem, UIViewController)]
    private let rhsItems: [(TabItem, UIViewController)]
    
    private let bottomBar: BottomTabBarView
    private let contentView = UIView()
    
    private var topToTopConstraint: NSLayoutConstraint!
    private var topToSafeAreaConstraint: NSLayoutConstraint!
    
    private var env: AppEnvironment
    private var currentViewController: UIViewController?
    
    private var bag = Set<AnyCancellable>()

    let rootStackView: UIStackView = UIStackView()
    
    init(env: AppEnvironment, isTopBarVisible: Bool, isBottombarVisible: Bool, lhsItems: [(TabItem, UIViewController)], rhsItems: [(TabItem, UIViewController)]) {
        self.lhsItems = lhsItems
        self.rhsItems = rhsItems
        
        self.env = env
        self.isTopbarVisible = isTopBarVisible
        self.isBottombarVisible = isBottombarVisible
        
        self.bottomBar = BottomTabBarView(lhsItems: lhsItems, rhsItems: rhsItems)
        
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { fatalError("not supported") }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        setupSubviews()

        bottomBar.didSelectIndex = { [weak self] idx in
            guard let self = self else { return }
            let item: TabItem = (idx < self.lhsItems.count) ? self.lhsItems[idx].0 : self.rhsItems[idx - self.lhsItems.count].0
            self.env.selectedTab = item
        }

        env.$selectedTab
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] tab in
                self?.switchTo(tab: tab)
            }
            .store(in: &bag)

        switchTo(tab: env.selectedTab, animated: false)
    }
    
    
    private func setupSubviews() {
        view.backgroundColor = .systemBackground

        rootStackView.axis = .vertical
        rootStackView.spacing = 0
        rootStackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(rootStackView)

        NSLayoutConstraint.activate([
            rootStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            rootStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            rootStackView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])

        topToTopConstraint = rootStackView.topAnchor.constraint(equalTo: view.topAnchor)
        topToSafeAreaConstraint = rootStackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor)

        if env.selectedTab == .shorts {
            topToTopConstraint.isActive = true
            topToSafeAreaConstraint.isActive = false
        } else {
            topToTopConstraint.isActive = false
            topToSafeAreaConstraint.isActive = true
        }

        [telecastButton, notificationsButton, searchButton, accountButton].forEach { btn in
            NSLayoutConstraint.activate([
                btn.widthAnchor.constraint(greaterThanOrEqualToConstant: 24),
                btn.heightAnchor.constraint(greaterThanOrEqualToConstant: 24)
            ])
        }
        contentView.translatesAutoresizingMaskIntoConstraints = false
        bottomBar.translatesAutoresizingMaskIntoConstraints = false
        
        rootStackView.addArrangedSubview(topBarStackView)
        rootStackView.addArrangedSubview(contentView)
        rootStackView.addArrangedSubview(bottomBar)
        
        topBarStackView.isHidden = !isTopbarVisible
        bottomBar.isHidden = !isBottombarVisible
    }
    
    func setTopbarVisible(_ visible: Bool, animated: Bool = true) {
        guard visible != isTopbarVisible else { return }
        isTopbarVisible = visible
        let apply = {
            self.topBarStackView.isHidden = !visible
            self.view.layoutIfNeeded()
        }
        if animated {
            UIView.animate(withDuration: 0.2, animations: apply)
        } else {
            apply()
        }
    }

    func setBottombarVisible(_ visible: Bool, animated: Bool = true) {
        guard visible != isBottombarVisible else { return }
        isBottombarVisible = visible
        let apply = {
            self.bottomBar.isHidden = !visible
            self.view.layoutIfNeeded()
        }
        if animated {
            UIView.animate(withDuration: 0.2, animations: apply)
        } else {
            apply()
        }
    }
    
    private lazy var topBar: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.backgroundColor = .systemBackground
        return v
    }()

    private lazy var logoImageView: UIImageView = {
        let iv = UIImageView(image: .ytLogoWTitle)
        iv.widthAnchor.constraint(equalToConstant: 90).isActive = true
        iv.heightAnchor.constraint(equalToConstant: 20).isActive = true
        return iv
    }()

    private lazy var telecastButton: UIButton = makeButton(image: UIImage.telecastTopBar)
    private lazy var searchButton: UIButton = makeButton(image: UIImage.magnifyingGlassTopBar)
    private lazy var notificationsButton: UIButton = makeButton(image: UIImage.notificationsTopBar)
    private lazy var accountButton: UIButton = makeButton(image: UIImage.avatar, isAvatar: true)

    private lazy var rightStack: UIStackView = {
        let sv = UIStackView(arrangedSubviews: [telecastButton, notificationsButton, searchButton, accountButton])
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.axis = .horizontal
        sv.alignment = .center
        sv.spacing = 12
        sv.distribution = .equalSpacing
        return sv
    }()

    private lazy var topBarStackView: UIStackView = {
        let sv = UIStackView(arrangedSubviews: [logoImageView, UIView(), rightStack])
        sv.isLayoutMarginsRelativeArrangement = true
        
        if #available(iOS 11.0, *) {
            sv.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 10, leading: 12, bottom: 10, trailing: 10)
        } else {
            sv.layoutMargins = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 10)
        }
        
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.axis = .horizontal
        sv.alignment = .center
        sv.spacing = 8
        return sv
    }()

    private func setupActions() {
        telecastButton.addTarget(self, action: #selector(didTapTelecast), for: .touchUpInside)
        searchButton.addTarget(self, action: #selector(didTapSearch), for: .touchUpInside)
        notificationsButton.addTarget(self, action: #selector(didTapNotifications), for: .touchUpInside)
        accountButton.addTarget(self, action: #selector(didTapAccount), for: .touchUpInside)
    }

    private func makeButton(image: UIImage, isAvatar: Bool = false) -> UIButton {
        let btn = UIButton(type: .custom)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.adjustsImageWhenHighlighted = false
        btn.contentEdgeInsets = .zero
        btn.imageEdgeInsets = .zero
        btn.contentHorizontalAlignment = .fill
        btn.contentVerticalAlignment = .fill

        NSLayoutConstraint.activate([
            btn.widthAnchor.constraint(equalToConstant: 24),
            btn.heightAnchor.constraint(equalToConstant: 24)
        ])

        let img = image.withRenderingMode(.alwaysOriginal)
        btn.setImage(img, for: .normal)

        if let iv = btn.imageView {
            iv.translatesAutoresizingMaskIntoConstraints = false
            iv.contentMode = .scaleAspectFill
            iv.clipsToBounds = true

            NSLayoutConstraint.activate([
                iv.topAnchor.constraint(equalTo: btn.topAnchor),
                iv.bottomAnchor.constraint(equalTo: btn.bottomAnchor),
                iv.leadingAnchor.constraint(equalTo: btn.leadingAnchor),
                iv.trailingAnchor.constraint(equalTo: btn.trailingAnchor)
            ])
        }

        if isAvatar {
            btn.layer.cornerRadius = 12
            btn.clipsToBounds = true
        }

        return btn
    }

    @objc private func didTapTelecast() {
        print("Search tapped")
        let alert = UIAlertController(title: "Telecast", message: "Telecast tapped", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func didTapSearch() {
        print("Search tapped")
        let alert = UIAlertController(title: "Search", message: "Search tapped", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func didTapCreate() {
        print("Create tapped")
        let alert = UIAlertController(title: "Create", message: "Create tapped", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func didTapNotifications() {
        print("Notifications tapped")
        let alert = UIAlertController(title: "Notifications", message: "Notifications tapped", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func didTapAccount() {
        print("Account tapped")
        let alert = UIAlertController(title: "Account", message: "Account tapped", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    private func switchTo(tab: TabItem, animated: Bool = true) {
        let allItems = lhsItems + rhsItems
        guard let index = allItems.firstIndex(where: { $0.0 == tab }) else { return }
        let toVC = allItems[index].1
        if currentViewController === toVC { return }

        addChild(toVC)
        toVC.view.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(toVC.view)
        NSLayoutConstraint.activate([
            toVC.view.topAnchor.constraint(equalTo: contentView.topAnchor),
            toVC.view.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            toVC.view.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            toVC.view.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])

        let oldVC = currentViewController
        currentViewController = toVC

        if let old = oldVC {
            if animated {
                toVC.view.alpha = 0
                UIView.animate(withDuration: 0.2, animations: {
                    toVC.view.alpha = 1
                    old.view.alpha = 0
                }, completion: { _ in
                    old.willMove(toParent: nil)
                    old.view.removeFromSuperview()
                    old.removeFromParent()
                    toVC.didMove(toParent: self)
                })
            } else {
                old.willMove(toParent: nil)
                old.view.removeFromSuperview()
                old.removeFromParent()
                toVC.didMove(toParent: self)
            }
        } else {
            toVC.didMove(toParent: self)
        }

        bottomBar.selectIndex(index)

        if tab == .shorts {
            setTopbarVisible(false, animated: true)
            setBottombarVisible(false, animated: true)
            topToSafeAreaConstraint.isActive = false
            topToTopConstraint.isActive = true
        } else {
            setTopbarVisible(true, animated: true)
            setBottombarVisible(true, animated: true)
            topToTopConstraint.isActive = false
            topToSafeAreaConstraint.isActive = true
        }
        UIView.animate(withDuration: 0.2) {
            self.view.layoutIfNeeded()
        }
    }
}



