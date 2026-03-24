//
//  EditCookbookController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/15/26.
//

import UIKit
import FirebaseAuth

class EditCookbookController: BaseFormViewController {
    
    let cookbook: Cookbook?
    var onSave: ((Cookbook) -> Void)?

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
        navigationItem.title = "\(cookbook != nil ? "Edit" : "New") Cookbook"
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(handleCancel))
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .plain, target: self, action: #selector(handleSave))

        setupUI()
    }
    
    
    @objc func handleSave(sender: UIButton) {
        guard let title = titleTextField.text, !title.isEmpty else {
            return Utilities.showDialog(on: self, title: "Save Failed", message: "Cookbook title cannot be blank")
        }
        Task {
            guard let uid = Auth.auth().currentUser?.uid else { return }
            let (success, error, res): (Bool, String?, Cookbook?)
            if let cookbook = self.cookbook {
                (success, error, res) = await cookbooksApi.updateCookbook(cookbookId: cookbook.id, ownerId: uid, title: title)
            } else {
                (success, error, res) = await cookbooksApi.createCookbook(ownerId: uid, title: title)
            }
            if let errorMessage = error {
                Utilities.showDialog(on: self, title: "Failed to Save Cookbook", message: errorMessage)
            }
            if success, let res {
                await MainActor.run {
                    onSave?(res)
                    dismiss(animated: true)
                }
            }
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
