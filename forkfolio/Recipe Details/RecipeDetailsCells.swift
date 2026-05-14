//
//  RecipeDetailsCells.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/16/26.
//
import UIKit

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
    private var sectionLeading: NSLayoutConstraint!
    private var ingredientLeading: NSLayoutConstraint!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = UIColor.lightBg
        contentView.backgroundColor = UIColor.lightBg

        contentView.addSubview(checkbox)
        contentView.addSubview(ingredientLabel)

        checkbox.addTarget(self, action: #selector(toggleCheck), for: .touchUpInside)
        sectionLeading = ingredientLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor)
        ingredientLeading = ingredientLabel.leadingAnchor.constraint(equalTo: checkbox.trailingAnchor, constant: 8)

        NSLayoutConstraint.activate([
            checkbox.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            checkbox.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkbox.widthAnchor.constraint(equalToConstant: 32),
            checkbox.heightAnchor.constraint(equalToConstant: 32),

            ingredientLeading,
            ingredientLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            ingredientLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            ingredientLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(ingredient: String) {
        if ingredient.hasPrefix("SEC:") {
            let sectionTitle = ingredient.replacingOccurrences(of: "SEC:", with: "").trimmingCharacters(in: .whitespaces)
            checkbox.isHidden = true
            ingredientLabel.font = UIFont(name: "SourceSansPro-Light", size: 15)
            ingredientLabel.text = sectionTitle
            ingredientLeading.isActive = false
            sectionLeading.isActive = true
        } else {
            ingredientLabel.text = ingredient
            isChecked = false
            ingredientLabel.font = .systemFont(ofSize: 15, weight: .regular)
            updateCheckbox()
            checkbox.isHidden = false
            sectionLeading.isActive = false
            ingredientLeading.isActive = true
        }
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
    
    private var sectionLeading: NSLayoutConstraint!
    private var stepLeading: NSLayoutConstraint!

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = UIColor.lightBg
        contentView.backgroundColor = UIColor.lightBg

        contentView.addSubview(numberLabel)
        contentView.addSubview(stepLabel)
        
        sectionLeading = stepLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor)
        stepLeading = stepLabel.leadingAnchor.constraint(equalTo: numberLabel.trailingAnchor, constant: 8)

        NSLayoutConstraint.activate([
                numberLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
                numberLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
                numberLabel.widthAnchor.constraint(equalToConstant: 24),
                numberLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12),

                stepLeading,
                stepLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
                stepLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
                stepLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
            ])
    }

    required init?(coder: NSCoder) { fatalError() }

    func configure(index: Int, step: String) {
        if step.hasPrefix("SEC:") {
            let sectionTitle = step.replacingOccurrences(of: "SEC:", with: "").trimmingCharacters(in: .whitespaces)
            numberLabel.isHidden = true
            stepLabel.font = UIFont(name: "SourceSansPro-Light", size: 15)
            stepLabel.text = sectionTitle
            stepLeading.isActive = false
            sectionLeading.isActive = true
        } else {
            numberLabel.isHidden = false
            numberLabel.text = "\(index)."
            stepLabel.font = .systemFont(ofSize: 15, weight: .regular)
            stepLabel.text = step
            sectionLeading.isActive = false
            stepLeading.isActive = true
        }
    }
}
