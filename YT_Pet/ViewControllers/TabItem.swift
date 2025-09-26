import UIKit

// MARK: - Model: Tab Item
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
            return UIImage(resource: .subscriptionsTabActive)
        case .library:
            return UIImage(resource: .libraryTabActive)
        }
    }
}

// MARK: - Custom Bottom Tab Bar View
final class BottomTabBarView: UIView {
    // callback
    var didSelectIndex: ((Int) -> Void)?

    private let lhsItems: [(TabItem, UIViewController)]
    private let rhsItems: [(TabItem, UIViewController)]
    
    private(set) var selectedTab = TabItem.home

    private let leftStack = UIStackView()
    private let rightStack = UIStackView()

    private let fullStack = UIStackView()
    
    private var selectedIndex: Int = 0
    
    init(lhsItems: [(TabItem, UIViewController)], rhsItems: [(TabItem, UIViewController)]) {
        self.lhsItems = lhsItems
        self.rhsItems = rhsItems

        super.init(frame: .zero)
        setupView()
    }

    
    @objc private func plusButtonTapped() {
        print("plus button tapped")
    }
    
    required init?(coder: NSCoder) { fatalError("not supported") }

    private func setupView() {
        backgroundColor = .systemBackground
        translatesAutoresizingMaskIntoConstraints = false

        fullStack.translatesAutoresizingMaskIntoConstraints = false
        fullStack.axis = .horizontal
        fullStack.distribution = .fill
        fullStack.alignment = .center
        fullStack.spacing = 24

        let myStack = UIStackView()
        myStack.translatesAutoresizingMaskIntoConstraints = false
        myStack.axis = .vertical
        myStack.spacing = 7

        addSubview(myStack)

        NSLayoutConstraint.activate([
            myStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            myStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            myStack.topAnchor.constraint(equalTo: topAnchor),
            myStack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        let tabSeparator = UIView()
        tabSeparator.backgroundColor = UIColor(red: 236/255, green: 236/255, blue: 236/255, alpha: 1)
        tabSeparator.heightAnchor.constraint(equalToConstant: 2).isActive = true

        myStack.addArrangedSubview(tabSeparator)
        myStack.addArrangedSubview(fullStack)
        fullStack.heightAnchor.constraint(equalToConstant: 56).isActive = true

        let bottomSpacer = UIView()
        bottomSpacer.backgroundColor = .clear
        bottomSpacer.translatesAutoresizingMaskIntoConstraints = false
        bottomSpacer.heightAnchor.constraint(equalToConstant: 10).isActive = true

        myStack.addArrangedSubview(bottomSpacer)
        // Ensure the bar itself has a minimum height (separator 2 + content 56 + bottom spacer 10 = 68)
        self.heightAnchor.constraint(greaterThanOrEqualToConstant: 68).isActive = true

        // Container views for left and right stacks
        let leftContainer = UIView()
        leftContainer.translatesAutoresizingMaskIntoConstraints = false
        leftStack.translatesAutoresizingMaskIntoConstraints = false
        leftStack.axis = .horizontal
        leftStack.distribution = .fillEqually
        leftStack.alignment = .fill
        leftContainer.addSubview(leftStack)
        NSLayoutConstraint.activate([
            leftStack.topAnchor.constraint(equalTo: leftContainer.topAnchor),
            leftStack.bottomAnchor.constraint(equalTo: leftContainer.bottomAnchor),
            leftStack.leadingAnchor.constraint(equalTo: leftContainer.leadingAnchor),
            leftStack.trailingAnchor.constraint(equalTo: leftContainer.trailingAnchor),
            leftStack.heightAnchor.constraint(equalToConstant: 56)
        ])
        leftContainer.isUserInteractionEnabled = true
        leftContainer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        leftContainer.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        let rightContainer = UIView()
        rightContainer.translatesAutoresizingMaskIntoConstraints = false
        rightStack.translatesAutoresizingMaskIntoConstraints = false
        rightStack.axis = .horizontal
        rightStack.distribution = .fillEqually
        rightStack.alignment = .fill
        rightContainer.addSubview(rightStack)
        NSLayoutConstraint.activate([
            rightStack.topAnchor.constraint(equalTo: rightContainer.topAnchor),
            rightStack.bottomAnchor.constraint(equalTo: rightContainer.bottomAnchor),
            rightStack.leadingAnchor.constraint(equalTo: rightContainer.leadingAnchor),
            rightStack.trailingAnchor.constraint(equalTo: rightContainer.trailingAnchor),
            rightStack.heightAnchor.constraint(equalToConstant: 56)
        ])
        rightContainer.isUserInteractionEnabled = true
        rightContainer.setContentHuggingPriority(.defaultLow, for: .horizontal)
        rightContainer.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        // Plus Button
        let plusButton = UIButton()
        plusButton.translatesAutoresizingMaskIntoConstraints = false
        plusButton.setImage(UIImage.plusTab, for: .normal)
        plusButton.widthAnchor.constraint(equalToConstant: 56).isActive = true
        plusButton.heightAnchor.constraint(equalToConstant: 56).isActive = true
        plusButton.isUserInteractionEnabled = true
        plusButton.addTarget(self, action: #selector(plusButtonTapped), for: .touchUpInside)

        // Add containers and plus button to fullStack
        fullStack.addArrangedSubview(leftContainer)
        fullStack.addArrangedSubview(plusButton)
        fullStack.addArrangedSubview(rightContainer)

        // Ensure stacks and containers accept touches as needed
        leftStack.isUserInteractionEnabled = true
        rightStack.isUserInteractionEnabled = true
        fullStack.isUserInteractionEnabled = true
        self.isUserInteractionEnabled = true

        // Center button stays fixed, sides expand equally
        plusButton.setContentHuggingPriority(.required, for: .horizontal)
        plusButton.setContentCompressionResistancePriority(.required, for: .horizontal)

        let equalWidth = leftContainer.widthAnchor.constraint(equalTo: rightContainer.widthAnchor)
        equalWidth.priority = .required
        equalWidth.isActive = true

        // Center plusButton vertically with fullStack
        plusButton.centerYAnchor.constraint(equalTo: fullStack.centerYAnchor).isActive = true

        // Add tab buttons to stacks
        for (i, item) in lhsItems.enumerated() {
            let btn = makeButton(item: item.0, tag: i)
            leftStack.addArrangedSubview(btn)
        }
        
        for (i, item) in rhsItems.enumerated() {
            let btn = makeButton(item: item.0, tag: i + lhsItems.count)
            rightStack.addArrangedSubview(btn)
        }

        selectIndex(0)

        layoutIfNeeded()
    }
    
    @objc private func buttonTapped(_ sender: UIButton) {
        print("buttonTapped tag=\(sender.tag)")
        selectIndex(sender.tag)
        print("hey")
        didSelectIndex?(sender.tag)
    }
    
    private func makeButton(item: TabItem, tag: Int) -> UIButton {
        let btn = UIButton(type: .system)
        btn.isUserInteractionEnabled = true
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.tag = tag
        btn.adjustsImageWhenHighlighted = false
        btn.accessibilityLabel = item.title
        btn.accessibilityTraits = .button

        btn.addTarget(self, action: #selector(buttonTapped(_:)), for: .touchUpInside)
        
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .center
        stack.distribution = .fill
        stack.spacing = 1
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.isUserInteractionEnabled = false

        let imageView = UIImageView()
        imageView.image = selectedTab == item ? item.activeIcon : item.inactiveIcon
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .label
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.setContentHuggingPriority(.required, for: .vertical)
        imageView.setContentCompressionResistancePriority(.required, for: .vertical)
        imageView.isUserInteractionEnabled = false

        let label = UILabel()
        label.text = item.title
        label.font = UIFont.roboto(.roboto400, size: 12)
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        label.translatesAutoresizingMaskIntoConstraints = false
        label.setContentHuggingPriority(.required, for: .vertical)
        label.setContentCompressionResistancePriority(.required, for: .vertical)
        label.isUserInteractionEnabled = false

        stack.addArrangedSubview(imageView)
        stack.addArrangedSubview(label)

        btn.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: btn.topAnchor),
            stack.bottomAnchor.constraint(equalTo: btn.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: btn.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: btn.trailingAnchor)
        ])

        btn.widthAnchor.constraint(greaterThanOrEqualToConstant: 70).isActive = true
        btn.heightAnchor.constraint(equalToConstant: 56).isActive = true
        btn.setContentCompressionResistancePriority(.required, for: .vertical)
        btn.setContentHuggingPriority(.defaultHigh, for: .vertical)
        btn.contentEdgeInsets = .zero

        imageView.tag = 101
        label.tag = 102

        return btn
    }
    
    func selectIndex(_ index: Int) {
        selectedIndex = index
        for (i, view) in leftStack.arrangedSubviews.enumerated() {
            if let btn = view as? UIButton { updateButton(btn, isSelected: i == selectedIndex) }
        }
        for (j, view) in rightStack.arrangedSubviews.enumerated() {
            if let btn = view as? UIButton { updateButton(btn, isSelected: (j + lhsItems.count) == selectedIndex) }
        }
    }
    
    private func updateButton(_ btn: UIButton, isSelected: Bool) {
        guard let imageView = btn.viewWithTag(101) as? UIImageView,
              let label = btn.viewWithTag(102) as? UILabel else { return }
        let idx = btn.tag
        let item: TabItem = (idx < lhsItems.count) ? lhsItems[idx].0 : rhsItems[idx - lhsItems.count].0
        imageView.image = isSelected ? item.activeIcon : item.inactiveIcon
        label.textColor = isSelected ? .label : .secondaryLabel
    }
}


// MARK: - Container: CustomTabBarController
final class CustomTabBarController: UIViewController {
    // Public API to set view controllers
    private let lhsItems: [(TabItem, UIViewController)]
    private let rhsItems: [(TabItem, UIViewController)]
    
