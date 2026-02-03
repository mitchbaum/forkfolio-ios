//
//  CreateController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/2/26.
//

import UIKit

class CreateController: BaseViewController {
    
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
        
        let (success, error, user) = await Api.createUser(username: username, email: email, password: password, displayName: displayName)
        
        await MainActor.run {
            loadingAlert.dismiss(animated: true) {
                if let errorMessage = error {
                    print("Error:", errorMessage)
                    Utilities.showDialog(on: self, title: "Failed to Create Forkfolio", message: errorMessage)
                }
            }
        }
        if success, let userData = user {
            print("User created successfully!")
            
            // Access user data from your API response
            if let userId = userData["firebaseId"] as? Int {
                print("Firebase ID:", userId)
            }
            if let username = userData["username"] as? String {
                print("Username:", username)
            }
            
            // Navigate to next screen
            // navigationController?.pushViewController(HomeController(), animated: true)
            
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
    
    let displayNameTextField = ForkTextField.make(placeholder: "Display Name")
    let usernameTextField = ForkTextField.make(placeholder: "Username")
    let emailTextField = ForkTextField.make(placeholder: "Email")
    let passwordTextField = ForkTextField.make(placeholder: "Password", style: .secure)
    let confirmPasswordTextField = ForkTextField.make(placeholder: "Confirm Password", style: .secure)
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
            logInImageView.centerXAnchor.constraint(equalTo: logoContainer.centerXAnchor),
            logInImageView.widthAnchor.constraint(equalToConstant: 45),
            logInImageView.heightAnchor.constraint(equalToConstant: 45),
            
            logoContainer.heightAnchor.constraint(equalToConstant: 57)
        ])
        headerStack.addArrangedSubview(forkfolioLabel)
        headerStack.addArrangedSubview(logoContainer)
        contentView.addSubview(headerStack)
        NSLayoutConstraint.activate([
            headerStack.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: -8),
            headerStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 160)
        ])
        
        contentView.addSubview(displayNameTextField)
        displayNameTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        displayNameTextField.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        displayNameTextField.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        displayNameTextField.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 50).isActive = true
        
        contentView.addSubview(usernameTextField)
        usernameTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        usernameTextField.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        usernameTextField.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        usernameTextField.topAnchor.constraint(equalTo: displayNameTextField.bottomAnchor, constant: 20).isActive = true
        
        contentView.addSubview(emailTextField)
        emailTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        emailTextField.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        emailTextField.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        emailTextField.topAnchor.constraint(equalTo: usernameTextField.bottomAnchor, constant: 20).isActive = true
        
        contentView.addSubview(passwordTextField)
        passwordTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        passwordTextField.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        passwordTextField.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        passwordTextField.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 20).isActive = true
        
        contentView.addSubview(confirmPasswordTextField)
        confirmPasswordTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        confirmPasswordTextField.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        confirmPasswordTextField.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        confirmPasswordTextField.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 20).isActive = true
        
        
        contentView.addSubview(createAccountButton)
        createAccountButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        createAccountButton.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        createAccountButton.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        createAccountButton.topAnchor.constraint(equalTo: confirmPasswordTextField.bottomAnchor, constant: 60).isActive = true
        
        contentView.addSubview(requiredLabel)
        requiredLabel.topAnchor.constraint(equalTo: createAccountButton.bottomAnchor, constant: 20).isActive = true
        requiredLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor).isActive = true
        requiredLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor).isActive = true
        
    }
}
