//
//  ForgotPasswordController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/3/26.
//

import UIKit

class ForgotPasswordController: BaseViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationItem.title = "Forgot Password"
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(handleCancel))
        setupUI()
    }
    
    let emailTextField = ForkTextField.make(placeholder: "Email")
    let passwordTextField = ForkTextField.make(placeholder: "New Password", style: .secure)
    let confirmPasswordTextField = ForkTextField.make(placeholder: "Confirm New Password", style: .secure)
    let resetPasswordButton = ForkButton.fill(title: "Reset Password")
    
    
    private func setupUI() {
        view.addSubview(emailTextField)
        emailTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        emailTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        emailTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        emailTextField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20).isActive = true
        
        view.addSubview(passwordTextField)
        passwordTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        passwordTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        passwordTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        passwordTextField.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 20).isActive = true
        
        view.addSubview(confirmPasswordTextField)
        confirmPasswordTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        confirmPasswordTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        confirmPasswordTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        confirmPasswordTextField.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 20).isActive = true
        
        
        view.addSubview(resetPasswordButton)
        resetPasswordButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        resetPasswordButton.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        resetPasswordButton.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        resetPasswordButton.topAnchor.constraint(equalTo: confirmPasswordTextField.bottomAnchor, constant: 60).isActive = true
    }
    
    @objc func handleCancel() {
        dismiss(animated: true, completion: nil)
    }

    
    
}
