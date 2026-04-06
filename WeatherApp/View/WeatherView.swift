import UIKit

final class WeatherView: UIView {

    let activityIndicator = UIActivityIndicatorView(style: .large)
    
    let currentPlaceLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 20, weight: .medium)
        label.textAlignment = .center
        label.text = "Текущее место"
        return label
    }()

    let cityLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 24, weight: .medium)
        label.textAlignment = .center
        return label
    }()

    let temperatureLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 24, weight: .bold)
        label.textAlignment = .center
        return label
    }()
    
    var hourlyCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 12
        layout.itemSize = CGSize(width: 70, height: 60)

        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.backgroundColor = .clear
        return collectionView
    }()

    var dailyTableView: UITableView = {
        let tableView = UITableView()
        tableView.separatorStyle = .none
        tableView.rowHeight = 50
        tableView.allowsSelection = false
        tableView.isScrollEnabled = false
        return tableView
    }()
    
    let errorLabel: UILabel = {
        let label = UILabel()
        label.text = "Нет соединения"
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.textAlignment = .center
        label.isHidden = true
        return label
    }()

    let retryButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Повторить", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 22
        button.clipsToBounds = true
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.isHidden = true
        return button
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError()
    }

    private func setupUI() {
        backgroundColor = .systemBackground
        activityIndicator.hidesWhenStopped = true

        [
            currentPlaceLabel,
            cityLabel,
            temperatureLabel,
            hourlyCollectionView,
            dailyTableView,
            errorLabel,
            retryButton,
            activityIndicator
        ]
        .forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            addSubview($0)
        }

        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: centerYAnchor),
            
            currentPlaceLabel.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 20),
            currentPlaceLabel.centerXAnchor.constraint(equalTo: centerXAnchor),

            cityLabel.topAnchor.constraint(equalTo: currentPlaceLabel.bottomAnchor, constant: 16),
            cityLabel.centerXAnchor.constraint(equalTo: centerXAnchor),

            temperatureLabel.topAnchor.constraint(equalTo: cityLabel.bottomAnchor, constant: 16),
            temperatureLabel.centerXAnchor.constraint(equalTo: centerXAnchor),

            hourlyCollectionView.topAnchor.constraint(equalTo: temperatureLabel.bottomAnchor, constant: 30),
            hourlyCollectionView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            hourlyCollectionView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            hourlyCollectionView.heightAnchor.constraint(equalToConstant: 80),

            dailyTableView.topAnchor.constraint(equalTo: hourlyCollectionView.bottomAnchor, constant: 30),
            dailyTableView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            dailyTableView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            dailyTableView.heightAnchor.constraint(equalToConstant: 180),

            errorLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            errorLabel.centerYAnchor.constraint(equalTo: centerYAnchor),

            retryButton.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 16),
            retryButton.centerXAnchor.constraint(equalTo: centerXAnchor),
            retryButton.widthAnchor.constraint(equalToConstant: 180),
            retryButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
}

extension WeatherView {
    func setupTableAndCollectionView() {
        hourlyCollectionView.register(HourlyCell.self, forCellWithReuseIdentifier: "HourlyCell")
    }
    
    func reloadData() {
        hourlyCollectionView.reloadData()
        dailyTableView.reloadData()
    }
}

extension WeatherView {
    func configure(with weather: WeatherResponse) {
        cityLabel.text = weather.location.name
        temperatureLabel.text = "\(Int(weather.current.tempC))°"
        errorLabel.isHidden = true
        retryButton.isHidden = true
    }

    func showLoading() {
        activityIndicator.startAnimating()
        errorLabel.isHidden = true
        retryButton.isHidden = true
    }

    func hideLoading() {
        activityIndicator.stopAnimating()
    }

    func showError() {
        errorLabel.isHidden = false
        retryButton.isHidden = false
    }
}


