import UIKit
import Combine
import AVFoundation

final class ShortsViewController: UIViewController {
    @objc let backButton: UIButton = UIButton(type: .system)
    private let env: AppEnvironment
    private let vm: ShortsViewModel
    private var bag = Set<AnyCancellable>()

    private let playerView = PlayerView()
    private let rightActionsStack = UIStackView()
    private let titleLabel = UILabel()
    private let channelStack = UIStackView()
    private let subscribeButton = UIButton(type: .system)

    private var queuePlayer: AVQueuePlayer?
    private var playerLooper: AVPlayerLooper?

    private let overlayIcon = UIImageView()
    private var overlayWorkItem: DispatchWorkItem?

    private var isViewVisible = false
    private var pendingVideo: Video?

    init(env: AppEnvironment, vm: ShortsViewModel) {
        self.env = env
        self.vm = vm
        super.init(nibName: nil, bundle: nil)
    }

    convenience init(env: AppEnvironment, video: Video) {
        self.init(env: env, vm: ShortsViewModel(video: video))
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupSubviews()
        bind()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        env.isTopbarVisible = false
        env.isBottombarVisible = false
        isViewVisible = true
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        let video = pendingVideo ?? vm.video
        pendingVideo = nil
        startPlayback(with: video)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        isViewVisible = false
        stopPlayback()
        env.isTopbarVisible = true
        env.isBottombarVisible = true
    }

    private func bind() {
        vm.$video
            .receive(on: DispatchQueue.main)
            .sink { [weak self] newVideo in
                guard let self = self else { return }
                if self.isViewVisible {
                    self.startPlayback(with: newVideo)
                } else {
                    self.pendingVideo = newVideo
                }
            }
            .store(in: &bag)
    }

    private func setupSubviews() {
        backButton.translatesAutoresizingMaskIntoConstraints = false
        backButton.setImage(UIImage.backArrow.withRenderingMode(.alwaysOriginal), for: .normal)
        backButton.tintColor = .white
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)

        playerView.translatesAutoresizingMaskIntoConstraints = false
        playerView.playerLayer.videoGravity = .resizeAspectFill

        rightActionsStack.axis = .vertical
        rightActionsStack.alignment = .center
        rightActionsStack.spacing = 20
        rightActionsStack.translatesAutoresizingMaskIntoConstraints = false

        func makeIcon(_ image: UIImage, title: String? = nil) -> UIStackView {
            let btn = UIButton(type: .system)
            btn.setImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
            btn.tintColor = .white
            btn.widthAnchor.constraint(equalToConstant: 36).isActive = true
            btn.heightAnchor.constraint(equalToConstant: 36).isActive = true
            let label = UILabel()
            label.text = title
            label.textColor = .white
            label.font = .roboto(.roboto500, size: 12)
            label.textAlignment = .center
            let s = UIStackView(arrangedSubviews: [btn, label])
            s.axis = .vertical
            s.alignment = .center
            s.spacing = 4
            return s
        }

        let more = makeIcon(.threeDotsHor, title: nil)
        let like = makeIcon(UIImage.like, title: formatNumber(vm.video.likes, shorten: false))
        let dislike = makeIcon(UIImage.dislike, title: "Dislike")
        let comments = makeIcon(UIImage.comment, title: formatNumber(vm.video.comments.count, shorten: false))
        let share = makeIcon(UIImage.share, title: "Share")
        
        view.addSubview(more)
        
        [like, dislike, comments, share].forEach { rightActionsStack.addArrangedSubview($0) }

        // Title/Channel row (bottom-left)
        titleLabel.numberOfLines = 0
        titleLabel.textColor = .white
        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        let user = defaultUsers.first(where: {
            $0.id == vm.video.authorID
        })

        let avatar = UIImageView(image: user?.profileImage ?? UIImage.avatar)
        avatar.layer.cornerRadius = 14
        avatar.clipsToBounds = true
        avatar.translatesAutoresizingMaskIntoConstraints = false
        avatar.widthAnchor.constraint(equalToConstant: 28).isActive = true
        avatar.heightAnchor.constraint(equalToConstant: 28).isActive = true

        subscribeButton.setTitle("SUBSCRIBE", for: .normal)
        subscribeButton.setTitleColor(.white, for: .normal)
        subscribeButton.backgroundColor = .systemRed
        subscribeButton.titleLabel?.font = .roboto(.roboto500, size: 14)
        subscribeButton.contentEdgeInsets = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
        subscribeButton.layer.cornerRadius = 4
        subscribeButton.translatesAutoresizingMaskIntoConstraints = false

