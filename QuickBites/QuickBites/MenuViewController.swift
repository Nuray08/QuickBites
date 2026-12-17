import UIKit

final class MenuViewController: Screen {
    var buffet: Buffet?
    @IBOutlet private weak var heading: UILabel!
    @IBOutlet private weak var subtitle: UILabel!
    @IBOutlet private weak var table: UITableView!
    @IBOutlet private weak var cartButton: UIButton!
    @IBOutlet private weak var availability: UISegmentedControl!

    private var meals: [Meal] = []
    private var displayed: [Meal] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        heading.text = buffet?.name
        subtitle.text = APIService.shared.isDemo ? "TheMealDB recipes · sample prices only" : "Today’s menu · KBTU"
        table.dataSource = self
        table.delegate = self
        table.rowHeight = UITableView.automaticDimension
        table.estimatedRowHeight = 114
        availability.applyQuickBitesStyle()
        refresh()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        cartButton.setTitle("View Cart · " + Cart.shared.total.money, for: .normal)
    }

    // MARK: - Data
    private func refresh() {
        guard let buffet = buffet else { message("Buffet missing."); return }
        load {
            self.meals = try await APIService.shared.menu(buffet.id).meals
            self.filter()
        }
    }

    private func filter() {
        let group = MealGroup(rawValue: availability.selectedSegmentIndex) ?? .all
        displayed = meals.filter { group.matches($0) }
        table.reloadData()
        message(displayed.isEmpty ? "No matching meals. Try another category." : "")
    }

    private func showDetail(_ meal: Meal) {
        guard let detail: DetailViewController = screen("Detail") else { return }
        detail.meal = meal
        detail.buffet = buffet
        navigationController?.pushViewController(detail, animated: true)
    }

    @IBAction private func changeFilter(_ sender: UISegmentedControl) { if !busy { filter() } }
    @IBAction private func retry(_ sender: UIButton) { refresh() }
    @IBAction private func cart(_ sender: UIButton) { push("Cart") }
}

// MARK: - Table
extension MenuViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { displayed.count }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "Meal", for: indexPath) as? MealCell else { return UITableViewCell() }
        let meal = displayed[indexPath.row]
        cell.configure(meal) { [weak self] in self?.showDetail(meal) }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        showDetail(displayed[indexPath.row])
    }
}

extension UISegmentedControl {
    func applyQuickBitesStyle() {
        selectedSegmentTintColor = UIColor(red: 33/255, green: 107/255, blue: 70/255, alpha: 1)
        backgroundColor = UIColor(red: 232/255, green: 243/255, blue: 236/255, alpha: 1)
        setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        setTitleTextAttributes([.foregroundColor: UIColor(red: 33/255, green: 107/255, blue: 70/255, alpha: 1)], for: .normal)
    }
}
