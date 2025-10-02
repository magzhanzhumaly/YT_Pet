import UIKit

final class BottomTabBarView: UIView {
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
