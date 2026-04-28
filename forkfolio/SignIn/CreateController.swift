//
//  CreateController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/2/26.
//

import UIKit

class CreateController: BaseFormViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
        setupUI()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: false)
        createAccountButton.addTarget(self, action: #selector(handleCreate), for: .touchUpInside)
    }
    
    
    func validateFields(displayName: String, username: String, email: String, password: String, confirmPassword: String) async -> String? {
        if displayName.isEmpty || username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty {
            return "Please fill in all fields."
        }
        if password != confirmPassword {
            return "Passwords do not match."
        }
        let emailPattern = #"^\S+@\S+\.\S+$"#
        let emailRegex = try! NSRegularExpression(pattern: emailPattern, options: .caseInsensitive)
        let range = NSRange(location: 0, length: email.utf16.count)
        if emailRegex.firstMatch(in: email, options: [], range: range) == nil {
            return "Email address invalid."
        }
        return nil
    }
    
    @objc func handleCreate(sender: UIButton) {
        Utilities.animateView(sender) // add animation to the button
        Task {
            await handleCreateAsync()
        }
    }
    
    private func handleCreateAsync() async {
        let displayName = displayNameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let username = usernameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let email = emailTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = passwordTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let confirmPassword = confirmPasswordTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        if let errorMessage = await validateFields(displayName: displayName, username: username, email: email, password: password, confirmPassword: confirmPassword) {
            return Utilities.showDialog(on: self, title: "Validation Failed", message: errorMessage)
        }
        let loadingAlert = await MainActor.run {
            Utilities.showLoadingDialog(on: self, message: "Creating Forkfolio...")
        }
        
        let (success, error, _) = await usersApi.createUser(username: username, email: email, password: password, displayName: displayName)
        
        await MainActor.run {
            loadingAlert.dismiss(animated: true) {
                if let errorMessage = error {
                    Utilities.showDialog(on: self, title: "Failed to Create Forkfolio", message: errorMessage)
                }
            }
        }
        if success {
            Task {
                await FirebaseOps.signInAsync(on: self, email: email, password: password)
            }
        }
        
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
    
    let displayNameLabel = ForkLabel.accent(text: "Display Name", icon: "person.fill")
    let displayNameTextField = ForkTextField.make(placeholder: "Enter display name...")
    
    let usernameLabel = ForkLabel.accent(text: "Username", icon: "person.bubble.fill")
    let usernameTextField = ForkTextField.make(placeholder: "Enter username...")
    
    let emailLabel = ForkLabel.accent(text: "Email", icon: "at")
    let emailTextField = ForkTextField.make(placeholder: "Enter email...")
    
    let passwordLabel = ForkLabel.accent(text: "Password", icon: "lock.fill")
    let passwordTextField = ForkTextField.make(placeholder: "Enter password...", style: .secure)
    
    let confirmPasswordLabel = ForkLabel.accent(text: "Confirm Password", icon: "lock.fill")
    let confirmPasswordTextField = ForkTextField.make(placeholder: "Re-enter password...", style: .secure)
    
    let createAccountButton = ForkButton.fill(title: "Create")
    let requiredLabel = ForkLabel.make(text: "All fields must be filled.")
    
    
    private func setupUI() {
        let scrollView = KeyboardAwareScrollView()
        scrollView.parentVC = self
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        let contentView = scrollView.contentView
        
        let logoContainer = UIView()
        logoContainer.translatesAutoresizingMaskIntoConstraints = false
        logoContainer.addSubview(logInImageView)
        NSLayoutConstraint.activate([
            logInImageView.topAnchor.constraint(equalTo: logoContainer.topAnchor),
            logInImageView.centerXAnchor.constraint(equalTo: logoContainer.centerXAnchor, constant: -2),
            logInImageView.widthAnchor.constraint(equalToConstant: 19),
            logInImageView.heightAnchor.constraint(equalToConstant: 19),
            
            logoContainer.heightAnchor.constraint(equalToConstant: 28)
        ])
        headerStack.addArrangedSubview(forkfolioLabel)
        headerStack.addArrangedSubview(logoContainer)
        contentView.addSubview(headerStack)
        NSLayoutConstraint.activate([
            headerStack.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: -8),
            headerStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 140)
        ])
        
        contentView.addSubview(displayNameLabel)
        displayNameLabel.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        displayNameLabel.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        displayNameLabel.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 40).isActive = true
        
        contentView.addSubview(displayNameTextField)
        displayNameTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        displayNameTextField.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        displayNameTextField.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        displayNameTextField.topAnchor.constraint(equalTo: displayNameLabel.bottomAnchor, constant: 8).isActive = true
        
        contentView.addSubview(usernameLabel)
        usernameLabel.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        usernameLabel.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        usernameLabel.topAnchor.constraint(equalTo: displayNameTextField.bottomAnchor, constant: 16).isActive = true
        
        contentView.addSubview(usernameTextField)
        usernameTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        usernameTextField.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        usernameTextField.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        usernameTextField.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 8).isActive = true
        
        contentView.addSubview(emailLabel)
        emailLabel.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        emailLabel.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        emailLabel.topAnchor.constraint(equalTo: usernameTextField.bottomAnchor, constant: 16).isActive = true
        
        contentView.addSubview(emailTextField)
        emailTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        emailTextField.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        emailTextField.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        emailTextField.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: 8).isActive = true
        
        contentView.addSubview(passwordLabel)
        passwordLabel.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        passwordLabel.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        passwordLabel.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 16).isActive = true
        
        contentView.addSubview(passwordTextField)
        passwordTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        passwordTextField.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        passwordTextField.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        passwordTextField.topAnchor.constraint(equalTo: passwordLabel.bottomAnchor, constant: 8).isActive = true
        
        contentView.addSubview(confirmPasswordLabel)
        confirmPasswordLabel.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        confirmPasswordLabel.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        confirmPasswordLabel.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 16).isActive = true
        
        contentView.addSubview(confirmPasswordTextField)
        confirmPasswordTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        confirmPasswordTextField.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        confirmPasswordTextField.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        confirmPasswordTextField.topAnchor.constraint(equalTo: confirmPasswordLabel.bottomAnchor, constant: 8).isActive = true
        
        
        contentView.addSubview(createAccountButton)
        createAccountButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        createAccountButton.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        createAccountButton.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        createAccountButton.topAnchor.constraint(equalTo: confirmPasswordTextField.bottomAnchor, constant: 50).isActive = true
        
        contentView.addSubview(requiredLabel)
        requiredLabel.topAnchor.constraint(equalTo: createAccountButton.bottomAnchor, constant: 20).isActive = true
        requiredLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor).isActive = true
        requiredLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor).isActive = true
        
    }
}
