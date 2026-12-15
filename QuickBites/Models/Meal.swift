import Foundation

struct MealResponse: Decodable {
    let meals: [Meal]?
}

struct Meal: Decodable, Hashable {
    let id: String
    let name: String
    let category: String?
    let area: String?
    let instructions: String?
    let thumbnail: URL?
    let ingredients: [String]

    private enum CodingKeys: String, CodingKey {
        case id = "idMeal"
        case name = "strMeal"
        case category = "strCategory"
        case area = "strArea"
        case instructions = "strInstructions"
        case thumbnail = "strMealThumb"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decode(String.self, forKey: .id)
        name = try values.decode(String.self, forKey: .name)
        category = try values.decodeIfPresent(String.self, forKey: .category)
        area = try values.decodeIfPresent(String.self, forKey: .area)
        instructions = try values.decodeIfPresent(String.self, forKey: .instructions)
        thumbnail = try values.decodeIfPresent(URL.self, forKey: .thumbnail)

        let dynamic = try decoder.container(keyedBy: DynamicCodingKey.self)
        ingredients = (1...20).compactMap { index in
            guard let ingredientKey = DynamicCodingKey(stringValue: "strIngredient\(index)"),
                  let measureKey = DynamicCodingKey(stringValue: "strMeasure\(index)"),
                  let ingredient = try? dynamic.decodeIfPresent(String.self, forKey: ingredientKey)
            else { return nil }
            let cleaned = ingredient.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleaned.isEmpty else { return nil }
            let measure = (try? dynamic.decode(String.self, forKey: measureKey))?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return measure.isEmpty ? cleaned : "\(measure) \(cleaned)"
        }
    }

    var price: Int {
        switch category?.lowercased() {
        case "seafood": return 1_450
        case "beef", "lamb": return 1_350
        case "vegetarian", "vegan": return 950
        case "dessert": return 650
        default: return 1_200
        }
    }
}

private struct DynamicCodingKey: CodingKey {
    var stringValue: String
    var intValue: Int? { nil }
    init?(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { return nil }
}

enum MealCategory: String, CaseIterable {
    case all = "All"
    case chicken = "Chicken"
    case beef = "Beef"
    case seafood = "Seafood"
    case vegetarian = "Veg"

    func includes(_ meal: Meal) -> Bool {
        self == .all || meal.category?.localizedCaseInsensitiveContains(rawValue) == true
    }
}

enum MealSort: String, CaseIterable {
    case popular = "Popular"
    case priceLowToHigh = "Price: Low to High"
    case name = "Name"
}

struct CartLine: Hashable {
    let meal: Meal
    var quantity: Int
    var total: Int { meal.price * quantity }
}

struct OrderReceipt {
    let pickupCode: String
    let pickupTime: String
    let items: [CartLine]
    var total: Int { items.reduce(0) { $0 + $1.total } }
}