    private let bottomBar: BottomTabBarView
    private let contentView = UIView()
    
    // state
    private var selectedTab: TabItem
    private var currentViewController: UIViewController?
    
    
    init(lhsItems: [(TabItem, UIViewController)], rhsItems: [(TabItem, UIViewController)]) {
        self.lhsItems = lhsItems
        self.rhsItems = rhsItems
        
        self.bottomBar = BottomTabBarView(lhsItems: lhsItems, rhsItems: rhsItems)
        self.selectedTab = .home
        
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) { fatalError("not supported") }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupSubviews()
        
        view.backgroundColor = .systemBackground
        setupLayout()
        
        bottomBar.didSelectIndex = { [weak self] idx in
            self?.setSelectedIndex(idx, animated: true)
        }
        setSelectedIndex(0, animated: false)
    }
    
    
    // MARK: - UI Elements

    private lazy var topBar: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        // Use system background so it adapts to light/dark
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

    private lazy var containerStack: UIStackView = {
        let sv = UIStackView(arrangedSubviews: [logoImageView, UIView(), rightStack])
        sv.translatesAutoresizingMaskIntoConstraints = false
        sv.axis = .horizontal
        sv.alignment = .center
        sv.spacing = 8
        return sv
    }()
    
    private func setupSubviews() {
        view.addSubview(topBar)
        topBar.addSubview(containerStack)

        // Pin topBar to safe area to support notch and status bar variations
        NSLayoutConstraint.activate([
            topBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            // fixed height similar to native nav bar; if you want flexible height, compute dynamically
            topBar.heightAnchor.constraint(equalToConstant: 44),

            containerStack.leadingAnchor.constraint(equalTo: topBar.layoutMarginsGuide.leadingAnchor),
            containerStack.trailingAnchor.constraint(equalTo: topBar.layoutMarginsGuide.trailingAnchor),
            containerStack.topAnchor.constraint(equalTo: topBar.topAnchor),
            containerStack.bottomAnchor.constraint(equalTo: topBar.bottomAnchor)
        ])

        // Make buttons consistent size (tap targets)
        [telecastButton, notificationsButton, searchButton, accountButton].forEach { btn in
            NSLayoutConstraint.activate([
                btn.widthAnchor.constraint(greaterThanOrEqualToConstant: 24),
                btn.heightAnchor.constraint(greaterThanOrEqualToConstant: 24)
            ])
        }
    }
    
