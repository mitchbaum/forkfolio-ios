//
//  CreateController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/2/26.
//

import UIKit

class CreateController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.lightBg
        navigationItem.largeTitleDisplayMode = .never
        navigationController?.navigationBar.tintColor = UIColor.olive
        
        setupUI()
    }
    
    let forkfolioLabel: UILabel = {
        let label = UILabel()
        label.text = "Create Your Forkfoli"
        label.font = UIFont(name: "Gloock-Regular", size: 29)
        label.textColor = UIColor.brown
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    lazy var logInImageView: UIImageView = {
        let imageView = UIImageView(image: #imageLiteral(resourceName: "logo-simple"))
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.isUserInteractionEnabled = true
        return imageView
        
    }()
    
    let headerStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    let displayNameTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Display Name",
                                                             attributes: [NSAttributedString.Key.foregroundColor: UIColor.olive])
        textField.textColor = UIColor.brown
        textField.layer.borderWidth = 2
        textField.layer.borderColor = UIColor.olive.cgColor
        textField.layer.cornerRadius = 11
        textField.setLeftPaddingPoints(10)
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    let usernameTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Username",
                                                             attributes: [NSAttributedString.Key.foregroundColor: UIColor.olive])
        textField.textColor = UIColor.brown
        textField.layer.borderWidth = 2
        textField.layer.borderColor = UIColor.olive.cgColor
        textField.layer.cornerRadius = 11
        textField.setLeftPaddingPoints(10)
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    let emailTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Email",
                                                             attributes: [NSAttributedString.Key.foregroundColor: UIColor.olive])
        textField.textColor = UIColor.brown
        textField.layer.borderWidth = 2
        textField.layer.borderColor = UIColor.olive.cgColor
        textField.layer.cornerRadius = 11
        textField.setLeftPaddingPoints(10)
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    let passwordTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Password",
                                                             attributes: [NSAttributedString.Key.foregroundColor: UIColor.olive])
        textField.textColor = UIColor.brown
        textField.layer.borderWidth = 2
        textField.layer.borderColor = UIColor.olive.cgColor
        textField.layer.cornerRadius = 11
        textField.isSecureTextEntry.toggle()
        textField.setLeftPaddingPoints(10)
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    let consfirmPasswordTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Confirm Password",
                                                             attributes: [NSAttributedString.Key.foregroundColor: UIColor.olive])
        textField.textColor = UIColor.brown
        textField.layer.borderWidth = 2
        textField.layer.borderColor = UIColor.olive.cgColor
        textField.layer.cornerRadius = 11
        textField.isSecureTextEntry.toggle()
        textField.setLeftPaddingPoints(10)
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    lazy var createAccountButton: UIButton = {
        let button = UIButton()
        button.backgroundColor = UIColor.olive
        button.layer.cornerRadius = 11
        button.setTitle("Create", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16.0)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    let requiredLabel: UILabel = {
        let label = UILabel()
        label.text = "All fields must be filled."
        label.textColor = UIColor.brown
        label.font = UIFont.systemFont(ofSize: 16.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    
    private func setupUI() {
        let logoContainer = UIView()
        logoContainer.translatesAutoresizingMaskIntoConstraints = false
        logoContainer.addSubview(logInImageView)
        NSLayoutConstraint.activate([
            logInImageView.topAnchor.constraint(equalTo: logoContainer.topAnchor),
            logInImageView.centerXAnchor.constraint(equalTo: logoContainer.centerXAnchor),
            logInImageView.widthAnchor.constraint(equalToConstant: 45),
            logInImageView.heightAnchor.constraint(equalToConstant: 45),
            
            logoContainer.heightAnchor.constraint(equalToConstant: 57)
        ])
        headerStack.addArrangedSubview(forkfolioLabel)
        headerStack.addArrangedSubview(logoContainer)
        view.addSubview(headerStack)
        NSLayoutConstraint.activate([
            headerStack.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: -8),
            headerStack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 80)
        ])
        
        view.addSubview(displayNameTextField)
        displayNameTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        displayNameTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        displayNameTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        displayNameTextField.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 50).isActive = true
        
        view.addSubview(usernameTextField)
        usernameTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        usernameTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        usernameTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        usernameTextField.topAnchor.constraint(equalTo: displayNameTextField.bottomAnchor, constant: 20).isActive = true
        
        view.addSubview(emailTextField)
        emailTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        emailTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        emailTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        emailTextField.topAnchor.constraint(equalTo: usernameTextField.bottomAnchor, constant: 20).isActive = true
        
        view.addSubview(passwordTextField)
        passwordTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        passwordTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        passwordTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        passwordTextField.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 20).isActive = true
        
        view.addSubview(consfirmPasswordTextField)
        consfirmPasswordTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        consfirmPasswordTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        consfirmPasswordTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        consfirmPasswordTextField.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 20).isActive = true
        
        
        view.addSubview(createAccountButton)
        createAccountButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        createAccountButton.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 32).isActive = true
        createAccountButton.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -32).isActive = true
        createAccountButton.topAnchor.constraint(equalTo: consfirmPasswordTextField.bottomAnchor, constant: 60).isActive = true
        
        view.addSubview(requiredLabel)
        requiredLabel.topAnchor.constraint(equalTo: createAccountButton.bottomAnchor, constant: 20).isActive = true
        requiredLabel.centerXAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerXAnchor).isActive = true

        
    }
    
    
    
    
}
