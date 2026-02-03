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
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        setupUI()
        dismissKeyboardGesture()
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: false)

    }
    
    let scrollView: UIScrollView = {
        let scroll = UIScrollView()
        scroll.contentInsetAdjustmentBehavior = .never
        scroll.translatesAutoresizingMaskIntoConstraints = false
        return scroll
    }()
    let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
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
        textField.addDoneToolbar()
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
        textField.addDoneToolbar()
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
        textField.addDoneToolbar()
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
        textField.addDoneToolbar()
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    let confirmPasswordTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Confirm Password",
                                                             attributes: [NSAttributedString.Key.foregroundColor: UIColor.olive])
        textField.textColor = UIColor.brown
        textField.layer.borderWidth = 2
        textField.layer.borderColor = UIColor.olive.cgColor
        textField.layer.cornerRadius = 11
        textField.isSecureTextEntry.toggle()
        textField.setLeftPaddingPoints(10)
        textField.addDoneToolbar()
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
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),

            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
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
        requiredLabel.bottomAnchor.constraint(
            equalTo: contentView.bottomAnchor
        ).isActive = true
        
    }
    
    private func dismissKeyboardGesture() {
        // dismiss keyboard when user taps outside of keyboard
        let tap = UITapGestureRecognizer(target: self, action: #selector(UIInputViewController.dismissKeyboard))
        let swipeDown = UIPanGestureRecognizer(target: self, action: #selector(UIInputViewController.dismissKeyboard))
        view.addGestureRecognizer(tap)
        view.addGestureRecognizer(swipeDown)
    }
    
    //Calls this function when the tap is recognized.
    @objc func dismissKeyboard() {
        //Causes the view (or one of its embedded text fields) to resign the first responder status.
        view.endEditing(true)
    }
    
    @objc func keyboardWillHide(_ notification: Notification) {
        scrollView.contentInset.bottom = 0
        scrollView.verticalScrollIndicatorInsets.bottom = 0
        navigationController?.setNavigationBarHidden(false, animated: false)

    }
    
    @objc func keyboardWillShow(_ notification: Notification) {
        guard
            let userInfo = notification.userInfo,
            let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
        else { return }
        navigationController?.setNavigationBarHidden(true, animated: false)

        let bottomInset = keyboardFrame.height - view.safeAreaInsets.bottom + 40
        scrollView.contentInset.bottom = bottomInset
        scrollView.verticalScrollIndicatorInsets.bottom = bottomInset
    }
    
    
    
    
}
