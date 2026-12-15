import Foundation

final class OrderCart {
    static let shared = OrderCart()
    private(set) var lines: [CartLine] = []
    var total: Int { lines.reduce(0) { $0 + $1.total } }

    private init() {}

    func add(_ meal: Meal) {
        if let index = lines.firstIndex(where: { $0.meal.id == meal.id }) {
            lines[index].quantity += 1
        } else {
            lines.append(CartLine(meal: meal, quantity: 1))
        }
    }

    func remove(at index: Int) {
        guard lines.indices.contains(index) else { return }
        lines.remove(at: index)
    }

    func makeReceipt(pickupTime: String) -> OrderReceipt {
        let code = String(Int.random(in: 1000...9999))
        return OrderReceipt(pickupCode: code, pickupTime: pickupTime, items: lines)
    }

    func clear() { lines.removeAll() }
}
