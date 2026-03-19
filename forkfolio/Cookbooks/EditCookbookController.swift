//
//  EditCookbookController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/15/26.
//

import UIKit

class EditCookbookController: BaseFormViewController {
    
    let cookbook: Cookbook?
    
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    
    init(editingCookbook: Cookbook?) {
        self.cookbook = editingCookbook
        if editingCookbook != nil {
            titleTextField.text = editingCookbook?.title
        }
        super.init(nibName: nil, bundle: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "\(cookbook != nil ? "Edit" : "Create") Cookbook"
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(handleCancel))
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .plain, target: self, action: #selector(handleSave))

        setupUI()
    }
    
    
    @objc func handleSave(sender: UIButton) {
        Task {
           print("saving cookbook")
        }
    }
    
    let titleLabel = ForkLabel.accent(text: "Title", icon: "book.pages")
    let titleTextField = ForkTextField.make(placeholder: "Enter title...")
    
    private func setupUI() {
        view.addSubview(titleLabel)
        titleLabel.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 16).isActive = true
        titleLabel.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -16).isActive = true
        titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8).isActive = true
        
        view.addSubview(titleTextField)
        titleTextField.heightAnchor.constraint(equalToConstant: 50).isActive = true
        titleTextField.leftAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leftAnchor, constant: 16).isActive = true
        titleTextField.rightAnchor.constraint(equalTo: view.safeAreaLayoutGuide.rightAnchor, constant: -16).isActive = true
        titleTextField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8).isActive = true
    }
    
    @objc func handleCancel() {
        dismiss(animated: true, completion: nil)
    }
}
