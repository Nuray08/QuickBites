import UIKit
import Kingfisher

final class MealDetailViewController: UIViewController {
    @IBOutlet private weak var mealImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var categoryLabel: UILabel!
    @IBOutlet private weak var priceLabel: UILabel!
    @IBOutlet private weak var ingredientsLabel: UILabel!
    @IBOutlet private weak var instructionsLabel: UILabel!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var addButton: UIButton!

    var meal: Meal?
    private let service: MealServiceProtocol = MealService()

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Meal details"
        AppStyle.applyPrimary(to: addButton)
        render(meal)
        if let id = meal?.id { loadDetails(id: id) }
    }

    // MARK: - Meal details

    private func loadDetails(id: String) {
        activityIndicator.startAnimating()
        service.fetchMeal(id: id) { [weak self] result in
            guard let self else { return }
            self.activityIndicator.stopAnimating()
            if case .success(let detail) = result { self.meal = detail; self.render(detail) }
        }
    }

    private func render(_ meal: Meal?) {
        guard let meal else { return }
        nameLabel.text = meal.name
        categoryLabel.text = [meal.category, meal.area].compactMap { $0 }.joined(separator: " · ")
        priceLabel.text = meal.price.formatted(.number.grouping(.never)) + " ₸"
        ingredientsLabel.text = meal.ingredients.isEmpty ? "Ingredients are not available." : meal.ingredients.joined(separator: "\n")
        instructionsLabel.text = meal.instructions ?? "Freshly prepared at the campus buffet."
        mealImageView.kf.setImage(with: meal.thumbnail, placeholder: UIImage(systemName: "fork.knife"))
    }

    // MARK: - Actions

    @IBAction private func addToCartTapped(_ sender: UIButton) {
        guard let meal else { return }
        OrderCart.shared.add(meal)
        let cart = storyboard?.instantiateViewController(withIdentifier: "CartViewController") as? CartViewController
        if let cart { navigationController?.pushViewController(cart, animated: true) }
    }
}
