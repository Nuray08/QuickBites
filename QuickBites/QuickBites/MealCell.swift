import UIKit
import Kingfisher

final class MealCell: UITableViewCell {
    @IBOutlet private weak var mealImage: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var priceLabel: UILabel!
    @IBOutlet private weak var addButton: UIButton!

    private var onAdd: (() -> Void)?
    private let placeholder = UIImage(systemName: "circle.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 24))

    override func prepareForReuse() {
        super.prepareForReuse()
        mealImage.kf.cancelDownloadTask()
        mealImage.contentMode = .center
        mealImage.image = placeholder
        onAdd = nil
    }

    func configure(_ meal: Meal, quantity: Int? = nil, onAdd: (() -> Void)? = nil) {
        nameLabel.text = meal.name
        descriptionLabel.text = quantity.map { "Quantity ×\($0)" } ?? meal.description ?? "Campus meal"
        let demo = APIService.shared.isDemo ? " · Demo" : ""
        priceLabel.text = meal.available ? (meal.price * Decimal(quantity ?? 1)).money + demo : "Sold out"
        addButton.isEnabled = meal.available && onAdd != nil
        self.onAdd = onAdd
        mealImage.kf.cancelDownloadTask()
        mealImage.contentMode = .center
        mealImage.image = placeholder
        if let path = meal.photoUrl, let url = URL(string: path), url.scheme == "https" {
            mealImage.contentMode = .scaleAspectFill
            mealImage.kf.setImage(with: url, placeholder: placeholder)
        }
    }

    @IBAction private func add(_ sender: UIButton) { onAdd?() }
}
