import UIKit

final class OrdersViewController: Screen {
    @IBOutlet private weak var table: UITableView!
    private var orders: [QuickOrder] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        table.dataSource = self
        table.delegate = self
        table.register(UITableViewCell.self, forCellReuseIdentifier: "Order")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refresh()
    }

    private func refresh() {
        load {
            self.orders = try await APIService.shared.orders()
            self.table.reloadData()
            self.message(self.orders.isEmpty ? "No orders yet." : "")
        }
    }

    @IBAction private func retry(_ sender: UIButton) { refresh() }
}

// MARK: - Table
extension OrdersViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { orders.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Order", for: indexPath)
        let order = orders[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = order.buffetName + " · #\(order.queueNumber)"
        content.secondaryText = order.status + " · " + order.total.money
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let receipt: ReceiptViewController = screen("Receipt") else { return }
        receipt.order = orders[indexPath.row]
        navigationController?.pushViewController(receipt, animated: true)
    }
}

final class ReceiptViewController: Screen {
    var order: QuickOrder?
    @IBOutlet private weak var receiptHeading: UILabel!
    @IBOutlet private weak var receiptSubtitle: UILabel!
    @IBOutlet private weak var paymentLabel: UILabel!
    @IBOutlet private weak var codeLabel: UILabel!
    @IBOutlet private weak var detailsLabel: UILabel!
    @IBOutlet private weak var orderStatusLabel: UILabel!
    @IBOutlet private weak var totalLabel: UILabel!
    @IBOutlet private weak var itemsLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let order = order else { message("Order missing."); return }
        if order.status == "DEMO" {
            receiptHeading.text = "Demo order created!"
            receiptSubtitle.text = "Simulation only. Nothing is sent to the campus."
            paymentLabel.text = "No payment · simulation"
        }
        codeLabel.text = order.pickupCode ?? "—"
        detailsLabel.text = "Queue #\(order.queueNumber) · " + order.pickupTime.formatted(date: .omitted, time: .shortened) + "\n" + order.buffetName
        orderStatusLabel.text = order.status.capitalized
        itemsLabel.text = order.items.map { "\($0.mealName) ×\($0.quantity)   \($0.lineTotal.money)" }.joined(separator: "\n")
        totalLabel.text = "Total  " + order.total.money
    }

    @IBAction private func home(_ sender: UIButton) {
        if let home = navigationController?.viewControllers.first(where: { $0 is HomeViewController }) {
            navigationController?.popToViewController(home, animated: true)
        }
    }
}

final class ProfileViewController: Screen {
    @IBOutlet private weak var details: UILabel!
    override func viewDidLoad() {
        super.viewDidLoad()
        if APIService.shared.isDemo { details.text = "Demo student\nPublic recipe mode · no account" }
        else if let user = APIService.shared.user { details.text = user.username + "\n" + user.email }
    }
    @IBAction private func signOut(_ sender: UIButton) { logout() }
}
