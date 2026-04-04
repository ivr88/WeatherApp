import Foundation

struct DayWeather: Codable {
    let maxtempC: Double
    let mintempC: Double
    let avgtempC: Double
    let condition: Condition

    enum CodingKeys: String, CodingKey {
        case maxtempC = "maxtemp_c"
        case mintempC = "mintemp_c"
        case avgtempC = "avgtemp_c"
        case condition
    }
}
