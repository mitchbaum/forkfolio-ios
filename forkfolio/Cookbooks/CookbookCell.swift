//
//  CookbookCell.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/15/26.
//

import UIKit

class CookbookCell: UITableViewCell {
    static let reuseID = "CookbookCell"
 
    let shadowView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.masksToBounds = false
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor(red: 255/255, green: 252/255, blue: 244/255, alpha: 1)
        view.layer.borderColor = UIColor(red: 235/255, green: 225/255, blue: 205/255, alpha: 1).cgColor
        view.layer.cornerRadius = 11
        view.layer.borderWidth = 1
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    
    let image: UIImageView = {
        let imageView = UIImageView(image: UIImage(systemName: "text.book.closed.fill"))
        imageView.tintColor = UIColor.olive
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    let title = ForkLabel.makeBig(text: "Placeholder")
    let subtitle = ForkLabel.accent(text: "14 Recipes", icon: "book.pages")
 
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = UIColor.lightBg
        contentView.backgroundColor = UIColor.lightBg
        setupViews()
    }
 
    required init?(coder: NSCoder) { fatalError() }
 
    private func setupViews() {
        contentView.addSubview(shadowView)
        shadowView.addSubview(cardView)
        cardView.addSubview(image)
        cardView.addSubview(title)
        cardView.addSubview(subtitle)

        NSLayoutConstraint.activate([
            // Shadow view fills cell with insets for spacing between cards
            shadowView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            shadowView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            shadowView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            shadowView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),

            // Card fills shadow view
            cardView.topAnchor.constraint(equalTo: shadowView.topAnchor),
            cardView.leadingAnchor.constraint(equalTo: shadowView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: shadowView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: shadowView.bottomAnchor),

            image.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 12),
            image.centerYAnchor.constraint(equalTo: cardView.centerYAnchor),
            image.widthAnchor.constraint(equalToConstant: 35),
            image.heightAnchor.constraint(equalToConstant: 35),

            title.leadingAnchor.constraint(equalTo: image.trailingAnchor, constant: 10),
            title.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            title.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 12),

            subtitle.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 2),
            subtitle.leadingAnchor.constraint(equalTo: image.trailingAnchor, constant: 10),
            subtitle.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            subtitle.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -12)
        ])
    }
 
}
