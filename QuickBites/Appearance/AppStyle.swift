import UIKit

enum AppStyle {
    static let green = UIColor(red: 0.10, green: 0.42, blue: 0.27, alpha: 1)

    static func applyPrimary(to button: UIButton?) {
        guard let button else { return }
        button.backgroundColor = green
        button.setTitleColor(.white, for: .normal)
        button.tintColor = .white
        button.layer.cornerRadius = 12
        button.layer.masksToBounds = true
    }
}
