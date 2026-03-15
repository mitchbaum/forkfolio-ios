//
//  EditAccountController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/15/26.
//

import UIKit

class EditAccountController: BaseFormViewController {
    
    let account: Account?
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    init(editingAccount: Account?) {
        self.account = editingAccount
        if editingAccount != nil {
            usernameTextField.text = account?.username
            displayNameTextField.text = account?.name
        }
        super.init(nibName: nil, bundle: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationItem.title = "Edit Account"
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(handleCancel))
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .plain, target: self, action: #selector(handleSave))
        setupUI()
    }
    
    
    @objc func handleSave(sender: UIButton) {
        Task {
           print("saving account")
        }
    }
    
    let usernameLabel = ForkLabel.accent(text: "Username", icon: "person.bubble.fill")
    let usernameTextField = ForkTextField.make(placeholder: "Enter username...")
    
    let displayNameLabel = ForkLabel.accent(text: "Display Name", icon: "person.fill")
    let displayNameTextField = ForkTextField.make(placeholder: "Enter display name...")
    
    private func setupUI() {
        view.addSubview(usernameLabel)
        usernameLabel.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 16).isActive = true
        usernameLabel.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -16).isActive = true
        usernameLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8).isActive = true
        
        view.addSubview(usernameTextField)
        usernameTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        usernameTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 16).isActive = true
        usernameTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -16).isActive = true
        usernameTextField.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 8).isActive = true
        
        view.addSubview(displayNameLabel)
        displayNameLabel.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 16).isActive = true
        displayNameLabel.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -16).isActive = true
        displayNameLabel.topAnchor.constraint(equalTo: usernameTextField.bottomAnchor, constant: 16).isActive = true
        
        view.addSubview(displayNameTextField)
        displayNameTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        displayNameTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 16).isActive = true
        displayNameTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -16).isActive = true
        displayNameTextField.topAnchor.constraint(equalTo: displayNameLabel.bottomAnchor, constant: 8).isActive = true
    }
    
    @objc func handleCancel() {
        dismiss(animated: true, completion: nil)
    }
}
