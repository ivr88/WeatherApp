import Foundation

enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case badStatusCode(Int)
    case decodingFailed
}

final class NetworkService {

    private let apiKey = "fa8b3df74d4042b9aa7135114252304"
    private let urlSession: URLSession
    private lazy var decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        return decoder
    }()

    init(urlSession: URLSession = .shared) {
        self.urlSession = urlSession
    }
    
    private func buildURL(latitude: Double,longitude: Double) -> URL? {
        
        var components = URLComponents()

        components.scheme = "https"
        components.host = "api.weatherapi.com"
        components.path = "/v1/forecast.json"

        components.queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "q", value: "\(latitude),\(longitude)"),
            URLQueryItem(name: "days", value: "3")
        ]

        return components.url
    }

    func fetchWeather(latitude: Double, longitude: Double) async throws -> WeatherResponse {
        
        guard let url = buildURL(latitude: latitude, longitude: longitude) else {
            throw NetworkError.invalidURL
        }

        let (data, response) = try await urlSession.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.badStatusCode(httpResponse.statusCode)
        }

        do {
            return try decoder.decode(WeatherResponse.self, from: data)
        } catch {
            throw NetworkError.decodingFailed
        }
    }
}
