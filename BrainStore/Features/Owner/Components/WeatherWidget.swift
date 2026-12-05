import SwiftUI

struct WeatherWidget: View {
    let forecast: WeatherForecast

    var body: some View {
        VStack(alignment: .leading, spacing: BrainStoreSpacing.small) {
            HStack {
                Image(systemName: "cloud.sun.fill")
                    .foregroundColor(BrainStoreColors.accent)
                Text("7-Day Forecast — \(forecast.location)")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(BrainStoreColors.textSecondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: BrainStoreSpacing.medium) {
                    ForEach(forecast.days) { day in
                        DayWeatherCell(day: day)
                    }
                }
            }
        }
        .padding(BrainStoreSpacing.medium)
        .background(BrainStoreColors.secondaryBackground)
        .cornerRadius(BrainStoreSpacing.cornerRadius)
    }
}

struct DayWeatherCell: View {
    let day: DayForecast

    var body: some View {
        VStack(spacing: 4) {
            Text(dayLabel)
                .font(.caption.weight(.semibold))
                .foregroundColor(BrainStoreColors.textSecondary)
            Image(systemName: day.sfSymbol)
                .font(.title3)
                .foregroundColor(iconColor)
            Text("\(Int(day.tempHigh))°")
                .font(.caption.weight(.bold))
            Text("\(Int(day.tempLow))°")
                .font(.caption2)
                .foregroundColor(BrainStoreColors.textSecondary)
        }
        .frame(width: 44)
    }

    private var dayLabel: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: day.date)
    }

    private var iconColor: Color {
        switch day.weatherCode {
        case 0, 1: return .yellow
        case 51...86: return .blue
        default: return .gray
        }
    }
}
