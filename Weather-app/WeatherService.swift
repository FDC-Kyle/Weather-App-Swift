//
//  WeatherService.swift
//  Weather-app
//
//  Created by FDC.Kyle-NC-IOS on 11/3/25.
//

import Foundation
import CoreLocation

class WeatherService {
    // Using OpenWeatherMap API - you can get a free API key from https://openweathermap.org/api
    private let baseURL = "base_url"
    private let apiKey = "api_key"
    
    func fetchWeatherByCity(_ city: String, completion: @escaping (Result<WeatherData, Error>) -> Void) {
        // Check if API key is set
        guard !apiKey.isEmpty else {
            let error = NSError(
                domain: "WeatherService",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "API key is required. Please add your OpenWeatherMap API key in WeatherService.swift. Get a free key at https://openweathermap.org/api"]
            )
            completion(.failure(error))
            return
        }
        
        // Properly encode the city name for URL
        guard let encodedCity = city.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) else {
            completion(.failure(NSError(domain: "WeatherService", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid city name"])))
            return
        }
        
        let urlString = "\(baseURL)?q=\(encodedCity)&units=metric&appid=\(apiKey)"
        
        guard let url = URL(string: urlString) else {
            completion(.failure(NSError(domain: "WeatherService", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])))
            return
        }
        
        // Debug: Print the URL (without API key for security)
        print("🌤️ Weather API Request: \(baseURL)?q=\(encodedCity)&units=metric&appid=***")
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("❌ Network Error: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            // Check HTTP response status
            if let httpResponse = response as? HTTPURLResponse {
                print("🌤️ HTTP Status Code: \(httpResponse.statusCode)")
                
                guard (200...299).contains(httpResponse.statusCode) else {
                    // Try to decode error message from API
                    if let data = data {
                        // Print the raw response for debugging
                        if let jsonString = String(data: data, encoding: .utf8) {
                            print("🌤️ API Error Response: \(jsonString)")
                        }
                        
                        if let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                            let errorMessage = errorResponse.message ?? "Unknown error"
                            print("🌤️ API Error Message: \(errorMessage)")
                            
                            // Check for common API key errors
                            if errorMessage.contains("Invalid API key") || errorMessage.contains("Invalid API Key") {
                                let error = NSError(
                                    domain: "WeatherService",
                                    code: httpResponse.statusCode,
                                    userInfo: [NSLocalizedDescriptionKey: "Invalid API Key. Please check your OpenWeatherMap API key at https://openweathermap.org/api"]
                                )
                                completion(.failure(error))
                            } else {
                                let error = NSError(
                                    domain: "WeatherService",
                                    code: httpResponse.statusCode,
                                    userInfo: [NSLocalizedDescriptionKey: errorMessage]
                                )
                                completion(.failure(error))
                            }
                        } else {
                            let error = NSError(
                                domain: "WeatherService",
                                code: httpResponse.statusCode,
                                userInfo: [NSLocalizedDescriptionKey: "HTTP Error: \(httpResponse.statusCode). Check console for details."]
                            )
                            completion(.failure(error))
                        }
                    } else {
                        let error = NSError(
                            domain: "WeatherService",
                            code: httpResponse.statusCode,
                            userInfo: [NSLocalizedDescriptionKey: "HTTP Error: \(httpResponse.statusCode) - No response data"]
                        )
                        completion(.failure(error))
                    }
                    return
                }
            }
            
            guard let data = data else {
                completion(.failure(NSError(domain: "WeatherService", code: 0, userInfo: [NSLocalizedDescriptionKey: "No data received"])))
                return
            }
            
            do {
                // Print raw response for debugging (first 500 chars)
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("🌤️ API Success Response: \(String(jsonString.prefix(500)))...")
                }
                
                let weatherResponse = try JSONDecoder().decode(WeatherResponse.self, from: data)
                let weatherData = WeatherData(
                    cityName: weatherResponse.name,
                    country: weatherResponse.sys.country,
                    temperature: weatherResponse.main.temp,
                    feelsLike: weatherResponse.main.feelsLike,
                    description: weatherResponse.weather.first?.description.capitalized ?? "",
                    icon: weatherResponse.weather.first?.icon ?? "",
                    humidity: weatherResponse.main.humidity,
                    windSpeed: weatherResponse.wind.speed,
                    pressure: weatherResponse.main.pressure,
                    minTemp: weatherResponse.main.tempMin,
                    maxTemp: weatherResponse.main.tempMax
                )
                print("🌤️ Successfully parsed weather for: \(weatherData.cityName)")
                completion(.success(weatherData))
            } catch let decodingError {
                // Provide more detailed error information
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("❌ Failed to decode JSON. Full Response: \(jsonString)")
                }
                print("❌ Decoding Error: \(decodingError)")
                if let decodingError = decodingError as? DecodingError {
                    print("❌ Decoding Error Details: \(decodingError)")
                }
                let error = NSError(
                    domain: "WeatherService",
                    code: 0,
                    userInfo: [
                        NSLocalizedDescriptionKey: "Failed to parse weather data: \(decodingError.localizedDescription). Check console for full response.",
                        NSUnderlyingErrorKey: decodingError
                    ]
                )
                completion(.failure(error))
            }
        }.resume()
    }
    
    func fetchWeatherByLocation(latitude: Double, longitude: Double, completion: @escaping (Result<WeatherData, Error>) -> Void) {
        // Check if API key is set
        guard !apiKey.isEmpty else {
            let error = NSError(
                domain: "WeatherService",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "API key is required. Please add your OpenWeatherMap API key in WeatherService.swift. Get a free key at https://openweathermap.org/api"]
            )
            completion(.failure(error))
            return
        }
        
        let urlString = "\(baseURL)?lat=\(latitude)&lon=\(longitude)&units=metric&appid=\(apiKey)"
        
        guard let url = URL(string: urlString) else {
            completion(.failure(NSError(domain: "WeatherService", code: 0, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])))
            return
        }
        
        print("🌤️ Weather API Request (Location): \(baseURL)?lat=\(latitude)&lon=\(longitude)&units=metric&appid=***")
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("❌ Network Error: \(error.localizedDescription)")
                completion(.failure(error))
                return
            }
            
            // Check HTTP response status
            if let httpResponse = response as? HTTPURLResponse {
                print("🌤️ HTTP Status Code: \(httpResponse.statusCode)")
                
                guard (200...299).contains(httpResponse.statusCode) else {
                    // Try to decode error message from API
                    if let data = data {
                        // Print the raw response for debugging
                        if let jsonString = String(data: data, encoding: .utf8) {
                            print("🌤️ API Error Response: \(jsonString)")
                        }
                        
                        if let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data) {
                            let errorMessage = errorResponse.message ?? "Unknown error"
                            print("🌤️ API Error Message: \(errorMessage)")
                            
                            // Check for common API key errors
                            if errorMessage.contains("Invalid API key") || errorMessage.contains("Invalid API Key") {
                                let error = NSError(
                                    domain: "WeatherService",
                                    code: httpResponse.statusCode,
                                    userInfo: [NSLocalizedDescriptionKey: "Invalid API Key. Please check your OpenWeatherMap API key at https://openweathermap.org/api"]
                                )
                                completion(.failure(error))
                            } else {
                                let error = NSError(
                                    domain: "WeatherService",
                                    code: httpResponse.statusCode,
                                    userInfo: [NSLocalizedDescriptionKey: errorMessage]
                                )
                                completion(.failure(error))
                            }
                        } else {
                            let error = NSError(
                                domain: "WeatherService",
                                code: httpResponse.statusCode,
                                userInfo: [NSLocalizedDescriptionKey: "HTTP Error: \(httpResponse.statusCode). Check console for details."]
                            )
                            completion(.failure(error))
                        }
                    } else {
                        let error = NSError(
                            domain: "WeatherService",
                            code: httpResponse.statusCode,
                            userInfo: [NSLocalizedDescriptionKey: "HTTP Error: \(httpResponse.statusCode) - No response data"]
                        )
                        completion(.failure(error))
                    }
                    return
                }
            }
            
            guard let data = data else {
                completion(.failure(NSError(domain: "WeatherService", code: 0, userInfo: [NSLocalizedDescriptionKey: "No data received"])))
                return
            }
            
            do {
                // Print raw response for debugging (first 500 chars)
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("🌤️ API Success Response: \(String(jsonString.prefix(500)))...")
                }
                
                let weatherResponse = try JSONDecoder().decode(WeatherResponse.self, from: data)
                let weatherData = WeatherData(
                    cityName: weatherResponse.name,
                    country: weatherResponse.sys.country,
                    temperature: weatherResponse.main.temp,
                    feelsLike: weatherResponse.main.feelsLike,
                    description: weatherResponse.weather.first?.description.capitalized ?? "",
                    icon: weatherResponse.weather.first?.icon ?? "",
                    humidity: weatherResponse.main.humidity,
                    windSpeed: weatherResponse.wind.speed,
                    pressure: weatherResponse.main.pressure,
                    minTemp: weatherResponse.main.tempMin,
                    maxTemp: weatherResponse.main.tempMax
                )
                print("🌤️ Successfully parsed weather for: \(weatherData.cityName)")
                completion(.success(weatherData))
            } catch let decodingError {
                // Provide more detailed error information
                if let jsonString = String(data: data, encoding: .utf8) {
                    print("❌ Failed to decode JSON. Full Response: \(jsonString)")
                }
                print("❌ Decoding Error: \(decodingError)")
                if let decodingError = decodingError as? DecodingError {
                    print("❌ Decoding Error Details: \(decodingError)")
                }
                let error = NSError(
                    domain: "WeatherService",
                    code: 0,
                    userInfo: [
                        NSLocalizedDescriptionKey: "Failed to parse weather data: \(decodingError.localizedDescription). Check console for full response.",
                        NSUnderlyingErrorKey: decodingError
                    ]
                )
                completion(.failure(error))
            }
        }.resume()
    }
}

// MARK: - API Error Response Model
struct APIErrorResponse: Codable {
    let cod: String?
    let message: String?
}
