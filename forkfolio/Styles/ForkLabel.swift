//
//  Label.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/3/26.
//
import UIKit

extension UIView {
    func setAccentText(_ text: String) {
        if let label = self as? UILabel {
            label.text = text
        } else if let stack = self as? UIStackView,
                  let label = stack.arrangedSubviews.compactMap({ $0 as? UILabel }).first {
            label.text = text
        }
    }
    
    func setAccentIcon(_ iconName: String, isSystemIcon: Bool = true) {
        guard let stack = self as? UIStackView,
              let imageView = stack.arrangedSubviews.compactMap({ $0 as? UIImageView }).first else { return }
        let image = isSystemIcon
            ? UIImage(systemName: iconName)
            : UIImage(named: iconName)?.withRenderingMode(.alwaysTemplate)
        imageView.image = image
    }

    func setAccent(text: String, icon: String, isSystemIcon: Bool = true) {
        setAccentText(text)
        setAccentIcon(icon, isSystemIcon: isSystemIcon)
    }
}

struct ForkLabel {
    static func make(text: String, font: UIFont = UIFont(name: "SourceSansPro-Regular", size: 16)!) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = UIColor.brown
        label.font = font
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
    
    static func makeBig(text: String, font: UIFont = UIFont(name: "SourceSansPro-Regular", size: 18)!) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = UIColor.brown
        label.font = font
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
    
    static func makeBigGloock(text: String, font: UIFont = UIFont(name: "Gloock-Regular", size: 22)!) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = UIColor.brown
        label.font = font
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
    
    static func accent(text: String, fontStyle: String = "Regular", icon: String? = nil, isSystemIcon: Bool = true, iconSize: CGFloat = 16, color: UIColor = .secondaryLabel ) -> UIView {
        let label = UILabel()
        label.text = text
        label.textColor = color
        label.font = UIFont(name: "SourceSansPro-\(fontStyle)", size: 15)!
        label.translatesAutoresizingMaskIntoConstraints = false
        guard let iconName = icon else { return label }
        
        let image = isSystemIcon ? UIImage(systemName: iconName) : UIImage(named: iconName)?.withRenderingMode(.alwaysTemplate)
        let imageView = UIImageView(image: image)
        imageView.tintColor = .secondaryLabel
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.widthAnchor.constraint(equalToConstant: iconSize).isActive = true
        imageView.heightAnchor.constraint(equalToConstant: iconSize).isActive = true

        let stack = UIStackView(arrangedSubviews: [imageView, label])
        stack.axis = .horizontal
        stack.spacing = 6
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        return stack
    }
}
