import Foundation

struct CartItem {
    let meal: Meal
    var quantity: Int
    var total: Decimal { meal.price * Decimal(quantity) }
}

final class Cart {
    static let shared = Cart()
    private(set) var items: [CartItem] = []
    private(set) var buffet: Buffet?
    var total: Decimal { items.reduce(0) { $0 + $1.total } }

    private init() {}

    func add(_ meal: Meal, quantity: Int, buffet: Buffet) -> Bool {
        if let previous = self.buffet, previous.id != buffet.id { return false }
        self.buffet = buffet
        if let index = items.firstIndex(where: { $0.meal.id == meal.id }) {
            items[index].quantity = min(20, items[index].quantity + quantity)
        } else {
            items.append(CartItem(meal: meal, quantity: quantity))
        }
        return true
    }

    func remove(at index: Int) {
        items.remove(at: index)
        if items.isEmpty { buffet = nil }
    }

    func clear() {
        items = []
        buffet = nil
    }
}

extension Decimal {
    var money: String { NSDecimalNumber(decimal: self).stringValue + " ₸" }
}
