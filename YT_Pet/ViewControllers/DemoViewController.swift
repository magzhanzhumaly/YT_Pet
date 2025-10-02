import UIKit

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
