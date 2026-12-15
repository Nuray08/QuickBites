import UIKit

final class CartViewController: UIViewController {
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var totalLabel: UILabel!
    @IBOutlet private weak var pickupControl: UISegmentedControl!
    @IBOutlet private weak var emptyLabel: UILabel!
    @IBOutlet private weak var placeOrderButton: UIButton!

    private let pickupTimes = ["12:30", "12:45", "13:00", "13:15"]

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Checkout"
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 82
        AppStyle.applyPrimary(to: placeOrderButton)
        updateSummary()
    }

    // MARK: - Cart summary

    private func updateSummary() {
        let cart = OrderCart.shared
        totalLabel.text = cart.total.formatted(.number.grouping(.never)) + " ₸"
        emptyLabel.isHidden = !cart.lines.isEmpty
        tableView.isHidden = cart.lines.isEmpty
        tableView.reloadData()
    }

    // MARK: - Actions

    @IBAction private func placeOrderTapped(_ sender: UIButton) {
        guard !OrderCart.shared.lines.isEmpty else { return }
        let index = pickupControl.selectedSegmentIndex
        let time = pickupTimes.indices.contains(index) ? pickupTimes[index] : pickupTimes[0]
        let receipt = OrderCart.shared.makeReceipt(pickupTime: time)
        guard let confirmation = storyboard?.instantiateViewController(withIdentifier: "OrderConfirmationViewController") as? OrderConfirmationViewController else { return }
        confirmation.receipt = receipt
        OrderCart.shared.clear()
        navigationController?.pushViewController(confirmation, animated: true)
    }
}

extension CartViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { OrderCart.shared.lines.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CartLineCell", for: indexPath)
        let line = OrderCart.shared.lines[indexPath.row]
        cell.textLabel?.text = "\(line.meal.name) × \(line.quantity)"
        cell.detailTextLabel?.text = line.total.formatted(.number.grouping(.never)) + " ₸"
        cell.textLabel?.numberOfLines = 2
        return cell
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete else { return }
        OrderCart.shared.remove(at: indexPath.row)
        updateSummary()
    }
}
