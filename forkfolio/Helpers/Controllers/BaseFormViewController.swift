//
//  BaseViewController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/3/26.
//

import UIKit

class BaseFormViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupBaseUI()
    }

    private func setupBaseUI() {
        view.backgroundColor = UIColor.lightBg
        enableKeyboardDismissGesture()
    }

    private func enableKeyboardDismissGesture() {
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tap.cancelsTouchesInView = false

        let pan = UIPanGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        pan.cancelsTouchesInView = false

        view.addGestureRecognizer(tap)
        view.addGestureRecognizer(pan)
    }

    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
}
