//
//  ViewController.swift
//  Weather-app
//
//  Created by FDC.Kyle-NC-IOS on 11/3/25.
//

import UIKit
import CoreLocation

class ViewController: UIViewController {

    // MARK: - Properties
    private let weatherService = WeatherService()
    private let locationManager = CLLocationManager()
    private var currentWeather: WeatherData?
    
    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let gradientLayer: CAGradientLayer = {
        let layer = CAGradientLayer()
        layer.colors = [
            UIColor(red: 0.3, green: 0.5, blue: 0.9, alpha: 1.0).cgColor,
            UIColor(red: 0.6, green: 0.8, blue: 1.0, alpha: 1.0).cgColor
        ]
        layer.locations = [0.0, 1.0]
        return layer
    }()
    
    private let searchBar: UISearchBar = {
        let searchBar = UISearchBar()
        searchBar.translatesAutoresizingMaskIntoConstraints = false
        searchBar.placeholder = "Search city..."
        searchBar.searchBarStyle = .minimal
        searchBar.backgroundImage = UIImage()
        return searchBar
    }()
    
    private let locationButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setImage(UIImage(systemName: "location.fill"), for: .normal)
        button.tintColor = .white
        button.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        button.layer.cornerRadius = 25
        button.widthAnchor.constraint(equalToConstant: 50).isActive = true
        button.heightAnchor.constraint(equalToConstant: 50).isActive = true
        return button
    }()
    
    private let cityLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 32, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.text = "Loading..."
        return label
    }()
    
    private let countryLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.textColor = .white.withAlphaComponent(0.8)
        label.textAlignment = .center
        return label
    }()
    
    private let temperatureLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 100, weight: .thin)
        label.textColor = .white
        label.textAlignment = .center
        label.text = "--°"
        return label
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 24, weight: .medium)
        label.textColor = .white
        label.textAlignment = .center
        label.text = "--"
        return label
    }()
    
    private let weatherIconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .white
        return imageView
    }()
    
    private let feelsLikeLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textColor = .white.withAlphaComponent(0.8)
        label.textAlignment = .center
        label.text = "Feels like --°"
        return label
    }()
    
    private let detailsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.distribution = .fillEqually
        return stackView
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.color = .white
        indicator.hidesWhenStopped = true
        return indicator
    }()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupLocationManager()
        setupSearchBar()
        fetchLocationWeather()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientLayer.frame = view.bounds
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.layer.insertSublayer(gradientLayer, at: 0)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        
        contentView.addSubview(searchBar)
        contentView.addSubview(locationButton)
        contentView.addSubview(cityLabel)
        contentView.addSubview(countryLabel)
        contentView.addSubview(weatherIconImageView)
        contentView.addSubview(temperatureLabel)
        contentView.addSubview(descriptionLabel)
        contentView.addSubview(feelsLikeLabel)
        contentView.addSubview(detailsStackView)
        contentView.addSubview(loadingIndicator)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            searchBar.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            searchBar.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            searchBar.trailingAnchor.constraint(equalTo: locationButton.leadingAnchor, constant: -12),
            
            locationButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            locationButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            cityLabel.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 40),
            cityLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            cityLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            countryLabel.topAnchor.constraint(equalTo: cityLabel.bottomAnchor, constant: 8),
            countryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            countryLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            weatherIconImageView.topAnchor.constraint(equalTo: countryLabel.bottomAnchor, constant: 30),
            weatherIconImageView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            weatherIconImageView.widthAnchor.constraint(equalToConstant: 120),
            weatherIconImageView.heightAnchor.constraint(equalToConstant: 120),
            
            temperatureLabel.topAnchor.constraint(equalTo: weatherIconImageView.bottomAnchor, constant: 20),
            temperatureLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            temperatureLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            descriptionLabel.topAnchor.constraint(equalTo: temperatureLabel.bottomAnchor, constant: 10),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            feelsLikeLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 8),
            feelsLikeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            feelsLikeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            detailsStackView.topAnchor.constraint(equalTo: feelsLikeLabel.bottomAnchor, constant: 40),
            detailsStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            detailsStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            detailsStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -40),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
        
        locationButton.addTarget(self, action: #selector(locationButtonTapped), for: .touchUpInside)
    }
    
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }
    
    private func setupSearchBar() {
        searchBar.delegate = self
        if let textField = searchBar.value(forKey: "searchField") as? UITextField {
            textField.textColor = .white
            textField.backgroundColor = UIColor.white.withAlphaComponent(0.2)
            textField.layer.cornerRadius = 10
            textField.attributedPlaceholder = NSAttributedString(
                string: "Search city...",
                attributes: [NSAttributedString.Key.foregroundColor: UIColor.white.withAlphaComponent(0.6)]
            )
            if let leftView = textField.leftView as? UIImageView {
                leftView.tintColor = .white.withAlphaComponent(0.6)
            }
        }
    }
    
    private func createDetailCard(title: String, value: String, icon: String) -> UIView {
        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.backgroundColor = UIColor.white.withAlphaComponent(0.15)
        card.layer.cornerRadius = 16
        card.layer.masksToBounds = true
        
        let iconImageView = UIImageView(image: UIImage(systemName: icon))
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.tintColor = .white
        iconImageView.contentMode = .scaleAspectFit
        
        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 14, weight: .medium)
        titleLabel.textColor = .white.withAlphaComponent(0.8)
        
        let valueLabel = UILabel()
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 20, weight: .semibold)
        valueLabel.textColor = .white
        
        card.addSubview(iconImageView)
        card.addSubview(titleLabel)
        card.addSubview(valueLabel)
        
        NSLayoutConstraint.activate([
            iconImageView.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            iconImageView.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 24),
            iconImageView.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            titleLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            
            valueLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 12),
            valueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            valueLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            
            card.heightAnchor.constraint(equalToConstant: 80)
        ])
        
        return card
    }
    
    private func updateGradient(for temperature: Double) {
        let colors: [CGColor]
        if temperature < 10 {
            // Cold - blue tones
            colors = [
                UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0).cgColor,
                UIColor(red: 0.4, green: 0.6, blue: 0.9, alpha: 1.0).cgColor
            ]
        } else if temperature < 25 {
            // Moderate - cyan/blue tones
            colors = [
                UIColor(red: 0.3, green: 0.5, blue: 0.9, alpha: 1.0).cgColor,
                UIColor(red: 0.5, green: 0.7, blue: 1.0, alpha: 1.0).cgColor
            ]
        } else {
            // Warm - orange/yellow tones
            colors = [
                UIColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0).cgColor,
                UIColor(red: 1.0, green: 0.8, blue: 0.4, alpha: 1.0).cgColor
            ]
        }
        
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        gradientLayer.colors = colors
        CATransaction.commit()
    }
    
    private func updateUI(with weather: WeatherData) {
        currentWeather = weather
        
        cityLabel.text = weather.cityName
        countryLabel.text = weather.country
        temperatureLabel.text = weather.temperatureString
        descriptionLabel.text = weather.description
        feelsLikeLabel.text = "Feels like \(weather.feelsLikeString)"
        
        // Load weather icon
        if let iconURL = URL(string: "https://openweathermap.org/img/wn/\(weather.icon)@2x.png") {
            URLSession.shared.dataTask(with: iconURL) { [weak self] data, _, _ in
                if let data = data, let image = UIImage(data: data) {
                    DispatchQueue.main.async {
                        self?.weatherIconImageView.image = image
                    }
                }
            }.resume()
        }
        
        // Update gradient based on temperature
        updateGradient(for: weather.temperature)
        
        // Update detail cards
        detailsStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let humidityCard = createDetailCard(title: "Humidity", value: "\(weather.humidity)%", icon: "humidity")
        let windCard = createDetailCard(title: "Wind Speed", value: weather.windSpeedString, icon: "wind")
        let pressureCard = createDetailCard(title: "Pressure", value: "\(weather.pressure) hPa", icon: "gauge")
        let tempRangeCard = createDetailCard(title: "Temperature Range", value: "\(weather.minTempString) - \(weather.maxTempString)", icon: "thermometer")
        
        detailsStackView.addArrangedSubview(humidityCard)
        detailsStackView.addArrangedSubview(windCard)
        detailsStackView.addArrangedSubview(pressureCard)
        detailsStackView.addArrangedSubview(tempRangeCard)
        
        // Animate appearance
        UIView.animate(withDuration: 0.3) {
            self.cityLabel.alpha = 1.0
            self.temperatureLabel.alpha = 1.0
            self.descriptionLabel.alpha = 1.0
        }
    }
    
    // MARK: - Actions
    @objc private func locationButtonTapped() {
        fetchLocationWeather()
    }
    
    private func fetchLocationWeather() {
        let status = locationManager.authorizationStatus
        
        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            loadingIndicator.startAnimating()
            locationManager.requestLocation()
        case .denied, .restricted:
            showAlert(title: "Location Access Denied", message: "Please enable location access in Settings to get weather for your current location.")
            // Default to a popular city
            fetchWeatherForCity("London")
        @unknown default:
            fetchWeatherForCity("London")
        }
    }
    
    private func fetchWeatherForCity(_ city: String) {
        loadingIndicator.startAnimating()
        cityLabel.alpha = 0.5
        temperatureLabel.alpha = 0.5
        descriptionLabel.alpha = 0.5
        
        weatherService.fetchWeatherByCity(city) { [weak self] result in
            DispatchQueue.main.async {
                self?.loadingIndicator.stopAnimating()
                
                switch result {
                case .success(let weather):
                    self?.updateUI(with: weather)
                case .failure(let error):
                    self?.showAlert(title: "Error", message: "Failed to fetch weather: \(error.localizedDescription)")
                    self?.cityLabel.alpha = 1.0
                    self?.temperatureLabel.alpha = 1.0
                    self?.descriptionLabel.alpha = 1.0
                }
            }
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - CLLocationManagerDelegate
extension ViewController: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        locationManager.stopUpdatingLocation()
        
        weatherService.fetchWeatherByLocation(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude) { [weak self] result in
            DispatchQueue.main.async {
                self?.loadingIndicator.stopAnimating()
                
                switch result {
                case .success(let weather):
                    self?.updateUI(with: weather)
                case .failure(let error):
                    self?.showAlert(title: "Error", message: "Failed to fetch weather: \(error.localizedDescription)")
                }
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        loadingIndicator.stopAnimating()
        showAlert(title: "Location Error", message: "Failed to get your location. Showing default city.")
        fetchWeatherForCity("London")
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            loadingIndicator.startAnimating()
            manager.requestLocation()
        }
    }
}

// MARK: - UISearchBarDelegate
extension ViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let city = searchBar.text, !city.isEmpty else { return }
        searchBar.resignFirstResponder()
        fetchWeatherForCity(city)
    }
}