        channelStack.axis = .horizontal
        channelStack.alignment = .center
        channelStack.spacing = 10
        channelStack.translatesAutoresizingMaskIntoConstraints = false
        channelStack.addArrangedSubview(avatar)
        let channelLabel = UILabel()

        channelLabel.text = user?.name ?? ""
        
        channelLabel.textColor = .white
        channelLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        channelStack.addArrangedSubview(channelLabel)
        channelStack.addArrangedSubview(subscribeButton)

        view.addSubview(playerView)
        view.addSubview(backButton)
        view.addSubview(rightActionsStack)
        view.addSubview(titleLabel)
        view.addSubview(channelStack)

        let tap = UITapGestureRecognizer(target: self, action: #selector(handlePlayerTap))
        playerView.isUserInteractionEnabled = true
        playerView.addGestureRecognizer(tap)

        overlayIcon.translatesAutoresizingMaskIntoConstraints = false
        overlayIcon.tintColor = .white
        overlayIcon.contentMode = .scaleAspectFit
        overlayIcon.alpha = 0
        playerView.addSubview(overlayIcon)

        more.translatesAutoresizingMaskIntoConstraints = false
        
        let soundDefault = UIImageView(image: UIImage.soundDefault)
        view.addSubview(soundDefault)
        
        soundDefault.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),

            playerView.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 12),
            playerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            playerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            playerView.heightAnchor.constraint(equalTo: playerView.widthAnchor, multiplier: 16.0/9.0),

            channelStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            channelStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -31),

            titleLabel.leadingAnchor.constraint(equalTo: channelStack.leadingAnchor),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: rightActionsStack.leadingAnchor, constant: -50),
            titleLabel.bottomAnchor.constraint(equalTo: channelStack.topAnchor, constant: -16),

            overlayIcon.centerXAnchor.constraint(equalTo: playerView.centerXAnchor),
            overlayIcon.centerYAnchor.constraint(equalTo: playerView.centerYAnchor),
            overlayIcon.widthAnchor.constraint(equalToConstant: 80),
            overlayIcon.heightAnchor.constraint(equalTo: overlayIcon.widthAnchor),
            
            soundDefault.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            soundDefault.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -31),

            rightActionsStack.trailingAnchor.constraint(equalTo: soundDefault.trailingAnchor),
            rightActionsStack.bottomAnchor.constraint(equalTo: soundDefault.topAnchor, constant: -18),

            more.trailingAnchor.constraint(equalTo: rightActionsStack.trailingAnchor),
            more.bottomAnchor.constraint(equalTo: rightActionsStack.topAnchor, constant: -10),
            

        ])
        
        view.bringSubviewToFront(more)
        
        titleLabel.numberOfLines = 5
    }

    private func resolveVideoURL(_ spec: String) -> URL? {
        if spec.hasPrefix("http://") || spec.hasPrefix("https://") { return URL(string: spec) }

        let ns = spec as NSString
        let name = ns.deletingPathExtension
        let ext = ns.pathExtension.isEmpty ? "mp4" : ns.pathExtension
        if let url = Bundle.main.url(forResource: name, withExtension: ext) {
            return url
        }

        return nil
    }

    private func startPlayback(with video: Video) {
        guard let url = resolveVideoURL(video.videoURL) else { return }

        playerLooper = nil
        queuePlayer?.pause()
        queuePlayer = nil

        let item = AVPlayerItem(url: url)
        let q = AVQueuePlayer(playerItem: item)
        queuePlayer = q
        playerLooper = AVPlayerLooper(player: q, templateItem: item)
        playerView.player = q
        q.play()

        titleLabel.text = video.title
    }

    private func stopPlayback() {
        playerLooper = nil
        queuePlayer?.pause()
    }

    @objc private func handlePlayerTap() {
        guard let q = queuePlayer else { return }
        switch q.timeControlStatus {
        case .paused:
            q.play()
            showOverlay(symbol: "play.fill")
        case .playing, .waitingToPlayAtSpecifiedRate:
            q.pause()
            showOverlay(symbol: "pause.fill")
        @unknown default:
            q.play()
            showOverlay(symbol: "play.fill")
        }
    }

    private func showOverlay(symbol: String) {
        overlayWorkItem?.cancel()
        overlayIcon.image = UIImage(systemName: symbol)
        overlayIcon.alpha = 0
        UIView.animate(withDuration: 0.15) {
            self.overlayIcon.alpha = 1
        }
        let work = DispatchWorkItem { [weak self] in
            UIView.animate(withDuration: 0.25) {
                self?.overlayIcon.alpha = 0
            }
        }
        overlayWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8, execute: work)
    }

    @objc private func backTapped() {
        self.env.selectedTab = .home
    }
}
