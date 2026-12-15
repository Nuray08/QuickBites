import Foundation

protocol MealServiceProtocol {
    func fetchMeals(search: String?, completion: @escaping (Result<[Meal], Error>) -> Void)
    func fetchMeal(id: String, completion: @escaping (Result<Meal, Error>) -> Void)
}

final class MealService: MealServiceProtocol {
    private let session: URLSession
    private let decoder = JSONDecoder()
    private let baseURL = URL(string: "https://www.themealdb.com/api/json/v1/1")

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchMeals(search: String?, completion: @escaping (Result<[Meal], Error>) -> Void) {
        let terms = search.map { [$0] } ?? ["chicken", "beef", "pasta", "fish", "rice"]
        let group = DispatchGroup()
        let lock = NSLock()
        var collected: [Meal] = []
        var failures: [Error] = []

        for term in terms {
            group.enter()
            guard let baseURL, var components = URLComponents(url: baseURL.appendingPathComponent("search.php"), resolvingAgainstBaseURL: false) else {
                group.leave()
                continue
            }
            components.queryItems = [URLQueryItem(name: "s", value: term)]
            guard let url = components.url else { group.leave(); continue }
            session.dataTask(with: url) { [decoder] data, response, error in
                defer { group.leave() }
                if let error { lock.lock(); failures.append(error); lock.unlock(); return }
                guard let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode), let data else {
                    lock.lock(); failures.append(URLError(.badServerResponse)); lock.unlock(); return
                }
                do {
                    let result = try decoder.decode(MealResponse.self, from: data)
                    lock.lock(); collected.append(contentsOf: result.meals ?? []); lock.unlock()
                } catch {
                    lock.lock(); failures.append(error); lock.unlock()
                }
            }.resume()
        }

        group.notify(queue: .main) {
            let unique = Dictionary(grouping: collected, by: \.id).compactMap { $0.value.first }
            if unique.isEmpty, let error = failures.first { completion(.failure(error)) }
            else { completion(.success(unique.sorted { $0.name < $1.name })) }
        }
    }

    func fetchMeal(id: String, completion: @escaping (Result<Meal, Error>) -> Void) {
        guard let baseURL else { completion(.failure(URLError(.badURL))); return }
        var components = URLComponents(url: baseURL.appendingPathComponent("lookup.php"), resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "i", value: id)]
        guard let url = components?.url else { completion(.failure(URLError(.badURL))); return }
        session.dataTask(with: url) { [decoder] data, response, error in
            let result: Result<Meal, Error>
            if let error { result = .failure(error) }
            else if let response = response as? HTTPURLResponse, (200..<300).contains(response.statusCode), let data {
                do {
                    guard let meal = try decoder.decode(MealResponse.self, from: data).meals?.first else {
                        throw URLError(.cannotParseResponse)
                    }
                    result = .success(meal)
                } catch { result = .failure(error) }
            } else { result = .failure(URLError(.badServerResponse)) }
            DispatchQueue.main.async { completion(result) }
        }.resume()
    }
}
