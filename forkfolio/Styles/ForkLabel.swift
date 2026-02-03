//
//  Label.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/3/26.
//
import UIKit

struct ForkLabel {
    static func make(text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = UIColor.brown
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }
}
