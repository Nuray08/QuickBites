import Foundation

private struct Problem: Decodable {
    let detail: String?
    let title: String?
}

enum APIError: LocalizedError {
    case invalidResponse
    case server(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse: return "Invalid server response."
        case .server(let message): return message
        }
    }
}

@MainActor
final class APIService {
    static let shared = APIService()

    // For the iPhone simulator and backend running on the same Mac.
    // For a real iPhone, replace this with your HTTPS deployment.
    private let baseURL = "http://127.0.0.1:8080/api"
    private let publicMenu = PublicMenuService()
    private(set) var isDemo = false
    private var token: String?
    private(set) var user: AuthUser?

    private init() {}

    // MARK: - Networking
    private func request<T: Decodable>(_ path: String, method: String = "GET",
                                      body: Data? = nil) async throws -> T {
        guard let url = URL(string: baseURL + path) else {
            throw APIError.invalidResponse
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 25
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let token = token {
            request.setValue("Bearer " + token, forHTTPHeaderField: "Authorization")
        }
        if let body = body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            let problem = try? JSONDecoder().decode(Problem.self, from: data)
            throw APIError.server(problem?.detail ?? problem?.title ?? "Server error: \(http.statusCode)")
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let value = try decoder.singleValueContainer().decode(String.self)
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = formatter.date(from: value) { return date }
            formatter.formatOptions = [.withInternetDateTime]
            guard let date = formatter.date(from: value) else { throw APIError.invalidResponse }
            return date
        }
        return try decoder.decode(T.self, from: data)
    }

    private func send<T: Decodable, B: Encodable>(_ path: String, _ body: B,
                                                  method: String = "POST") async throws -> T {
        try await request(path, method: method, body: JSONEncoder().encode(body))
    }

    // MARK: - Authentication
    func login(email: String, password: String) async throws {
        let response: AuthResponse = try await send("/auth/login", LoginRequest(email: email, password: password))
        token = response.accessToken
        user = response.user
    }

    func register(name: String, email: String, password: String) async throws {
        let response: AuthResponse = try await send("/auth/register", RegisterRequest(username: name, email: email, password: password))
        token = response.accessToken
        user = response.user
    }

    func enterDemo() {
        logout()
        isDemo = true
    }

    func logout() {
        isDemo = false
        publicMenu.reset()
        token = nil
        user = nil
        Cart.shared.clear()
    }

    // MARK: - Student
    func buffets() async throws -> [Buffet] {
        if isDemo { return [publicMenu.buffet] }
        return try await request("/buffets")
    }

    func menu(_ id: UUID) async throws -> BuffetMenu {
        if isDemo { return try await publicMenu.menu() }
        return try await request("/buffets/\(id)/menu")
    }

    func slots(_ id: UUID) async throws -> [PickupSlot] {
        if isDemo { return publicMenu.pickupSlots() }
        return try await request("/buffets/\(id)/pickup-slots")
    }

    func order(slot: UUID, items: [OrderItemRequest]) async throws -> QuickOrder {
        if isDemo { return try publicMenu.place(slot: slot, items: items) }
        return try await send("/orders", CreateOrderRequest(pickupSlotId: slot, items: items, paymentMethod: "PAY_AT_PICKUP"))
    }

    func orders() async throws -> [QuickOrder] {
        if isDemo { return publicMenu.history() }
        return try await request("/orders/mine")
    }

    // MARK: - Staff and admin
    func myBuffets() async throws -> [Buffet] { try await request("/buffets/mine") }

    func staffOrders(_ id: UUID) async throws -> [QuickOrder] {
        let page: OrderPage = try await request("/buffets/\(id)/orders?page=0&size=100")
        return page.content
    }

    func analytics(_ id: UUID, days: Int) async throws -> Analytics {
        try await request("/buffets/\(id)/analytics?days=\(days)")
    }

    func changeStatus(_ id: UUID, status: String) async throws -> QuickOrder {
        try await send("/orders/\(id)/status", OrderStatusRequest(status: status), method: "PATCH")
    }

    func createStaff(name: String, email: String, password: String) async throws -> StaffResponse {
        try await send("/admin/staff", CreateStaffRequest(username: name, email: email, temporaryPassword: password))
    }

    func createBuffet(name: String, location: String, owner: UUID) async throws -> Buffet {
        try await send("/admin/buffets", CreateBuffetRequest(name: name, location: location, ownerId: owner))
    }

    func changeActive(_ id: UUID, active: Bool) async throws -> UserStatusResponse {
        try await send("/admin/users/\(id)/active", ActiveRequest(active: active), method: "PATCH")
    }
}
