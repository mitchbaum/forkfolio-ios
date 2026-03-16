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
}

struct ForkLabel {
    static func make(text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = UIColor.brown
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
    
    static func makeBig(text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = UIColor.brown
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
    
    static func accent(text: String, icon: String? = nil, isSystemIcon: Bool = true ) -> UIView {
        let label = UILabel()
        label.text = text
        label.textColor = .secondaryLabel
        label.font = .systemFont(ofSize: 15, weight: .regular)
        label.translatesAutoresizingMaskIntoConstraints = false
        guard let iconName = icon else { return label }
        
        let image = isSystemIcon ? UIImage(systemName: iconName) : UIImage(named: iconName)?.withRenderingMode(.alwaysTemplate)
        let imageView = UIImageView(image: image)
        imageView.tintColor = .secondaryLabel
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.widthAnchor.constraint(equalToConstant: 16).isActive = true
        imageView.heightAnchor.constraint(equalToConstant: 16).isActive = true

        let stack = UIStackView(arrangedSubviews: [imageView, label])
        stack.axis = .horizontal
        stack.spacing = 6
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        return stack
    }
}
