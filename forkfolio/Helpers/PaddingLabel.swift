//
//  PaddingLabel.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/6/26.
//
import UIKit

class PaddingLabel: UILabel {

    private var textInsets: UIEdgeInsets

    init(
        top: CGFloat = 8,
        left: CGFloat = 12,
        bottom: CGFloat = 8,
        right: CGFloat = 12
    ) {
        self.textInsets = UIEdgeInsets(
            top: top,
            left: left,
            bottom: bottom,
            right: right
        )
        super.init(frame: .zero)
    }

    required init?(coder: NSCoder) {
        self.textInsets = .zero
        super.init(coder: coder)
    }

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: textInsets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + textInsets.left + textInsets.right,
            height: size.height + textInsets.top + textInsets.bottom
        )
    }
}
