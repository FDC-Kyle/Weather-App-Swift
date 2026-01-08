//
//  WeatherModel.swift
//  Weather-app
//
//  Created by FDC.Kyle-NC-IOS on 11/3/25.
//

import Foundation

struct WeatherResponse: Codable {
    let coord: Coordinates
    let weather: [Weather]
    let main: Main
    let wind: Wind
    let name: String
    let sys: System
    
    struct Coordinates: Codable {
        let lon: Double
        let lat: Double
    }
    
    struct Weather: Codable {
        let id: Int
        let main: String
        let description: String
        let icon: String
    }
    
    struct Main: Codable {
        let temp: Double
        let feelsLike: Double
        let tempMin: Double
        let tempMax: Double
        let humidity: Int
        let pressure: Int
        
        enum CodingKeys: String, CodingKey {
            case temp, humidity, pressure
            case feelsLike = "feels_like"
            case tempMin = "temp_min"
            case tempMax = "temp_max"
        }
    }
    
    struct Wind: Codable {
        let speed: Double
        let deg: Int?
    }
    
    struct System: Codable {
        let country: String
        let sunrise: Int
        let sunset: Int
    }
}

struct WeatherData {
    let cityName: String
    let country: String
    let temperature: Double
    let feelsLike: Double
    let description: String
    let icon: String
    let humidity: Int
    let windSpeed: Double
    let pressure: Int
    let minTemp: Double
    let maxTemp: Double
    
    var temperatureString: String {
        return String(format: "%.0f°", temperature)
    }
    
    var feelsLikeString: String {
        return String(format: "%.0f°", feelsLike)
    }
    
    var minTempString: String {
        return String(format: "%.0f°", minTemp)
    }
    
    var maxTempString: String {
        return String(format: "%.0f°", maxTemp)
    }
    
    var windSpeedString: String {
        return String(format: "%.1f m/s", windSpeed)
    }
}
