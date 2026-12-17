import UIKit

final class CartViewController: Screen {
    @IBOutlet private weak var table: UITableView!
    @IBOutlet private weak var totalLabel: UILabel!
    @IBOutlet private weak var slotLabel: UILabel!
    @IBOutlet private weak var placeButton: UIButton!
    @IBOutlet private weak var subtitle: UILabel!
    @IBOutlet private weak var paymentTitle: UILabel!
    @IBOutlet private weak var paymentSubtitle: UILabel!

    private var slots: [PickupSlot] = []
    private var selectedSlot: PickupSlot?

    override func viewDidLoad() {
        super.viewDidLoad()
        table.dataSource = self
        table.delegate = self
        table.rowHeight = UITableView.automaticDimension
        table.estimatedRowHeight = 114
        if APIService.shared.isDemo {
            subtitle.text = "Demo checkout · sample prices. No actual purchase."
            paymentTitle.text = "●  Demo order"
            paymentSubtitle.text = "No payment or real pickup."
            placeButton.setTitle("Place Demo Order", for: .normal)
        }
        placeButton.isEnabled = false
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refresh()
    }

    private func refresh() {
        guard !busy else { return }
        table.reloadData()
        selectedSlot = nil
        slotLabel.text = "Not selected"
        placeButton.isEnabled = false
        slots = []
        totalLabel.text = "Total  " + Cart.shared.total.money
        guard let buffet = Cart.shared.buffet else { message("Your cart is empty."); return }
        load {
            self.slots = try await APIService.shared.slots(buffet.id).filter { $0.remaining > 0 }
            self.message(self.slots.isEmpty ? "No pickup times available." : "Choose a pickup time.")
        }
    }

    @IBAction private func chooseSlot(_ sender: UIButton) {
        guard !busy, !slots.isEmpty else { message("No available pickup times. Try refresh."); return }
        let alert = UIAlertController(title: "Pickup time", message: nil, preferredStyle: .actionSheet)
        for slot in slots {
            let title = slot.slotTime.formatted(date: .abbreviated, time: .shortened)
            alert.addAction(UIAlertAction(title: title, style: .default) { _ in
                self.selectedSlot = slot
                self.slotLabel.text = title
                self.placeButton.isEnabled = !Cart.shared.items.isEmpty
            })
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.popoverPresentationController?.sourceView = sender
        present(alert, animated: true)
    }

    @IBAction private func retry(_ sender: UIButton) { refresh() }

    @IBAction private func place(_ sender: UIButton) {
        guard let slot = selectedSlot, !Cart.shared.items.isEmpty else { message("Choose a time and add meals."); return }
        load {
            let items = Cart.shared.items.map { OrderItemRequest(mealId: $0.meal.id, quantity: $0.quantity) }
            let order = try await APIService.shared.order(slot: slot.id, items: items)
            Cart.shared.clear()
            self.table.reloadData()
            self.totalLabel.text = "Total  0 ₸"
            self.placeButton.isEnabled = false
            guard let receipt: ReceiptViewController = self.screen("Receipt") else { return }
            receipt.order = order
            self.navigationController?.pushViewController(receipt, animated: true)
        }
    }
}

// MARK: - Table
extension CartViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { Cart.shared.items.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "Meal", for: indexPath) as? MealCell else { return UITableViewCell() }
        let item = Cart.shared.items[indexPath.row]
        cell.configure(item.meal, quantity: item.quantity) { [weak self] in
            guard let self = self, !self.busy, let buffet = Cart.shared.buffet else { return }
            _ = Cart.shared.add(item.meal, quantity: 1, buffet: buffet)
            self.table.reloadData()
            self.totalLabel.text = "Total  " + Cart.shared.total.money
        }
        return cell
    }
    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete, !busy {
            Cart.shared.remove(at: indexPath.row)
            tableView.deleteRows(at: [indexPath], with: .automatic)
            totalLabel.text = "Total  " + Cart.shared.total.money
            placeButton.isEnabled = selectedSlot != nil && !Cart.shared.items.isEmpty
        }
    }
}
