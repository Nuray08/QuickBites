import UIKit
import Kingfisher

protocol MealTableViewCellDelegate: AnyObject {
    func mealCellDidTapAdd(_ meal: Meal)
}

final class MealTableViewCell: UITableViewCell {
    @IBOutlet private weak var mealImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var subtitleLabel: UILabel!
    @IBOutlet private weak var priceLabel: UILabel!
    @IBOutlet private weak var addButton: UIButton!

    weak var delegate: MealTableViewCellDelegate?
    private var meal: Meal?

    override func awakeFromNib() {
        super.awakeFromNib()
        mealImageView.layer.cornerRadius = 12
        mealImageView.clipsToBounds = true
        addButton.layer.cornerRadius = 12
        addButton.backgroundColor = AppStyle.green
        addButton.setTitleColor(.white, for: .normal)
        contentView.backgroundColor = .white
    }

    func configure(with meal: Meal) {
        self.meal = meal
        nameLabel.text = meal.name
        subtitleLabel.text = meal.category ?? meal.area ?? "Freshly prepared"
        priceLabel.text = meal.price.formatted(.number.grouping(.never)) + " ₸"
        mealImageView.image = UIImage(systemName: "fork.knife")
        mealImageView.kf.setImage(with: meal.thumbnail, placeholder: UIImage(systemName: "fork.knife"))
    }

    @IBAction private func addTapped(_ sender: UIButton) {
        guard let meal else { return }
        delegate?.mealCellDidTapAdd(meal)
    }
}
