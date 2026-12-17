import UIKit

final class HomeViewController: Screen {
    @IBOutlet private weak var greeting: UILabel!
    @IBOutlet private weak var subtitle: UILabel!
    @IBOutlet private weak var searchField: UITextField!
    @IBOutlet private weak var category: UISegmentedControl!
    @IBOutlet private weak var table: UITableView!
    @IBOutlet private weak var favoritesTable: UITableView!
    @IBOutlet private weak var buffetName: UILabel!
    @IBOutlet private weak var buffetLocation: UILabel!
    @IBOutlet private weak var viewMenuButton: UIButton!

    private var buffets: [Buffet] = []
    private var filtered: [Buffet] = []
    private var favoriteMeals: [Meal] = []
    private var filteredMeals: [Meal] = []
    private var featuredBuffet: Buffet?

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.hidesBackButton = true
        greeting.text = "Hi, \(APIService.shared.user?.username ?? "Student")!"
        subtitle.text = APIService.shared.isDemo ? "Public API demo · no real orders" : "Fresh food, right on time."
        category.applyQuickBitesStyle()
        table.dataSource = self
        table.delegate = self
        table.register(UITableViewCell.self, forCellReuseIdentifier: "Buffet")
        favoritesTable.dataSource = self
        favoritesTable.delegate = self
        favoritesTable.rowHeight = UITableView.automaticDimension
        favoritesTable.estimatedRowHeight = 114
        refresh()
    }

    // MARK: - Data and filtering
    private func refresh() {
        load {
            self.buffets = try await APIService.shared.buffets()
            self.featuredBuffet = self.buffets.first
            self.favoriteMeals = []
            self.filter()
            if let buffet = self.featuredBuffet {
                self.favoriteMeals = try await APIService.shared.menu(buffet.id).meals
                self.filter()
            }
        }
    }

    private func filter() {
        let query = (searchField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        filtered = buffets.filter { query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) || $0.location.localizedCaseInsensitiveContains(query) }
        let group = MealGroup(rawValue: category.selectedSegmentIndex) ?? .all
        filteredMeals = favoriteMeals.filter {
            group.matches($0) && (query.isEmpty || $0.name.localizedCaseInsensitiveContains(query))
        }
        if let buffet = filtered.first ?? (filteredMeals.isEmpty ? nil : featuredBuffet) {
            buffetName.text = buffet.name
            buffetLocation.text = buffet.location
            viewMenuButton.isEnabled = true
        } else {
            buffetName.text = "No matching buffets"
            buffetLocation.text = "Try another search."
            viewMenuButton.isEnabled = false
        }
        table.isHidden = filtered.count <= 1
        table.reloadData()
        favoritesTable.reloadData()
        message(filtered.isEmpty && filteredMeals.isEmpty ? "No matches found." : "")
    }

    private func openMenu(_ buffet: Buffet) {
        guard let menu: MenuViewController = screen("Menu") else { return }
        menu.buffet = buffet
        navigationController?.pushViewController(menu, animated: true)
    }

    private func openMeal(_ meal: Meal) {
        guard let detail: DetailViewController = screen("Detail") else { return }
        detail.meal = meal
        detail.buffet = featuredBuffet
        navigationController?.pushViewController(detail, animated: true)
    }

    @IBAction private func viewMenu(_ sender: UIButton) {
        if let buffet = filtered.first ?? featuredBuffet { openMenu(buffet) }
    }
    @IBAction private func search(_ sender: UITextField) { if !busy { filter() } }
    @IBAction private func categoryChanged(_ sender: UISegmentedControl) { if !busy { filter() } }
    @IBAction private func retry(_ sender: UIButton) { refresh() }
    @IBAction private func cart(_ sender: UIButton) { push("Cart") }
    @IBAction private func orders(_ sender: UIButton) { push("Orders") }
    @IBAction private func profile(_ sender: UIButton) { push("Profile") }
}

// MARK: - Buffet list and favorites
extension HomeViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        tableView == favoritesTable ? filteredMeals.count : filtered.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == favoritesTable {
            guard let cell = tableView.dequeueReusableCell(withIdentifier: "Meal", for: indexPath) as? MealCell else { return UITableViewCell() }
            let meal = filteredMeals[indexPath.row]
            cell.configure(meal) { [weak self] in self?.openMeal(meal) }
            return cell
        }
        let cell = tableView.dequeueReusableCell(withIdentifier: "Buffet", for: indexPath)
        let buffet = filtered[indexPath.row]
        var content = cell.defaultContentConfiguration()
        content.text = buffet.name
        content.secondaryText = buffet.location
        cell.contentConfiguration = content
        cell.accessoryType = .disclosureIndicator
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        if tableView == favoritesTable { openMeal(filteredMeals[indexPath.row]) }
        else { openMenu(filtered[indexPath.row]) }
    }
}
