import UIKit
import Kingfisher

final class MenuViewController: UIViewController {
    @IBOutlet private weak var searchField: UITextField!
    @IBOutlet private weak var categoryControl: UISegmentedControl!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var cartButton: UIBarButtonItem!

    private let service: MealServiceProtocol = MealService()
    private var meals: [Meal] = []
    private var visibleMeals: [Meal] = []
    private var selectedCategory: MealCategory = .all
    private var sort: MealSort = .popular
    private var searchWorkItem: DispatchWorkItem?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "QuickBites"
        tableView.dataSource = self
        tableView.delegate = self
        searchField.delegate = self
        tableView.rowHeight = 92
        let refresh = UIRefreshControl()
        refresh.addTarget(self, action: #selector(refreshMenu), for: .valueChanged)
        tableView.refreshControl = refresh
        refreshCartTitle()
        loadMeals()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshCartTitle()
    }

    // MARK: - Menu data

    private func loadMeals(search: String? = nil) {
        activityIndicator.startAnimating()
        statusLabel.text = "Loading today's menu…"
        statusLabel.isHidden = false
        tableView.isHidden = true
        service.fetchMeals(search: search) { [weak self] result in
            guard let self else { return }
            self.activityIndicator.stopAnimating()
            self.tableView.refreshControl?.endRefreshing()
            switch result {
            case .success(let meals):
                self.meals = meals
                self.applyFilters()
                if meals.isEmpty {
                    self.statusLabel.text = "No meals found. Try another search."
                    self.statusLabel.isHidden = false
                }
            case .failure:
                self.statusLabel.text = "Couldn't load the menu. Check your connection and pull down to retry."
                self.statusLabel.isHidden = false
                self.tableView.isHidden = false
            }
        }
    }

    @objc private func refreshMenu() { loadMeals() }

    private func applyFilters() {
        var result = meals.filter { selectedCategory.includes($0) }
        switch sort {
        case .popular: break
        case .priceLowToHigh: result.sort { $0.price < $1.price }
        case .name: result.sort { $0.name < $1.name }
        }
        visibleMeals = result
        tableView.reloadData()
        tableView.isHidden = false
        statusLabel.isHidden = true
    }

    private func refreshCartTitle() {
        let count = OrderCart.shared.lines.reduce(0) { $0 + $1.quantity }
        cartButton.title = "Cart (\(count))"
    }

    // MARK: - Actions

    @IBAction private func categoryChanged(_ sender: UISegmentedControl) {
        let categories = MealCategory.allCases
        guard categories.indices.contains(sender.selectedSegmentIndex) else { return }
        selectedCategory = categories[sender.selectedSegmentIndex]
        applyFilters()
    }

    @IBAction private func searchChanged(_ sender: UITextField) {
        searchWorkItem?.cancel()
        let term = sender.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let work = DispatchWorkItem { [weak self] in self?.loadMeals(search: term.isEmpty ? nil : term) }
        searchWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45, execute: work)
    }

    @IBAction private func filterTapped(_ sender: UIBarButtonItem) {
        guard let filter = storyboard?.instantiateViewController(withIdentifier: "FilterViewController") as? FilterViewController else { return }
        filter.delegate = self
        filter.selectedCategory = selectedCategory
        filter.selectedSort = sort
        filter.modalPresentationStyle = .pageSheet
        if let sheet = filter.sheetPresentationController { sheet.detents = [.medium()]; sheet.prefersGrabberVisible = true }
        present(filter, animated: true)
    }

    @IBAction private func cartTapped(_ sender: UIBarButtonItem) {
        guard let cart = storyboard?.instantiateViewController(withIdentifier: "CartViewController") as? CartViewController else { return }
        navigationController?.pushViewController(cart, animated: true)
    }
}

extension MenuViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { visibleMeals.count }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "MealCell", for: indexPath) as? MealTableViewCell else {
            return UITableViewCell()
        }
        cell.configure(with: visibleMeals[indexPath.row])
        cell.delegate = self
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let detail = storyboard?.instantiateViewController(withIdentifier: "MealDetailViewController") as? MealDetailViewController else { return }
        detail.meal = visibleMeals[indexPath.row]
        navigationController?.pushViewController(detail, animated: true)
    }
}

extension MenuViewController: MealTableViewCellDelegate {
    func mealCellDidTapAdd(_ meal: Meal) {
        OrderCart.shared.add(meal)
        refreshCartTitle()
    }
}

extension MenuViewController: FilterViewControllerDelegate {
    func filterViewController(_ controller: FilterViewController, didApply category: MealCategory, sort: MealSort) {
        selectedCategory = category
        self.sort = sort
        let index = MealCategory.allCases.firstIndex(of: category) ?? 0
        categoryControl.selectedSegmentIndex = index
        applyFilters()
    }
}

extension MenuViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool { textField.resignFirstResponder(); return true }
}
