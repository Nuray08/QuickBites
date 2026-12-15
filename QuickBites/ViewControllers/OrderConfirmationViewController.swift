import UIKit

final class OrderConfirmationViewController: UIViewController {
    @IBOutlet private weak var codeLabel: UILabel!
    @IBOutlet private weak var pickupTimeLabel: UILabel!
    @IBOutlet private weak var itemsLabel: UILabel!
    @IBOutlet private weak var totalLabel: UILabel!
    @IBOutlet private weak var homeButton: UIButton!

    var receipt: OrderReceipt?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Order confirmed"
        AppStyle.applyPrimary(to: homeButton)
        guard let receipt else { return }
        codeLabel.text = receipt.pickupCode
        pickupTimeLabel.text = "Pickup at \(receipt.pickupTime) · Tole Bi — 0 Floor"
        itemsLabel.text = receipt.items.map { "\($0.meal.name) × \($0.quantity)" }.joined(separator: "\n")
        totalLabel.text = receipt.total.formatted(.number.grouping(.never)) + " ₸"
    }

    // MARK: - Actions

    @IBAction private func backToMenuTapped(_ sender: UIButton) {
        navigationController?.popToRootViewController(animated: true)
    }
}
