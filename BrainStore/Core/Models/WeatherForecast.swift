import Foundation

struct WeatherForecast: Codable {
    var location: String
    var fetchedAt: Date
    var days: [DayForecast]

    var promptDescription: String {
        days.map { day in
            let formatter = DateFormatter()
            formatter.dateFormat = "EEEE"
            return "\(formatter.string(from: day.date)): \(day.condition), High \(Int(day.tempHigh))°F / Low \(Int(day.tempLow))°F"
        }.joined(separator: "\n")
    }
}

struct DayForecast: Codable, Identifiable {
    var id: String { date.formatted() }
    var date: Date
    var condition: String
    var weatherCode: Int
    var tempHigh: Double
    var tempLow: Double

    var sfSymbol: String {
        switch weatherCode {
        case 0: return "sun.max.fill"
        case 1, 2: return "cloud.sun.fill"
        case 3: return "cloud.fill"
        case 45, 48: return "cloud.fog.fill"
        case 51...67: return "cloud.rain.fill"
        case 71...77: return "cloud.snow.fill"
        case 80...82: return "cloud.heavyrain.fill"
        case 85, 86: return "cloud.snow.fill"
        case 95: return "cloud.bolt.rain.fill"
        default: return "cloud.fill"
        }
    }
}

// Open-Meteo API response models
struct OpenMeteoResponse: Codable {
    var daily: OpenMeteoDailyData
}

struct OpenMeteoDailyData: Codable {
    var time: [String]
    var weathercode: [Int]
    var temperature2mMax: [Double]
    var temperature2mMin: [Double]

    enum CodingKeys: String, CodingKey {
        case time, weathercode
        case temperature2mMax = "temperature_2m_max"
        case temperature2mMin = "temperature_2m_min"
    }
}
