# Weather App

A beautiful, modern weather app for iOS built with Swift and UIKit.

## Features

- 🌍 **Location-based weather** - Get weather for your current location
- 🔍 **City search** - Search for weather in any city worldwide
- 🎨 **Dynamic UI** - Gradient backgrounds that change based on temperature
- 📊 **Detailed information** - Humidity, wind speed, pressure, and temperature range
- ✨ **Smooth animations** - Beautiful transitions and loading states

## Setup

### 1. Get an API Key

This app uses the [OpenWeatherMap API](https://openweathermap.org/api). You'll need a free API key:

1. Go to [https://openweathermap.org/api](https://openweathermap.org/api)
2. Sign up for a free account
3. Navigate to the API keys section
4. Copy your API key

### 2. Add Your API Key

Open `Weather-app/WeatherService.swift` and replace the empty `apiKey` string with your API key:

```swift
private let apiKey = "YOUR_API_KEY_HERE"
```

### 3. Build and Run

1. Open `Weather-app.xcodeproj` in Xcode
2. Select your target device or simulator
3. Build and run the project (⌘R)

## Usage

- **Location Weather**: Tap the location button to get weather for your current location
- **Search City**: Type a city name in the search bar and press enter
- The app will automatically request location permissions on first launch

## Design Features

- **Temperature-based gradients**: 
  - Cold (< 10°C): Blue tones
  - Moderate (10-25°C): Cyan/blue tones  
  - Warm (> 25°C): Orange/yellow tones
- **Glassmorphism cards**: Semi-transparent cards with blur effects
- **Large, readable typography**: Easy to read temperature and information
- **Weather icons**: Real weather icons from OpenWeatherMap

## Requirements

- iOS 13.0+
- Xcode 14.0+
- Swift 5.0+

## API Information

This app uses the OpenWeatherMap Current Weather Data API. The free tier includes:
- 60 calls/minute
- 1,000,000 calls/month

For more information, visit: https://openweathermap.org/price
