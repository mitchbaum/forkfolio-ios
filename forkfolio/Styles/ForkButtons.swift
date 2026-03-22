//
//  ForkButtons.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/3/26.
//

import UIKit

extension UIButton {
    func setFillTitle(_ title: String) {
        setTitle(title, for: .normal)
    }
}

struct ForkButton {

    static func fill(title: String? = nil, imageName: String? = nil) -> UIButton {
        let button = UIButton()
        button.backgroundColor = UIColor.olive
        button.layer.cornerRadius = 11
        if let imageName = imageName {
            let image = UIImage(systemName: imageName)
            button.setImage(image, for: .normal)
            button.tintColor = .white
            button.imageView?.contentMode = .scaleAspectFit
            button.semanticContentAttribute = .forceLeftToRight
            if title != nil {
                // Padding between image and title
                button.imageEdgeInsets = UIEdgeInsets(top: 0, left: -4, bottom: 0, right: 4)
                button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: -4)
            }
        }
        if let title = title {
            button.setTitle(title, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = UIFont(name: "SourceSansPro-Regular", size: 18)!
        }
        
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }
    
    static func noFill(title: String) -> UIButton {
        let button = UIButton()
        button.setTitle(title, for: .normal)
        button.setTitleColor(UIColor.olive, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16.0)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }
    
    static func chevron(target: Any?, action: Selector) -> UIButton {
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: "chevron.forward")
        config.baseForegroundColor = UIColor.olive
        let btn = UIButton(configuration: config)
        btn.addTarget(target, action: action, for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }
}


