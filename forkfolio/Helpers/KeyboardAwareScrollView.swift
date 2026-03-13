//
//  KeyboardAwareScrollView.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/3/26.
//

import UIKit

final class KeyboardAwareScrollView: UIScrollView {

    weak var parentVC: UIViewController?
    let contentView = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        translatesAutoresizingMaskIntoConstraints = false
        contentInsetAdjustmentBehavior = .never

        contentView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(contentView)

        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: topAnchor),
            contentView.bottomAnchor.constraint(equalTo: bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: widthAnchor)
        ])

        registerForKeyboardNotifications()
    }

    private func registerForKeyboardNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func keyboardWillShow(_ notification: Notification) {

        guard
            let userInfo = notification.userInfo,
            let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
        else { return }

        // Read the first responder frame BEFORE changing contentInset
        guard let firstResponder = findFirstResponder(in: contentView),
              let window = window else { return }
        let fieldFrameInWindow = firstResponder.convert(firstResponder.bounds, to: window)

        // Now apply inset
        let bottomInset = keyboardFrame.height
        contentInset.bottom = bottomInset
        verticalScrollIndicatorInsets.bottom = bottomInset

        let keyboardTop = keyboardFrame.minY
        let overlap = fieldFrameInWindow.maxY + 6 - keyboardTop

        if overlap > 0 {
            contentOffset.y += overlap
        }

            
    }
    
    private func findFirstResponder(in view: UIView) -> UIView? {
        if view.isFirstResponder { return view }
        for subview in view.subviews {
            if let responder = findFirstResponder(in: subview) { return responder }
        }
        return nil
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        contentInset.bottom = 0
        verticalScrollIndicatorInsets.bottom = 0
        parentVC?.navigationController?.setNavigationBarHidden(false, animated: false)

    }
    override func scrollRectToVisible(_ rect: CGRect, animated: Bool) {
        // Block UIKit's automatic scroll-to-visible for text fields
        // We handle this manually in keyboardWillShow
    }
}
