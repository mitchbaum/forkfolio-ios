//
//  TextField.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/3/26.
//

import UIKit

enum TextFieldStyle {
    case normal
    case secure
}

struct ForkTextField {

    static func make(placeholder: String, style: TextFieldStyle = .normal) -> UITextField {

        let textField = UITextField()

        textField.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: [.foregroundColor: UIColor.olive])
        textField.textColor = .brown
        textField.layer.borderWidth = 1
        textField.layer.borderColor = UIColor.olive.cgColor
        textField.layer.cornerRadius = 11
        textField.setLeftPaddingPoints(10)
        textField.addDoneToolbar()
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.translatesAutoresizingMaskIntoConstraints = false

        if style == .secure {
            textField.isSecureTextEntry = true
        }

        return textField
    }
}
