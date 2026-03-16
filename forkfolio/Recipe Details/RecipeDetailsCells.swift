//
//  RecipeDetailsCells.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/16/26.
//
import UIKit

class DetailsStepCell: UITableViewCell {
    static let reuseID = "DetailsStepCell"

    let numberLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = .systemFont(ofSize: 15, weight: .semibold)
        lbl.textColor = UIColor.olive
        lbl.textAlignment = .center
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    let stepLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = .systemFont(ofSize: 15)
        lbl.textColor = UIColor.brown
        lbl.numberOfLines = 0
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = UIColor.lightBg
        contentView.backgroundColor = UIColor.lightBg

        contentView.addSubview(numberLabel)
        contentView.addSubview(stepLabel)

        NSLayoutConstraint.activate([
            numberLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            numberLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            numberLabel.widthAnchor.constraint(equalToConstant: 24),

            stepLabel.leadingAnchor.constraint(equalTo: numberLabel.trailingAnchor, constant: 8),
            stepLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stepLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            stepLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(index: Int, step: String) {
        numberLabel.text = "\(index)."
        stepLabel.text = step
    }
}

class DetailsIngredientCell: UITableViewCell {
    static let reuseID = "DetailsIngredientCell"

    private let checkbox: UIButton = {
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: "circle")
        config.baseForegroundColor = UIColor.olive
        let btn = UIButton(configuration: config)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()

    let ingredientLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = .systemFont(ofSize: 15)
        lbl.textColor = UIColor.brown
        lbl.numberOfLines = 0
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()

    private var isChecked = false

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = UIColor.lightBg
        contentView.backgroundColor = UIColor.lightBg

        contentView.addSubview(checkbox)
        contentView.addSubview(ingredientLabel)

        checkbox.addTarget(self, action: #selector(toggleCheck), for: .touchUpInside)

        NSLayoutConstraint.activate([
            checkbox.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            checkbox.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkbox.widthAnchor.constraint(equalToConstant: 32),
            checkbox.heightAnchor.constraint(equalToConstant: 32),

            ingredientLabel.leadingAnchor.constraint(equalTo: checkbox.trailingAnchor, constant: 8),
            ingredientLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            ingredientLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            ingredientLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(ingredient: String) {
        ingredientLabel.text = ingredient
        isChecked = false
        updateCheckbox()
    }

    @objc private func toggleCheck() {
        isChecked.toggle()
        updateCheckbox()

        // Strike through text when checked
        let attributes: [NSAttributedString.Key: Any] = isChecked
            ? [.strikethroughStyle: NSUnderlineStyle.single.rawValue, .foregroundColor: UIColor.secondaryLabel]
            : [.foregroundColor: UIColor.brown]
        ingredientLabel.attributedText = NSAttributedString(string: ingredientLabel.text ?? "", attributes: attributes)
    }

    private func updateCheckbox() {
        let imageName = isChecked ? "checkmark.circle.fill" : "circle"
        var config = checkbox.configuration
        config?.image = UIImage(systemName: imageName)
        checkbox.configuration = config
    }
}
