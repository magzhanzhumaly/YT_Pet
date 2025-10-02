import UIKit
import Combine

final class YouTubeTopBarViewController: UIViewController {
    
    var isTopbarVisible: Bool
    var isBottombarVisible: Bool
    
    private let env: AppEnvironment
    private var bag = Set<AnyCancellable>()
    private let vm = YTTopBarViewModel()
    private let recScroll = UIScrollView()
    private let recStack = UIStackView()
    private var recButtons: [Category: UIButton] = [:]
    
    let tableView = UITableView(frame: .zero, style: .plain)
    private var filteredVideos: [Video] = []
    
    private enum CellID {
        static let firstComposite = "FirstCompositeCell"
        static let video = "VideoCell"
    }
    
    override func viewDidAppear(_ animated: Bool) {
        env.isTopbarVisible = true
        env.isBottombarVisible = true
    }
    
    let shortVM: ShortsViewModel
    
    init(
        env: AppEnvironment,
        shortVM: ShortsViewModel,
        isTopbarVisible: Bool,
        isBottombarVisible: Bool
    ) {
        self.isTopbarVisible = isTopbarVisible
        self.isBottombarVisible = isBottombarVisible
        self.env = env
        self.shortVM = shortVM
        
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        env.$isTopbarVisible
            .receive(on: DispatchQueue.main)
            .sink { [weak self] visible in
                self?.customTabsController?.setTopbarVisible(visible, animated: true)
            }
            .store(in: &bag)
        
        env.$themeAccent
            .receive(on: DispatchQueue.main)
            .sink { [weak self] color in
                self?.view.tintColor = color
            }
            .store(in: &bag)
        
        
        setUpLayout()
        
        filteredVideos = videos.filter { vm.selectedCategory == .all || $0.categories.contains(vm.selectedCategory) }
        tableView.reloadData()
        
        vm.$selectedCategory
            .receive(on: DispatchQueue.main)
            .sink { [weak self] sel in
                guard let self = self else { return }
                self.updateRecommendationSelection(sel)
                self.filteredVideos = self.videos.filter { sel == .all || $0.categories.contains(sel) }
                self.tableView.reloadData()
                if !self.filteredVideos.isEmpty {
                    self.tableView.setContentOffset(.zero, animated: true)
                }
            }
            .store(in: &bag)
    }
    
