import Foundation

struct ForecastDay: Codable {
    let date: String
    let dateEpoch: Int
    let day: DayWeather
    let astro: Astro
    let hour: [CurrentWeather]

    enum CodingKeys: String, CodingKey {
        case date
        case dateEpoch = "date_epoch"
        case day, astro, hour
    }
}
