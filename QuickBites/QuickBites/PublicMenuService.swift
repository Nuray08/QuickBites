import Foundation

// TheMealDB returns real recipe names and photos, not campus inventory or prices.
private struct RecipeResponse: Decodable {
    let meals: [Recipe]?
}

private struct Recipe: Decodable {
    let id: String
    let name: String
    let category: String?
    let area: String?
    let photo: String?
    let instructions: String?

    enum CodingKeys: String, CodingKey {
        case id = "idMeal"
        case name = "strMeal"
        case category = "strCategory"
        case area = "strArea"
        case photo = "strMealThumb"
        case instructions = "strInstructions"
    }

    var meal: Meal? {
        guard id.count <= 12, id.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
        let suffix = String(repeating: "0", count: 12 - id.count) + id
        guard let uuid = UUID(uuidString: "00000000-0000-4000-8000-" + suffix) else { return nil }
        return Meal(id: uuid, name: name, description: [category, area].compactMap { $0 }.joined(separator: " · "),
                    photoUrl: photo, price: 1200, capacity: nil, reservedCount: 0,
                    available: true, category: category, recipeInstructions: instructions)
    }
}

// MARK: - Public API and local demonstration orders
@MainActor
final class PublicMenuService {
    let buffet = Buffet(id: UUID(), name: "QuickBites Demo", location: "Public recipe catalog · TheMealDB", ownerId: UUID())
    private var meals: [Meal] = []
    private var orders: [QuickOrder] = []
    private var slots: [PickupSlot] = []

    func menu() async throws -> BuffetMenu {
        guard let url = URL(string: "https://www.themealdb.com/api/json/v1/1/search.php?f=c") else {
            throw APIError.invalidResponse
        }
        let (data, response) = try await URLSession.shared.data(from: url)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw APIError.invalidResponse
        }
        let result = try JSONDecoder().decode(RecipeResponse.self, from: data)
        meals = (result.meals ?? []).compactMap { $0.meal }
        return BuffetMenu(buffetId: buffet.id, buffetName: buffet.name, date: Date().formatted(date: .numeric, time: .omitted), meals: meals)
    }

    func pickupSlots() -> [PickupSlot] {
        slots = (1...4).map { index in
            PickupSlot(id: UUID(), slotTime: Date().addingTimeInterval(Double(index) * 900), capacity: 20, remaining: 20)
        }
        return slots
    }

    func place(slot id: UUID, items: [OrderItemRequest]) throws -> QuickOrder {
        guard let slot = slots.first(where: { $0.id == id }), slot.slotTime > Date(), !items.isEmpty else {
            throw APIError.server("Choose a current demo pickup time.")
        }
        let lines = try items.map { item -> OrderLine in
            guard (1...20).contains(item.quantity), let meal = meals.first(where: { $0.id == item.mealId }) else {
                throw APIError.server("This item is no longer available. Refresh the demo menu.")
            }
            return OrderLine(mealId: meal.id, mealName: meal.name, quantity: item.quantity,
                             unitPrice: meal.price, lineTotal: meal.price * Decimal(item.quantity))
        }
        let order = QuickOrder(id: UUID(), buffetId: buffet.id, buffetName: buffet.name,
                               queueNumber: orders.count + 1, pickupCode: String(Int.random(in: 1000...9999)),
                               customerName: "Demo student", customerEmail: nil, pickupTime: slot.slotTime,
                               status: "DEMO", paymentMethod: "DEMO", paymentStatus: "NO_CHARGE",
                               total: lines.reduce(Decimal.zero) { $0 + $1.lineTotal },
                               orderedAt: Date(), items: lines)
        orders.insert(order, at: 0)
        return order
    }

    func history() -> [QuickOrder] { orders }

    func reset() {
        meals = []
        slots = []
        orders = []
    }
}
