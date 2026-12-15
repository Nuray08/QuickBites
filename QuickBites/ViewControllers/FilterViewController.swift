import UIKit

protocol FilterViewControllerDelegate: AnyObject {
    func filterViewController(_ controller: FilterViewController, didApply category: MealCategory, sort: MealSort)
}

final class FilterViewController: UIViewController {
    @IBOutlet private weak var categoryControl: UISegmentedControl!
    @IBOutlet private weak var sortControl: UISegmentedControl!
    @IBOutlet private weak var applyButton: UIButton!
    weak var delegate: FilterViewControllerDelegate?
    var selectedCategory: MealCategory = .all
    var selectedSort: MealSort = .popular

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Filter menu"
        categoryControl.selectedSegmentIndex = MealCategory.allCases.firstIndex(of: selectedCategory) ?? 0
        sortControl.selectedSegmentIndex = MealSort.allCases.firstIndex(of: selectedSort) ?? 0
        AppStyle.applyPrimary(to: applyButton)
    }

    // MARK: - Actions

    @IBAction private func applyTapped(_ sender: UIButton) {
        let categories = MealCategory.allCases
        let sorts = MealSort.allCases
        guard categories.indices.contains(categoryControl.selectedSegmentIndex), sorts.indices.contains(sortControl.selectedSegmentIndex) else { return }
        delegate?.filterViewController(self, didApply: categories[categoryControl.selectedSegmentIndex], sort: sorts[sortControl.selectedSegmentIndex])
        dismiss(animated: true)
    }
}
