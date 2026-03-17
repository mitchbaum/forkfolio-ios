//
//  SignInController.swift
//  f
//
//  Created by Mitch Baumgartner on 2/1/26.
//

import UIKit
import FirebaseAuth

class SignInController: BaseFormViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
        signinButton.addTarget(self, action: #selector(handleSignIn), for: .touchUpInside)
        createAccountButton.addTarget(self, action: #selector(handleCreate), for: .touchUpInside)
        forgotPasswordButton.addTarget(self, action: #selector(handleForgotPassoword), for: .touchUpInside)

    }
    
    func validateFields() -> String? {
        if usernameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) == "" ||
           passwordTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            return "Please fill in all fields."
        }
        return nil
    }
    
    @objc func handleSignIn(sender: UIButton) {
        Utilities.animateView(sender) // add animation to the button
        if let errorMessage = validateFields() {
            return Utilities.showDialog(on: self, title: "Validation Failed", message: errorMessage)
        }
        Task {
            let email = usernameTextField.text!.trimmingCharacters(in: .whitespacesAndNewlines)
            let password = passwordTextField.text!.trimmingCharacters(in: .whitespacesAndNewlines)
            await FirebaseOps.signInAsync(on: self, email: email, password: password)
        }
        
    }
    
    
    @objc func handleCreate(sender: UIButton) {
        Utilities.animateView(sender) // add animation to the button
        navigationController?.pushViewController(CreateController(), animated: true)
    }
    
    @objc func handleForgotPassoword() {
        let forgotPasswordController = ForgotPasswordController()
        let navController = CustomNavigationController(rootViewController: forgotPasswordController)
        if let sheet = navController.sheetPresentationController {
            sheet.detents = [.custom{ context in return 250 }, .large()] // Set to medium (half height) and large (full screen)
            sheet.prefersGrabberVisible = true   // Show grabber at the top of the modal
            sheet.preferredCornerRadius = 16     // Optional: add corner radius
        }
        self.present(navController, animated: true, completion: nil)
    }
    
    let forkfolioLabel: UILabel = {
        let label = UILabel()
        label.text = "Forkfoli"
        label.font = UIFont(name: "Gloock-Regular", size: 58)
        label.textColor = UIColor.brown
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    lazy var logInImageView: UIImageView = {
        let image = UIImage(named: "logo")?.withRenderingMode(.alwaysTemplate)
        let imageView = UIImageView(image: image)
        imageView.tintColor = UIColor.brown
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.isUserInteractionEnabled = true
        return imageView
    }()
    
    let headerStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 22
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    let usernameTextField = ForkTextField.make(placeholder: "Email or Username")
    let passwordTextField = ForkTextField.make(placeholder: "Password", style: .secure)
    let forgotPasswordButton = ForkButton.noFill(title: "Forgot Password?")
    let signinButton = ForkButton.fill(title: "Sign In")
    let createAccountLabel = ForkLabel.make(text: "No account yet?")
    let createAccountButton = ForkButton.noFill(title: "Create Forkfolio")
    
    let createAccountStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    private func setupUI() {
        let scrollView = KeyboardAwareScrollView()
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
            logInImageView.topAnchor.constraint(equalTo: logoContainer.topAnchor, constant: 8),
            logInImageView.centerXAnchor.constraint(equalTo: logoContainer.centerXAnchor),
            logInImageView.widthAnchor.constraint(equalToConstant: 130),
            logInImageView.heightAnchor.constraint(equalToConstant: 130),

            logoContainer.heightAnchor.constraint(equalToConstant: 145)
        ])
        headerStack.addArrangedSubview(forkfolioLabel)
        headerStack.addArrangedSubview(logoContainer)
        contentView.addSubview(headerStack)
        NSLayoutConstraint.activate([
            headerStack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor, constant: -8),
            headerStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 160)
        ])
        
        contentView.addSubview(usernameTextField)
        usernameTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        usernameTextField.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        usernameTextField.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        usernameTextField.topAnchor.constraint(equalTo: headerStack.bottomAnchor, constant: 110).isActive = true
        
        contentView.addSubview(passwordTextField)
        passwordTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        passwordTextField.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        passwordTextField.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        passwordTextField.topAnchor.constraint(equalTo: usernameTextField.bottomAnchor, constant: 10).isActive = true
        
        contentView.addSubview(forgotPasswordButton)
        forgotPasswordButton.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        forgotPasswordButton.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        forgotPasswordButton.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 10).isActive = true

        contentView.addSubview(signinButton)
        signinButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        signinButton.leftAnchor.constraint(equalTo: contentView.leftAnchor, constant: 32).isActive = true
        signinButton.rightAnchor.constraint(equalTo: contentView.rightAnchor, constant: -32).isActive = true
        signinButton.topAnchor.constraint(equalTo: forgotPasswordButton.bottomAnchor, constant: 110).isActive = true
        
        createAccountStack.addArrangedSubview(createAccountLabel)
        createAccountStack.addArrangedSubview(createAccountButton)
        contentView.addSubview(createAccountStack)
        NSLayoutConstraint.activate([
            createAccountStack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            createAccountStack.topAnchor.constraint(equalTo: signinButton.bottomAnchor, constant: 10)
            
        ])
        createAccountStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor).isActive = true
    }
}
