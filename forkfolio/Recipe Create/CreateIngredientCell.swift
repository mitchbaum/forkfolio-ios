//
//  CreateIngredientCell.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/12/26.
//
import UIKit

class CreateIngredientCell: UITableViewCell {
    static let reuseID = "CreateIngredientCell"
 
    let textField: UITextField = {
        let tf = UITextField()
        tf.attributedPlaceholder = NSAttributedString(string: "e.g. 1 cup flour", attributes: [.foregroundColor: UIColor.olive])
        tf.textColor = .brown
        tf.font = .systemFont(ofSize: 15)
        tf.borderStyle = .none
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
 
    let deleteButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: "minus.circle.fill")
        config.baseForegroundColor = .systemRed
        let btn = UIButton(configuration: config)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
 
    var onDelete: (() -> Void)?
 
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = UIColor.lightBg
        contentView.backgroundColor = UIColor.lightBg
        setupViews()
    }
 
    required init?(coder: NSCoder) { fatalError() }
 
    private func setupViews() {
        contentView.addSubview(deleteButton)
        contentView.addSubview(textField)
 
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
 
        NSLayoutConstraint.activate([
            deleteButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            deleteButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            deleteButton.widthAnchor.constraint(equalToConstant: 32),
            deleteButton.heightAnchor.constraint(equalToConstant: 32),
 
            textField.leadingAnchor.constraint(equalTo: deleteButton.trailingAnchor, constant: 8),
            textField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            textField.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            textField.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
 
    @objc private func deleteTapped() {
        onDelete?()
    }
}
