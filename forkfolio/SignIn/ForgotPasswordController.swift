//
//  ForgotPasswordController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/3/26.
//

import UIKit

class ForgotPasswordController: BaseFormViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationItem.title = "Forgot Password"
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(handleCancel))
        resetPasswordButton.addTarget(self, action: #selector(handleReset), for: .touchUpInside)
        setupUI()
    }
    
    func validateFields(email: String) async -> String? {
        let emailPattern = #"^\S+@\S+\.\S+$"#
        let emailRegex = try! NSRegularExpression(pattern: emailPattern, options: .caseInsensitive)
        let range = NSRange(location: 0, length: email.utf16.count)
        if emailRegex.firstMatch(in: email, options: [], range: range) == nil {
            return "Email address invalid."
        }
        return nil
    }
    
    @objc func handleReset(sender: UIButton) {
        Task {
            let email = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if let errorMessage = await validateFields(email: email) {
                return Utilities.showDialog(on: self, title: "Validation Failed", message: errorMessage)
            }
            await FirebaseOps.resetPassword(on: self, email: email)
        }
    }
    
    let emailLabel = ForkLabel.accent(text: "Email", icon: "at")
    let emailTextField = ForkTextField.make(placeholder: "Enter email...")
    let resetPasswordButton = ForkButton.fill(title: "Send Password Reset")
    
    private func setupUI() {
    
        view.addSubview(emailLabel)
        emailLabel.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        emailLabel.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        emailLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20).isActive = true
        
        view.addSubview(emailTextField)
        emailTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        emailTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        emailTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        emailTextField.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: 8).isActive = true
        
        view.addSubview(resetPasswordButton)
        resetPasswordButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        resetPasswordButton.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        resetPasswordButton.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        resetPasswordButton.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 30).isActive = true
    }
    
    @objc func handleCancel() {
        dismiss(animated: true, completion: nil)
    }
}