    private func setUpLayout() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.separatorStyle = .none
        tableView.estimatedRowHeight = 320
        tableView.rowHeight = UITableView.automaticDimension
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        tableView.register(FirstCompositeCell.self, forCellReuseIdentifier: CellID.firstComposite)
        tableView.register(VideoCell.self, forCellReuseIdentifier: CellID.video)
    }
    
    private final class ChipsHeaderView: UIView {
        private let recScroll = UIScrollView()
        private let recStack = UIStackView()
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            translatesAutoresizingMaskIntoConstraints = false
            backgroundColor = .systemBackground
            
            // Container stack
            let container = UIStackView()
            container.axis = .vertical
            container.spacing = 0
            container.translatesAutoresizingMaskIntoConstraints = false
            addSubview(container)
            NSLayoutConstraint.activate([
                container.leadingAnchor.constraint(equalTo: leadingAnchor),
                container.trailingAnchor.constraint(equalTo: trailingAnchor),
                container.topAnchor.constraint(equalTo: topAnchor),
                container.bottomAnchor.constraint(equalTo: bottomAnchor)
            ])
            
            recScroll.contentInsetAdjustmentBehavior = .never
            
            heightAnchor.constraint(equalToConstant: 56).isActive = true
            
            recScroll.translatesAutoresizingMaskIntoConstraints = false
            recScroll.showsHorizontalScrollIndicator = false
            recScroll.alwaysBounceHorizontal = true
            
            recStack.axis = .horizontal
            recStack.alignment = .fill
            recStack.distribution = .fill
            recStack.spacing = 8
            recStack.translatesAutoresizingMaskIntoConstraints = false
            
            recScroll.addSubview(recStack)
            let topPad = UIView()
            topPad.translatesAutoresizingMaskIntoConstraints = false
            let bottomPad = UIView()
            bottomPad.translatesAutoresizingMaskIntoConstraints = false
            container.addArrangedSubview(topPad)
            container.addArrangedSubview(recScroll)
            container.addArrangedSubview(bottomPad)
            topPad.heightAnchor.constraint(equalToConstant: 12).isActive = true
            bottomPad.heightAnchor.constraint(equalToConstant: 12).isActive = true
            
            NSLayoutConstraint.activate([
                recStack.topAnchor.constraint(equalTo: recScroll.contentLayoutGuide.topAnchor),
                recStack.bottomAnchor.constraint(equalTo: recScroll.contentLayoutGuide.bottomAnchor),
                recStack.leadingAnchor.constraint(equalTo: recScroll.contentLayoutGuide.leadingAnchor),
                recStack.trailingAnchor.constraint(equalTo: recScroll.contentLayoutGuide.trailingAnchor),
                
                recStack.heightAnchor.constraint(equalTo: recScroll.frameLayoutGuide.heightAnchor),
                recScroll.heightAnchor.constraint(equalToConstant: 32)
            ])
        }
        
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
        
        func configure(exploreTarget: Any,
                       exploreAction: Selector,
                       categories: [Category],
                       selected: Category,
                       storeButtons: inout [Category: UIButton]) {
            
            recScroll.contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
            recScroll.scrollIndicatorInsets = recScroll.contentInset
            
            recStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
            
            let btn = UIButton(type: .system)
            var cfg = UIButton.Configuration.plain()
            cfg.image = UIImage.compass
            cfg.attributedTitle = AttributedString("Explore")
            cfg.attributedTitle?.foregroundColor = .black
            cfg.attributedTitle?.font = UIFont.roboto(.roboto500, size: 14)
            cfg.imagePlacement = .leading
            cfg.imagePadding = 8
            
            
            cfg.contentInsets = .init(top: 6, leading: 8, bottom: 6, trailing: 8)
            cfg.background.backgroundColor = .secondarySystemBackground
            cfg.cornerStyle = .fixed
            btn.configuration = cfg
            btn.addTarget(exploreTarget, action: exploreAction, for: .touchUpInside)
            btn.heightAnchor.constraint(greaterThanOrEqualToConstant: 32).isActive = true
            recStack.addArrangedSubview(btn)
            
            
            let vlineStackView = UIStackView()
            vlineStackView.translatesAutoresizingMaskIntoConstraints = false
            vlineStackView.axis = .vertical
            vlineStackView.spacing = 0
            vlineStackView.alignment = .center
            vlineStackView.distribution = .equalCentering
            
            let upperView = UIView()
            upperView.translatesAutoresizingMaskIntoConstraints = false
            upperView.backgroundColor = .clear
            
            let lowerView = UIView()
            lowerView.backgroundColor = .clear
            lowerView.translatesAutoresizingMaskIntoConstraints = false
            
            let middleView = UIView()
            middleView.backgroundColor = UIColor.fromHex("CECECE")
            middleView.heightAnchor.constraint(equalToConstant: 20).isActive = true
            middleView.widthAnchor.constraint(equalToConstant: 1).isActive = true
            
            middleView.translatesAutoresizingMaskIntoConstraints = false
            
            vlineStackView.addArrangedSubview(upperView)
            vlineStackView.addArrangedSubview(middleView)
            vlineStackView.addArrangedSubview(lowerView)
            
            vlineStackView.heightAnchor.constraint(equalToConstant: 10).isActive = true
            vlineStackView.widthAnchor.constraint(equalToConstant: 1).isActive = true
            
            recStack.addArrangedSubview(vlineStackView)
            
            storeButtons.removeAll()
            
            for (idx, rec) in categories.enumerated() {
                let b = UIButton(type: .system)
                b.translatesAutoresizingMaskIntoConstraints = false
                b.setTitle(rec.title, for: .normal)
                b.titleLabel?.font = UIFont.roboto(.roboto400, size: 12)
                b.contentEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12)
                b.layer.cornerRadius = 15
                b.layer.borderColor = UIColor.fromHex("CECECE").cgColor
                b.layer.borderWidth = 1
                if rec == selected {
                    b.backgroundColor = UIColor.fromHex("3B3B3B")
                    b.setTitleColor(.white, for: .normal)
                } else {
                    b.backgroundColor = UIColor.fromHex("ECECEC")
                    b.setTitleColor(.black, for: .normal)
                }
                b.tag = idx
                recStack.addArrangedSubview(b)
                storeButtons[rec] = b
            }
        }
    }
    
    
    final class FirstCompositeCell: UITableViewCell {
        private let chipsHeader = ChipsHeaderView()
        
        var onSelectShort: ((Video) -> Void)?
        private let container = UIStackView()
        private let videoView = VideoCellContent()
        private let shortsSection = ShortsSectionView()
        
        override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
            super.init(style: style, reuseIdentifier: reuseIdentifier)
            selectionStyle = .none
            
            container.axis = .vertical
            container.spacing = 0
            container.translatesAutoresizingMaskIntoConstraints = false
            
            contentView.addSubview(container)
            
            container.addArrangedSubview(chipsHeader)
            container.addArrangedSubview(videoView)
            container.addArrangedSubview(shortsSection)
            
            NSLayoutConstraint.activate([
                container.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
                container.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
                container.topAnchor.constraint(equalTo: contentView.topAnchor),
                container.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
            ])
            
            shortsSection.delegate = self
        }
        
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
        
        func configure(firstVideo: Video?, shorts: [Video], owner: YouTubeTopBarViewController) {
            chipsHeader.configure(exploreTarget: owner,
                                  exploreAction: #selector(owner.exploreTapped),
                                  categories: Category.allCases,
                                  selected: owner.vm.selectedCategory,
                                  storeButtons: &owner.recButtons)
            
            for (idx, rec) in Category.allCases.enumerated() {
                if let b = owner.recButtons[rec] {
                    b.tag = idx
                    b.removeTarget(nil, action: nil, for: .allEvents)
                    b.addTarget(owner, action: #selector(owner.recTapped(_:)), for: .touchUpInside)
                    b.heightAnchor.constraint(equalToConstant: 32).isActive = true
                }
            }
            
            if let v = firstVideo {
                videoView.isHidden = false
                videoView.configure(with: v)
            } else {
                videoView.isHidden = true
            }
            
            if firstVideo != nil, !shorts.isEmpty {
                shortsSection.isHidden = false
                shortsSection.configure(shorts: shorts)
            } else {
                shortsSection.isHidden = true
            }
        }
    }
    
    final class VideoCell: UITableViewCell {
        private let content = VideoCellContent()
        override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
            super.init(style: style, reuseIdentifier: reuseIdentifier)
            selectionStyle = .none
            contentView.addSubview(content)
            content.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                content.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
                content.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
                content.topAnchor.constraint(equalTo: contentView.topAnchor),
                content.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
            ])
        }
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
        func configure(video: Video) { content.configure(with: video) }
    }
    
    private final class VideoCellContent: UIView {
        private let thumbnail = UIImageView()
        private let threeDots = UIButton(type: .system)
        private let titleLabel = UILabel()
        private let viewsLabel = UILabel()
        private let avatar = UIImageView()
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            translatesAutoresizingMaskIntoConstraints = false
            
            thumbnail.contentMode = .scaleAspectFill
            thumbnail.clipsToBounds = true
            thumbnail.translatesAutoresizingMaskIntoConstraints = false
            
            threeDots.setImage(.threeDots, for: .normal)
            threeDots.tintColor = .black
            threeDots.translatesAutoresizingMaskIntoConstraints = false
            
            titleLabel.font = UIFont.roboto(.roboto500, size: 14)
            titleLabel.textColor = .black
            titleLabel.numberOfLines = 2
            titleLabel.translatesAutoresizingMaskIntoConstraints = false
            
            viewsLabel.font = UIFont.roboto(.roboto500, size: 12)
            viewsLabel.textColor = .fromHex("6C6C6C")
            viewsLabel.translatesAutoresizingMaskIntoConstraints = false
            
            avatar.contentMode = .scaleAspectFill
            avatar.clipsToBounds = true
            avatar.layer.cornerRadius = 18
            avatar.translatesAutoresizingMaskIntoConstraints = false
            
            addSubview(thumbnail)
            addSubview(threeDots)
            addSubview(titleLabel)
            addSubview(viewsLabel)
            addSubview(avatar)
            
            NSLayoutConstraint.activate([
                heightAnchor.constraint(greaterThanOrEqualToConstant: 303),
                
                thumbnail.leadingAnchor.constraint(equalTo: leadingAnchor),
                thumbnail.topAnchor.constraint(equalTo: topAnchor),
                thumbnail.trailingAnchor.constraint(equalTo: trailingAnchor),
                thumbnail.heightAnchor.constraint(equalToConstant: 215),
                
                avatar.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
                avatar.topAnchor.constraint(equalTo: thumbnail.bottomAnchor, constant: 14),
                avatar.heightAnchor.constraint(equalToConstant: 36),
                avatar.widthAnchor.constraint(equalToConstant: 36),
                
                threeDots.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
                threeDots.topAnchor.constraint(equalTo: avatar.topAnchor),
                
                titleLabel.topAnchor.constraint(equalTo: avatar.topAnchor),
                titleLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 12),
                titleLabel.trailingAnchor.constraint(equalTo: threeDots.trailingAnchor),
                
                viewsLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
                viewsLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
                viewsLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            ])
        }
        
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
        
        func configure(with video: Video) {
            thumbnail.image = video.thumbnailImage
            titleLabel.text = video.title
            viewsLabel.text = "\(formatNumber(video.views, shorten: true)) views"
            avatar.image = video.thumbnailImage
        }
    }
    
    protocol ShortsSectionViewDelegate: AnyObject {
        func shortsSectionView(_ view: ShortsSectionView, didSelect video: Video)
    }
    
    final class ShortsSectionView: UIView, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
        
        weak var delegate: ShortsSectionViewDelegate?
        
        private let topSep = UIView()
        private let bottomSep = UIView()
        private let logo = UIImageView()
        private let titleLabel = UILabel()
        private let betaLabel = UILabel()
        private let collection: UICollectionView
        
        private var shorts: [Video] = []
        
        override init(frame: CGRect) {
            let layout = UICollectionViewFlowLayout()
            layout.scrollDirection = .horizontal
            layout.minimumLineSpacing = 12
            layout.minimumInteritemSpacing = 12
            collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
            super.init(frame: frame)
            translatesAutoresizingMaskIntoConstraints = false
            
            topSep.backgroundColor = UIColor.fromHex("ECECEC")
            bottomSep.backgroundColor = UIColor.fromHex("ECECEC")
            [topSep, bottomSep].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
            
            logo.image = .ytShortsLogo
            logo.contentMode = .scaleAspectFit
            logo.translatesAutoresizingMaskIntoConstraints = false
            
            titleLabel.text = "Shorts"
            titleLabel.font = UIFont.roboto(.roboto500, size: 16)
            titleLabel.textColor = .black
            titleLabel.translatesAutoresizingMaskIntoConstraints = false
            
            betaLabel.text = "BETA"
            betaLabel.font = UIFont.roboto(.roboto400, size: 10)
            betaLabel.textColor = .fromHex("9D9D9D")
            betaLabel.translatesAutoresizingMaskIntoConstraints = false
            
            collection.translatesAutoresizingMaskIntoConstraints = false
            collection.showsHorizontalScrollIndicator = false
            collection.backgroundColor = .clear
            collection.dataSource = self
            collection.delegate = self
            collection.register(ShortItemCell.self, forCellWithReuseIdentifier: ShortItemCell.reuseID)
            
            addSubview(topSep)
            addSubview(bottomSep)
            addSubview(logo)
            addSubview(titleLabel)
            addSubview(betaLabel)
            addSubview(collection)
            
            NSLayoutConstraint.activate([
                heightAnchor.constraint(greaterThanOrEqualToConstant: 327 + 12),
                
                topSep.heightAnchor.constraint(equalToConstant: 6),
                topSep.leadingAnchor.constraint(equalTo: leadingAnchor),
                topSep.trailingAnchor.constraint(equalTo: trailingAnchor),
                topSep.topAnchor.constraint(equalTo: topAnchor),
                
                bottomSep.heightAnchor.constraint(equalToConstant: 6),
                bottomSep.leadingAnchor.constraint(equalTo: leadingAnchor),
                bottomSep.trailingAnchor.constraint(equalTo: trailingAnchor),
                bottomSep.bottomAnchor.constraint(equalTo: bottomAnchor),
                
                logo.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
                logo.topAnchor.constraint(equalTo: topSep.bottomAnchor, constant: 14),
                
                titleLabel.leadingAnchor.constraint(equalTo: logo.trailingAnchor, constant: 8),
                titleLabel.centerYAnchor.constraint(equalTo: logo.centerYAnchor),
                
                betaLabel.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 4),
                betaLabel.topAnchor.constraint(equalTo: titleLabel.topAnchor),
                
                collection.leadingAnchor.constraint(equalTo: leadingAnchor),
                collection.trailingAnchor.constraint(equalTo: trailingAnchor),
                collection.topAnchor.constraint(equalTo: logo.bottomAnchor, constant: 14),
                collection.heightAnchor.constraint(equalToConstant: 250)
            ])
            
            collection.contentInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
            collection.scrollIndicatorInsets = collection.contentInset
        }
        
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
        
        func configure(shorts: [Video]) {
            self.shorts = shorts
            collection.reloadData()
        }
        
        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            return shorts.count
        }
        
        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ShortItemCell.reuseID, for: indexPath) as! ShortItemCell
            cell.configure(with: shorts[indexPath.item])
            return cell
        }
        
        func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
            let video = shorts[indexPath.item]
            delegate?.shortsSectionView(self, didSelect: video)
        }
        
        func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
            return CGSize(width: 150, height: 250)
        }
        
        func collectionView(_ collectionView: UICollectionView,
                            layout collectionViewLayout: UICollectionViewLayout,
                            insetForSectionAt section: Int) -> UIEdgeInsets {
            return .zero
        }
    }
    
    
    private final class ShortItemCell: UICollectionViewCell {
        static let reuseID = "ShortItemCell"
        private let imageView = UIImageView()
        private let titleLabel = UILabel()
        private let viewsLabel = UILabel()
        private let more = UIButton(type: .system)
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            contentView.clipsToBounds = true
            
            let container = UIView()
            container.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview(container)
            NSLayoutConstraint.activate([
                container.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
                container.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
                container.topAnchor.constraint(equalTo: contentView.topAnchor),
                container.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
            ])
            
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.translatesAutoresizingMaskIntoConstraints = false
            
            more.setImage(.threeDots, for: .normal)
            more.translatesAutoresizingMaskIntoConstraints = false
            more.tintColor = .white
            
            titleLabel.font = UIFont.roboto(.roboto500, size: 12)
            titleLabel.textColor = .white
            titleLabel.numberOfLines = 3
            titleLabel.translatesAutoresizingMaskIntoConstraints = false
            
            viewsLabel.font = UIFont.roboto(.roboto500, size: 10)
            viewsLabel.textColor = .white
            viewsLabel.translatesAutoresizingMaskIntoConstraints = false
            
            container.addSubview(imageView)
            container.addSubview(more)
            container.addSubview(titleLabel)
            container.addSubview(viewsLabel)
            
            NSLayoutConstraint.activate([
                imageView.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                imageView.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                imageView.topAnchor.constraint(equalTo: container.topAnchor),
                imageView.bottomAnchor.constraint(equalTo: container.bottomAnchor),
                
                more.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
                more.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -8),
                
                viewsLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 8),
                viewsLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -8),
                viewsLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -12),
                
                titleLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 8),
                titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -8),
                titleLabel.bottomAnchor.constraint(equalTo: viewsLabel.topAnchor, constant: -8)
            ])
        }
        
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
        
        func configure(with video: Video) {
            imageView.image = video.thumbnailImage
            titleLabel.text = video.title
            viewsLabel.text = "\(formatNumber(video.views, shorten: true)) views"
        }
    }
    
    lazy var videos = defaultVideos.filter {
        !$0.isShort && vm.selectedCategory == .all || $0.categories.contains(vm.selectedCategory)
    }
    
    lazy var shorts = defaultVideos.filter {
        $0.isShort && vm.selectedCategory == .all || $0.categories.contains(vm.selectedCategory)
    }
    
    @objc private func exploreTapped() {
        vm.handle(.exploreTapped)
    }
    
    private func makeRecButton(for rec: Category) -> UIButton {
        let b = UIButton(type: .system)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.setTitle(rec.title, for: .normal)
        b.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        b.contentEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12)
        
        b.layer.cornerRadius = 15
        
        b.layer.borderColor = UIColor.fromHex("CECECE").cgColor
        b.layer.borderWidth = 1
        
        b.titleLabel?.font = UIFont.roboto(.roboto400, size: 12)
        
        b.addTarget(self, action: #selector(recTapped(_:)), for: .touchUpInside)
        updateRecButton(b, selected: rec == vm.selectedCategory)
        return b
    }
    
    private func updateRecButton(_ b: UIButton, selected: Bool) {
        if selected {
            b.backgroundColor = UIColor.fromHex("3B3B3B")
            b.setTitleColor(.white, for: .normal)
        } else {
            b.backgroundColor = UIColor.fromHex("ECECEC")
            b.setTitleColor(.black, for: .normal)
        }
    }
    
    @objc private func recTapped(_ sender: UIButton) {
        let idx = sender.tag
        guard idx >= 0 && idx < Category.allCases.count else { return }
        let rec = Category.allCases[idx]
        vm.handle(.select(rec))
    }
    
    private func updateRecommendationSelection(_ sel: Category) {
        for rec in Category.allCases {
            if let b = recButtons[rec] {
                updateRecButton(b, selected: rec == sel)
            }
        }
    }
}


extension YouTubeTopBarViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let count = filteredVideos.count
        return (count == 0) ? 1 : count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let filteredShorts = shorts.filter { vm.selectedCategory == .all || $0.categories.contains(vm.selectedCategory) }
        
        if indexPath.row == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: CellID.firstComposite, for: indexPath) as! FirstCompositeCell
            let first: Video? = filteredVideos.first
            cell.configure(firstVideo: first,
                           shorts: (first == nil) ? [] : filteredShorts,
                           owner: self)
            
            cell.onSelectShort = { [weak self] video in
                guard let self = self else { return }
                self.shortVM.video = video
                self.env.selectedTab = .shorts
            }
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: CellID.video, for: indexPath) as! VideoCell
            cell.configure(video: filteredVideos[indexPath.row])
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("indexpath: \(indexPath)")
    }
}

extension YouTubeTopBarViewController.FirstCompositeCell: YouTubeTopBarViewController.ShortsSectionViewDelegate {
    func shortsSectionView(_ view: YouTubeTopBarViewController.ShortsSectionView, didSelect video: Video) {
        onSelectShort?(video)
    }
}
