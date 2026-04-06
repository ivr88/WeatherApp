import UIKit
import CoreLocation

final class WeatherViewController: UIViewController {

    private let weatherView = WeatherView()
    private let networkService = NetworkService()
    private let locationManager = CLLocationManager()
    private let defaultLatitude = 55.7558
    private let defaultLongitude = 37.6176
    private var hourlyWeather: [CurrentWeather] = []
    private var dailyWeather: [ForecastDay] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        view.addSubview(weatherView)
        setupLayout()
        setupLocation()
        setupActions()
        setupDelegates()
        weatherView.setupTableAndCollectionView()
    }
}

//MARK: - Настройка расположения weatherView
private extension WeatherViewController {
    private func setupLayout() {
        weatherView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            weatherView.topAnchor.constraint(equalTo: view.topAnchor),
            weatherView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            weatherView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            weatherView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
}

//MARK: - Работа с запросами из сети
private extension WeatherViewController {
    func fetchWeather(latitude: Double, longitude: Double) {
        weatherView.showLoading()

        Task {
            do {
                let weather = try await networkService.fetchWeather(
                    latitude: latitude,
                    longitude: longitude
                )

                await MainActor.run {
                    self.weatherView.hideLoading()
                    self.prepareWeatherData(weather)
                    self.weatherView.configure(with: weather)
                    self.weatherView.reloadData()
                }

            } catch {
                await MainActor.run {
                    self.weatherView.hideLoading()
                    self.weatherView.showError()
                }
            }
        }
    }
}

//MARK: - Работа с геолокацией
extension WeatherViewController: CLLocationManagerDelegate {
    func setupLocation() {
        locationManager.delegate = self

        switch locationManager.authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()

        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.requestLocation()

        case .denied, .restricted:
            fetchWeather(
                latitude: defaultLatitude,
                longitude: defaultLongitude
            )

        @unknown default:
            break
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
            
        case .denied, .restricted:
            fetchWeather(
                latitude: defaultLatitude,
                longitude: defaultLongitude
            )
            
        default:
            break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else {
            fetchWeather(
                latitude: defaultLatitude,
                longitude: defaultLongitude
            )
            return
        }
        
        fetchWeather(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude
        )
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        fetchWeather(
            latitude: defaultLatitude,
            longitude: defaultLongitude
        )
    }
}

//MARK: - Настройка логики работы кнопки
private extension WeatherViewController {
    func setupActions() {
        weatherView.errorview.retryButton.addTarget(self, action: #selector(retryTapped),for: .touchUpInside)
    }
    
    @objc func retryTapped() {
        setupLocation()
    }
}

//MARK: - Подготовка данных
private extension WeatherViewController {
    private func prepareWeatherData(_ weather: WeatherResponse) {
        let forecastDays = weather.forecast.forecastday

        guard forecastDays.count >= 2 else { return }

        let todayHours = forecastDays[0].hour
        let tomorrowHours = forecastDays[1].hour

        let currentHour = Calendar.current.component(.hour, from: Date())

        hourlyWeather = todayHours.filter {
            guard let time = $0.time else { return false }
            let hour = extractHour(from: time)
            return hour >= currentHour
        } + tomorrowHours

        dailyWeather = Array(forecastDays.prefix(3))
    }
    
    private func extractHour(from timeString: String) -> Int {
        let parts = timeString.split(separator: " ")
        guard parts.count > 1 else { return 0 }

        let hourPart = parts[1].split(separator: ":").first
        return Int(hourPart ?? "0") ?? 0
    }
}

//MARK: - Настройка UITableViewDelegate/UICollectionViewDelegate
extension WeatherViewController: UITableViewDelegate, UICollectionViewDelegate {
    func setupDelegates() {
        weatherView.hourlyCollectionView.delegate = self
        weatherView.hourlyCollectionView.dataSource = self

        weatherView.dailyTableView.delegate = self
        weatherView.dailyTableView.dataSource = self
    }
}

//MARK: - Настройка UICollectionViewDataSource
extension WeatherViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        hourlyWeather.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HourlyCell", for: indexPath) as! HourlyCell
        let item = hourlyWeather[indexPath.item]
        cell.configure(time: item.time ?? "", temperature: item.tempC)
        return cell
    }
}

//MARK: - Настройка UITableViewDataSource
extension WeatherViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dailyWeather.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let identifier = "DailyCell"
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier)
            ?? UITableViewCell(style: .value1, reuseIdentifier: identifier)
        let day = dailyWeather[indexPath.row]
        cell.textLabel?.text = formatDate(day.date)
        cell.detailTextLabel?.text = "\(Int(day.day.maxtempC))° / \(Int(day.day.mintempC))°"
        cell.detailTextLabel?.textColor = .label
        return cell
    }
}

//MARK: - Натсройка формата отображения даты
extension WeatherViewController {
    private func formatDate(_ dateString: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"

        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "dd.MM.yy"

        guard let date = inputFormatter.date(from: dateString) else {
            return dateString
        }

        return outputFormatter.string(from: date)
    }
}
