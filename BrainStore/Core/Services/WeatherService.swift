import Foundation

class WeatherService {
    private let cacheKey = "weatherForecastCache"
    private let cacheDuration: TimeInterval = 3600 // 1 hour

    func fetchForecast(
        latitude: Double = Constants.Store.latitude,
        longitude: Double = Constants.Store.longitude
    ) async throws -> WeatherForecast {

        // Return cached forecast if still fresh
        if let cached = loadCachedForecast() {
            return cached
        }

        let urlString = "https://api.open-meteo.com/v1/forecast?latitude=\(latitude)&longitude=\(longitude)&daily=weathercode,temperature_2m_max,temperature_2m_min&forecast_days=7&temperature_unit=fahrenheit&timezone=America%2FChicago"

        guard let url = URL(string: urlString) else {
            throw WeatherError.invalidURL
        }

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw WeatherError.badResponse
        }

        let openMeteoResponse = try JSONDecoder().decode(OpenMeteoResponse.self, from: data)
        let forecast = parseForecast(from: openMeteoResponse)

        cacheForecast(forecast)
        return forecast
    }

    private func parseForecast(from response: OpenMeteoResponse) -> WeatherForecast {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        let days = zip(
            response.daily.time,
            zip(response.daily.weathercode, zip(response.daily.temperature2mMax, response.daily.temperature2mMin))
        ).map { time, rest in
            let (code, temps) = rest
            let (high, low) = temps
            return DayForecast(
                date: formatter.date(from: time) ?? Date(),
                condition: conditionName(for: code),
                weatherCode: code,
                tempHigh: high,
                tempLow: low
            )
        }

        return WeatherForecast(location: Constants.Store.location, fetchedAt: Date(), days: days)
    }

    private func conditionName(for code: Int) -> String {
        switch code {
        case 0: return "Clear"
        case 1, 2: return "Partly Cloudy"
        case 3: return "Overcast"
        case 45, 48: return "Foggy"
        case 51...67: return "Rain"
        case 71...77: return "Snow"
        case 80...82: return "Heavy Rain"
        case 85, 86: return "Heavy Snow"
        case 95: return "Thunderstorm"
        default: return "Cloudy"
        }
    }

    // MARK: - Cache

    private func cacheForecast(_ forecast: WeatherForecast) {
        if let data = try? JSONEncoder().encode(forecast) {
            UserDefaults.standard.set(data, forKey: cacheKey)
            UserDefaults.standard.set(Date(), forKey: "\(cacheKey)_timestamp")
        }
    }

    private func loadCachedForecast() -> WeatherForecast? {
        guard
            let timestamp = UserDefaults.standard.object(forKey: "\(cacheKey)_timestamp") as? Date,
            Date().timeIntervalSince(timestamp) < cacheDuration,
            let data = UserDefaults.standard.data(forKey: cacheKey),
            let forecast = try? JSONDecoder().decode(WeatherForecast.self, from: data)
        else { return nil }
        return forecast
    }
}

enum WeatherError: LocalizedError {
    case invalidURL, badResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid weather API URL."
        case .badResponse: return "Weather API returned an unexpected response."
        }
    }
}
