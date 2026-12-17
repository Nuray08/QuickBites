import UIKit
import Kingfisher

final class DetailViewController: Screen, QuantityDelegate {
    var meal: Meal?
    var buffet: Buffet?
    @IBOutlet private weak var mealImage: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var priceLabel: UILabel!
    @IBOutlet private weak var chooseButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        guard let meal = meal else { message("Meal missing."); return }
        nameLabel.text = meal.name
        descriptionLabel.text = meal.fullDescription.isEmpty ? "Fresh campus meal" : meal.fullDescription
        priceLabel.text = (APIService.shared.isDemo ? "Demo price · " : "") + meal.price.money
        chooseButton.isEnabled = meal.available
        mealImage.clipsToBounds = true
        mealImage.contentMode = .scaleAspectFill
        if let path = meal.photoUrl, let url = URL(string: path), url.scheme == "https" {
            mealImage.kf.setImage(with: url, placeholder: UIImage(systemName: "fork.knife"))
        }
    }

    // MARK: - Modal and delegate
    @IBAction private func chooseQuantity(_ sender: UIButton) {
        guard meal?.available == true, let quantity: QuantityViewController = screen("Quantity") else { return }
        quantity.delegate = self
        present(quantity, animated: true)
    }

    func didChooseQuantity(_ quantity: Int) {
        guard let meal = meal, let buffet = buffet else { return }
        if Cart.shared.add(meal, quantity: quantity, buffet: buffet) {
            message("Added \(quantity) to cart.")
        } else {
            confirm("Start a new cart for this buffet?") {
                Cart.shared.clear()
                _ = Cart.shared.add(meal, quantity: quantity, buffet: buffet)
                self.message("Added to cart.")
            }
        }
    }

    @IBAction private func cart(_ sender: UIButton) { push("Cart") }
}

protocol QuantityDelegate: AnyObject {
    func didChooseQuantity(_ quantity: Int)
}

final class QuantityViewController: UIViewController {
    weak var delegate: QuantityDelegate?
    @IBOutlet private weak var quantityLabel: UILabel!
    @IBOutlet private weak var stepper: UIStepper!

    @IBAction private func changed(_ sender: UIStepper) {
        quantityLabel.text = String(Int(sender.value))
    }

    @IBAction private func add(_ sender: UIButton) {
        let quantity = Int(stepper.value)
        let callback = delegate
        dismiss(animated: true) { callback?.didChooseQuantity(quantity) }
    }

    @IBAction private func cancel(_ sender: UIButton) { dismiss(animated: true) }
}
