import UIKit

final class StaffViewController: Screen {
    @IBOutlet private weak var buffetLabel: UILabel!
    @IBOutlet private weak var pendingLabel: UILabel!
    @IBOutlet private weak var preparingLabel: UILabel!
    @IBOutlet private weak var readyLabel: UILabel!
    @IBOutlet private weak var revenueLabel: UILabel!
    @IBOutlet private weak var table: UITableView!
    private var buffets: [Buffet] = []
    private var selected: Buffet?
    private var orders: [QuickOrder] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        table.dataSource = self
        table.delegate = self
        table.register(UITableViewCell.self, forCellReuseIdentifier: "StaffOrder")
        refresh()
    }

    private func refresh() {
        load {
            self.buffets = try await APIService.shared.myBuffets()
            if self.selected == nil { self.selected = self.buffets.first }
            guard let buffet = self.selected else { self.message("No assigned buffet."); return }
            self.buffetLabel.text = buffet.name
            self.orders = try await APIService.shared.staffOrders(buffet.id)
            self.render()
        }
    }

    private func render() {
        let pending = orders.filter { $0.status == "PENDING" }.count
        let preparing = orders.filter { $0.status == "PREPARING" }.count
        let ready = orders.filter { $0.status == "READY" }.count
        pendingLabel.text = String(pending)
        preparingLabel.text = String(preparing)
        readyLabel.text = String(ready)
        revenueLabel.text = orders.filter { $0.status == "COMPLETED" && Calendar.current.isDateInToday($0.pickupTime) }.reduce(Decimal(0)) { $0 + $1.total }.money
        table.reloadData()
        message(orders.isEmpty ? "No orders." : "")
    }

    @IBAction private func changeBuffet(_ sender: UIButton) {
        let alert = UIAlertController(title: "Select buffet", message: nil, preferredStyle: .actionSheet)
        for buffet in buffets {
            alert.addAction(UIAlertAction(title: buffet.name, style: .default) { _ in
                self.selected = buffet
                self.refresh()
            })
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.popoverPresentationController?.sourceView = sender
        present(alert, animated: true)
    }

    @IBAction private func retry(_ sender: UIButton) { refresh() }
    @IBAction private func reports(_ sender: UIButton) {
        guard let analytics: AnalyticsViewController = screen("Analytics") else { return }
        analytics.buffet = selected
        navigationController?.pushViewController(analytics, animated: true)
    }
    @IBAction private func profile(_ sender: UIButton) { push("Profile") }
}

// MARK: - Orders table
extension StaffViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { orders.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "StaffOrder", for: indexPath)
        let order = orders[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = "#\(order.queueNumber) · Code \(order.pickupCode ?? "—")"
        content.secondaryText = order.status + " · " + order.total.money
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let order = orders[indexPath.row]
        let next: String
        switch order.status {
        case "PENDING": next = "CONFIRMED"
        case "CONFIRMED": next = "PREPARING"
        case "PREPARING": next = "READY"
        case "READY": next = "COMPLETED"
        default: message("This order is finished."); return
        }
        confirm("Change order to \(next.lowercased())?") {
            self.load {
                let updated = try await APIService.shared.changeStatus(order.id, status: next)
                if let index = self.orders.firstIndex(where: { $0.id == updated.id }) {
                    self.orders[index] = updated
                }
                self.render()
            }
        }
    }
}

final class AnalyticsViewController: Screen {
    var buffet: Buffet?
    @IBOutlet private weak var period: UISegmentedControl!
    @IBOutlet private weak var buffetLabel: UILabel!
    @IBOutlet private weak var revenueLabel: UILabel!
    @IBOutlet private weak var countLabel: UILabel!
    @IBOutlet private weak var completedLabel: UILabel!
    @IBOutlet private weak var averageLabel: UILabel!
    @IBOutlet private weak var dailyLabel: UILabel!

    override func viewDidLoad() {
        super.viewDidLoad()
        period.applyQuickBitesStyle()
        buffetLabel.text = buffet?.name
        refresh()
    }

    @IBAction private func changed(_ sender: UISegmentedControl) { refresh() }
    @IBAction private func retry(_ sender: UIButton) { refresh() }

    private func refresh() {
        guard let buffet = buffet else { message("Choose a buffet first."); return }
        let days = [1, 7, 30][max(0, min(period.selectedSegmentIndex, 2))]
        guard !busy else { return }
        period.isEnabled = false
        load {
            defer { self.period.isEnabled = true }
            let data = try await APIService.shared.analytics(buffet.id, days: days)
            self.revenueLabel.text = data.revenue.money
            self.countLabel.text = String(data.totalOrders)
            self.completedLabel.text = String(data.completedOrders)
            self.averageLabel.text = data.averageOrderValue.money
            self.dailyLabel.text = data.dailyStatistics.map { "\($0.date)   ·   \($0.orders) orders" }.joined(separator: "\n")
        }
    }
}
