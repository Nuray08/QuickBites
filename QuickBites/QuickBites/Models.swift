import Foundation

struct AuthUser: Codable, Identifiable {
    let id: UUID
    let username: String
    let email: String
    let role: String
}

struct AuthResponse: Decodable {
    let tokenType: String
    let accessToken: String
    let expiresAt: Date
    let user: AuthUser
}

struct RegisterRequest: Encodable {
    let username: String
    let email: String
    let password: String
}

struct LoginRequest: Encodable {
    let email: String
    let password: String
}

struct Buffet: Codable, Identifiable {
    let id: UUID
    let name: String
    let location: String
    let ownerId: UUID
}

struct Meal: Decodable, Identifiable {
    let id: UUID
    let name: String
    let description: String?
    let photoUrl: String?
    let price: Decimal
    let capacity: Int?
    let reservedCount: Int
    let available: Bool
    let category: String?
    let recipeInstructions: String?

    var fullDescription: String {
        [description, recipeInstructions].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: "\n\n")
    }

    var group: MealGroup {
        let terms = (name + " " + (category ?? "")).lowercased()
        if ["tea", "juice", "coffee", "drink", "water"].contains(where: { terms.split(separator: " ").contains(Substring($0)) }) { return .drinks }
        if ["dessert", "cake", "snack", "cookie", "sandwich", "biscuit"].contains(where: { terms.contains($0) }) { return .snacks }
        return .meals
    }
}

enum MealGroup: Int, CaseIterable {
    case all, meals, drinks, snacks

    func matches(_ meal: Meal) -> Bool {
        self == .all || self == meal.group
    }
}

struct BuffetMenu: Decodable {
    let buffetId: UUID
    let buffetName: String
    let date: String
    let meals: [Meal]
}

struct PickupSlot: Decodable, Identifiable {
    let id: UUID
    let slotTime: Date
    let capacity: Int
    let remaining: Int
}

struct OrderItemRequest: Encodable {
    let mealId: UUID
    let quantity: Int
}

struct CreateOrderRequest: Encodable {
    let pickupSlotId: UUID
    let items: [OrderItemRequest]
    let paymentMethod: String
}

struct OrderLine: Decodable {
    let mealId: UUID
    let mealName: String
    let quantity: Int
    let unitPrice: Decimal
    let lineTotal: Decimal
}

struct QuickOrder: Decodable, Identifiable {
    let id: UUID
    let buffetId: UUID
    let buffetName: String
    let queueNumber: Int

    let pickupCode: String?
    let customerName: String?
    let customerEmail: String?

    let pickupTime: Date
    let status: String
    let paymentMethod: String
    let paymentStatus: String
    let total: Decimal

    let orderedAt: Date?
    let items: [OrderLine]
}

struct OrderPage: Decodable {
    let content: [QuickOrder]
    let page: Int
    let size: Int
    let totalElements: Int64
    let totalPages: Int
}

struct OrderStatusRequest: Encodable {
    let status: String
}

struct CreateStaffRequest: Encodable {
    let username: String
    let email: String
    let temporaryPassword: String
}

struct StaffResponse: Decodable {
    let id: UUID
    let username: String
    let email: String
    let role: String
}

struct CreateBuffetRequest: Encodable {
    let name: String
    let location: String
    let ownerId: UUID
}

struct ActiveRequest: Encodable {
    let active: Bool
}

struct UserStatusResponse: Decodable {
    let id: UUID
    let username: String
    let email: String
    let role: String
    let active: Bool
}


struct DailyStatistics: Decodable {
    let date: String
    let orders: Int
}

struct Analytics: Decodable {
    let totalOrders: Int
    let completedOrders: Int
    let revenue: Decimal
    let averageOrderValue: Decimal
    let dailyStatistics: [DailyStatistics]
}