    // MARK: - Setup


    private func setupActions() {
        telecastButton.addTarget(self, action: #selector(didTapTelecast), for: .touchUpInside)
        searchButton.addTarget(self, action: #selector(didTapSearch), for: .touchUpInside)
        notificationsButton.addTarget(self, action: #selector(didTapNotifications), for: .touchUpInside)
        accountButton.addTarget(self, action: #selector(didTapAccount), for: .touchUpInside)
    }

    // Helper to construct buttons with consistent style
    private func makeButton(image: UIImage, isAvatar: Bool = false) -> UIButton {
        let btn = UIButton(type: .custom)
        btn.translatesAutoresizingMaskIntoConstraints = false
        btn.adjustsImageWhenHighlighted = false
        btn.contentEdgeInsets = .zero
        btn.imageEdgeInsets = .zero
        btn.contentHorizontalAlignment = .fill
        btn.contentVerticalAlignment = .fill

        // Strict 24x24 box for the button itself
        NSLayoutConstraint.activate([
            btn.widthAnchor.constraint(equalToConstant: 24),
            btn.heightAnchor.constraint(equalToConstant: 24)
        ])

        // Use original rendering to avoid tinting
        let img = image.withRenderingMode(.alwaysOriginal)
        btn.setImage(img, for: .normal)

        // Make the image view fill and crop to the 24x24 box
        if let iv = btn.imageView {
            iv.translatesAutoresizingMaskIntoConstraints = false
            iv.contentMode = .scaleAspectFill
            iv.clipsToBounds = true

            // Pin imageView to button bounds (ensures true 24x24 crop)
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

    // MARK: - Actions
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

    
    private func setupLayout() {
        contentView.translatesAutoresizingMaskIntoConstraints = false
        bottomBar.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(contentView)
        view.addSubview(bottomBar)
        
        NSLayoutConstraint.activate([
            // contentView fills area above bottomBar's top
            contentView.topAnchor.constraint(equalTo: view.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: bottomBar.topAnchor),
            
            // bottomBar pinned to bottom safe area
            bottomBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomBar.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }
    
    func setSelectedIndex(_ index: Int, animated: Bool) {
        let total = lhsItems.count + rhsItems.count
        guard index >= 0 && index < total else { return }

        let toVC: UIViewController = {
            if index < lhsItems.count { return lhsItems[index].1 }
            else { return rhsItems[index - lhsItems.count].1 }
        }()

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
    }
}

// MARK: - Example child view controllers (for demo/test)
final class DemoViewController: UIViewController {
    private let labelText: String
    init(text: String, background: UIColor) {
        self.labelText = text
        super.init(nibName: nil, bundle: nil)
        view.backgroundColor = background
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        let lbl = UILabel()
        lbl.translatesAutoresizingMaskIntoConstraints = false
        lbl.text = labelText
        lbl.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        view.addSubview(lbl)
        NSLayoutConstraint.activate([
            lbl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            lbl.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}
 
