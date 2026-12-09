//
//  CreateIngredientCell.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/12/26.
//
import UIKit
extension CreateIngredientCell: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        Utilities.textViewDidBeginEditing(textView)
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        Utilities.textViewDidEndEditing(textView)
    }
    
    func textViewDidChange(_ textView: UITextView) {
        onTextChanged?(textView.text)
        onHeightChanged?()
    }
    

}

class CreateIngredientCell: UITableViewCell {
    static let reuseID = "CreateIngredientCell"
 
    var onTextChanged: ((String) -> Void)?
    var onHeightChanged: (() -> Void)?
    

    let textField: UITextView = {
        let tv = UITextView()
        tv.textContainerInset = UIEdgeInsets(top: 13, left: 0, bottom: 13, right: 0)
        tv.textContainer.lineFragmentPadding = 0
        tv.textColor = UIColor.olive
        tv.backgroundColor = UIColor.lightBg
        tv.isScrollEnabled = false
        tv.font = .systemFont(ofSize: 15)
        tv.borderStyle = .none
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
 
    let deleteButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: "minus.circle.fill")
        config.baseForegroundColor = .systemRed
        let btn = UIButton(configuration: config)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    let setSectionButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: "plus.rectangle.on.rectangle")
        config.baseForegroundColor = UIColor.olive
        let btn = UIButton(configuration: config)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
 
    var onDelete: (() -> Void)?
    var onSetHeader:  ((String) -> Void)?
 
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = UIColor.lightBg
        contentView.backgroundColor = UIColor.lightBg
        textField.delegate = self
        setupViews()
    }
    
    func configure(index: Int) {
        let isSection = textField.font?.isBold == true
        if textField.text.isEmpty {
            if isSection {
                textField.text = Utilities.HEADER_PLACEHOLDER
            } else {
                textField.text = Utilities.INGREDIENT_PLACEHOLDER
            }
            textField.textColor = UIColor.olive
        }
    }
    
    func configureHeader(with raw: String) {
        let isHeader = raw.hasPrefix("SEC:")
        textField.text = isHeader ? String(raw.dropFirst(4)).trimmingCharacters(in: .whitespaces) : raw
        textField.font = .systemFont(ofSize: 16, weight: isHeader ? .bold : .regular)
        textField.accessibilityHint = isHeader ? "section" : nil
    }
 
 
    required init?(coder: NSCoder) { fatalError() }
 
    private func setupViews() {
        contentView.addSubview(deleteButton)
        contentView.addSubview(textField)
        contentView.addSubview(setSectionButton)
 
        deleteButton.addTarget(self, action: #selector(deleteTapped), for: .touchUpInside)
        setSectionButton.addTarget(self, action: #selector(setHeaderTapped), for: .touchUpInside)
 
        NSLayoutConstraint.activate([
            deleteButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            deleteButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            deleteButton.widthAnchor.constraint(equalToConstant: 32),
            deleteButton.heightAnchor.constraint(equalToConstant: 32),
 
            textField.leadingAnchor.constraint(equalTo: deleteButton.trailingAnchor, constant: 8),
            textField.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            textField.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
            textField.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            setSectionButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            setSectionButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            setSectionButton.widthAnchor.constraint(equalToConstant: 32),
            setSectionButton.heightAnchor.constraint(equalToConstant: 32),
            textField.trailingAnchor.constraint(equalTo: setSectionButton.leadingAnchor, constant: -8),
        ])
    }
 
    @objc private func deleteTapped() {
        onDelete?()
    }
    
    @objc private func setHeaderTapped() {
        onSetHeader?(textField.text ?? "")
    }
}
