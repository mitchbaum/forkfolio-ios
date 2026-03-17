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
    private var keyboardFrame: CGRect = .zero
    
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
        NotificationCenter.default.addObserver(self, selector: #selector(handleTextDidChange), name: UITextView.textDidChangeNotification, object: nil)

    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func keyboardWillShow(_ notification: Notification) {
        guard
            let userInfo = notification.userInfo,
            let kbFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
        else { return }

        keyboardFrame = kbFrame
        let bottomInset = kbFrame.height
        contentInset.bottom = bottomInset
        verticalScrollIndicatorInsets.bottom = bottomInset

        scrollToCursor()
    }
    
    private func scrollToCursor() {
        guard let window = window else { return }

        // If active responder is a UITextView, use its cursor rect for precision
        if let textView = findFirstResponder(in: contentView) as? UITextView,
           let selectedRange = textView.selectedTextRange {
            let cursorRect = textView.caretRect(for: selectedRange.end)
            // Guard against NaN/infinite values from CoreGraphics
            guard cursorRect.origin.x.isFinite,
                  cursorRect.origin.y.isFinite,
                  cursorRect.size.width.isFinite,
                  cursorRect.size.height.isFinite else { return }

            let cursorInWindow = textView.convert(cursorRect, to: window)
            let keyboardTop = keyboardFrame.minY
            let overlap = cursorInWindow.maxY + 16 - keyboardTop

            if overlap > 0 {
                contentOffset.y += overlap
            }
        } else if let firstResponder = findFirstResponder(in: contentView) {
            // Fallback for UITextField
            let fieldFrameInWindow = firstResponder.convert(firstResponder.bounds, to: window)
            let keyboardTop = keyboardFrame.minY
            let overlap = fieldFrameInWindow.maxY + 16 - keyboardTop

            if overlap > 0 {
                contentOffset.y += overlap
            }
        }
    }
    
    @objc private func handleTextDidChange(_ notification: Notification) {
            guard keyboardFrame != .zero else { return }
            // small delay to let the textView finish its layout after the new line
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                self.scrollToCursor()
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
