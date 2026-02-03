//
//  SignInController.swift
//  f
//
//  Created by Mitch Baumgartner on 2/1/26.
//

import UIKit

class SignInController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
    
        view.backgroundColor = UIColor.lightBg
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        setupUI()
        dismissKeyboardGesture()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    func transitionToHome() {
        //        let homeController = HomeController()
        //        let navigationController = UINavigationController(rootViewController: homeController)
        //        navigationController.modalPresentationStyle = .fullScreen
        //        present(navigationController, animated: true, completion: nil)
    }
    
    func validatefields() -> String? {
        // validate the textfields
        if usernameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) == "" || passwordTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            return "Please fill in all fields."
        }
        return nil
    }
    
    @objc func handleCreate(sender: UIButton) {
        Utilities.animateView(sender) // add animation to the button
        navigationController?.pushViewController(CreateController(), animated: true)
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
        label.text = "Forkfoli"
        label.font = UIFont(name: "Gloock-Regular", size: 58)
        label.textColor = UIColor.brown
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    lazy var logInImageView: UIImageView = {
        let imageView = UIImageView(image: #imageLiteral(resourceName: "logo"))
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
    
    let usernameTextField: UITextField = {
        let textField = UITextField()
        textField.attributedPlaceholder = NSAttributedString(string: "Email or Username",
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
    
    let forgotPasswordButton: UIButton = {
        let button = UIButton()
        button.setTitle("Forgot Password?", for: .normal)
        button.setTitleColor(UIColor.olive, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16.0)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    let signinButton: UIButton = {
        let button = UIButton()
        button.backgroundColor = UIColor.olive
        button.layer.cornerRadius = 11
        button.setTitle("Sign In", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16.0)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    let createAccountLabel: UILabel = {
        let label = UILabel()
        label.text = "No account yet?"
        label.textColor = UIColor.brown
        label.font = UIFont.systemFont(ofSize: 16.0)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    
    lazy var createAccountButton: UIButton = {
        let button = UIButton()
        button.setTitle("Create Forkfolio", for: .normal)
        button.setTitleColor(UIColor.olive, for: .normal)
        button.addTarget(self, action: #selector(handleCreate(sender:)), for: .touchUpInside)
        button.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16.0)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    
    let createAccountStack: UIStackView = {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 6
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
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
        createAccountStack.bottomAnchor.constraint(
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
    }
    
    @objc func keyboardWillShow(_ notification: Notification) {
        guard
            let userInfo = notification.userInfo,
            let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
        else { return }

        let bottomInset = keyboardFrame.height - view.safeAreaInsets.bottom + 40
        scrollView.contentInset.bottom = bottomInset
        scrollView.verticalScrollIndicatorInsets.bottom = bottomInset
    }
}
