import UIKit

final class HourlyCell: UICollectionViewCell {

    private let timeLabel = UILabel()
    private let tempLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)

        let stack = UIStackView(arrangedSubviews: [timeLabel, tempLabel])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 8

        contentView.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError()
    }

    func configure(time: String, temperature: Double) {
        timeLabel.text = String(time.suffix(5))
        tempLabel.text = "\(Int(temperature))°"
    }
}
