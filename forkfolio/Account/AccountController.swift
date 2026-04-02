//
//  AccountController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/13/26.
//

import UIKit
import FirebaseAuth

struct User: Codable {
    let id: Int
    let firebaseId: String
    let email: String
    var username: String
    var name: String
    let createdAt: Date
    let updatedAt: Date
    var forkedCount: Int
    var starredCount: Int
}

struct EditedUserRes: Codable {
    let username: String
    let name: String
}

struct AccountRow {
    static func row(_ views: UIView...) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.alignment = .center
        stack.distribution = .equalSpacing
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false

        if views.count % 2 != 0 {
            // First view on the left, rest grouped on the right
            let rightStack = UIStackView(arrangedSubviews: Array(views.dropFirst()))
            rightStack.axis = .horizontal
            rightStack.alignment = .center
            rightStack.spacing = 3
            stack.addArrangedSubview(views[0])
            stack.addArrangedSubview(rightStack)
        } else {
            views.forEach { stack.addArrangedSubview($0) }
        }

            return stack
    }
    static func toggle(target: Any?, action: Selector) -> UISwitch {
        let toggle = UISwitch()
        toggle.onTintColor = UIColor.olive
        toggle.addTarget(target, action: action, for: .valueChanged)
        toggle.translatesAutoresizingMaskIntoConstraints = false
        return toggle
    }
}
class AccountController: BaseFormViewController {
    
    var account: User?

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "My Account"
        
        Task {
            await handleFetchAccount()
        }
        
        setupUI()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        updateAccountDetails()
        updateUI()
    }
    
    func handleFetchAccount() async  {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let (success, error, user) = await usersApi.fetchUser(firebaseId: uid)
        if let errorMessage = error {
            print("Error:", errorMessage)
            Utilities.showDialog(on: self, title: "Account Details Error", message: errorMessage)
        }
        if success {
            self.account = user
            AccountDetailsStore.shared.initialize(user?.forkedCount ?? 00, user?.starredCount ?? 00)
            updateAccountDetails()
        } else {
            self.account = User(id: 1, firebaseId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", email: "fake@email.com", username: "notreal123", name: "Fake Person", createdAt: Date(), updatedAt: Date(), forkedCount: 12, starredCount: 56)
        }
        // Update UI on main thread
        DispatchQueue.main.async {
            self.updateUI()
        }

    }
    
    func updateAccountDetails() {
        account?.forkedCount = AccountDetailsStore.shared.accountDetails?.forkedCount ?? 00
        account?.starredCount = AccountDetailsStore.shared.accountDetails?.starredCount ?? 00
    }
    
    func updateUI() {
        // use self.account here
        cardNameLabel.text = account?.name
        nameAccentLabel.setAccentText(account?.name ?? "")
        forkedCountLabel.setAccentText("\(account?.forkedCount ?? 00) Recipes Forked")
        starredCountLabel.setAccentText("\(account?.starredCount ?? 00) Recipes Starred")
        cardUsernameAccentLabel.setAccentText("@\(account?.username ?? "")")
        usernameAccentLabel.setAccentText("@\(account?.username ?? "")")
        emailAccentLabel.setAccentText(account?.email ?? "")
    }
    
    @objc func handleResetPassword() {
        let alert = UIAlertController(title: "Reset Password", message: "Send password recovery instructions to your email.\n\n\(account?.email ?? "")", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Send Link", style: .default) { [weak self] _ in
            Task {
                await FirebaseOps.resetPassword(on: self!, email: self?.account?.email ?? "")
            }
        })
        present(alert, animated: true)
    }
    
    @objc func handleEditAccount() {
        let editAccountController = EditAccountController(editingAccount: account)
        let navController = CustomNavigationController(rootViewController: editAccountController)
        editAccountController.onSave = { [weak self] resUser in
            self?.account?.name = resUser.name
            self?.account?.username = resUser.username
            self?.updateUI()
        }
        self.present(navController, animated: true, completion: nil)
    }
    
    @objc func handleSignOut() {
        let alert = UIAlertController(title: "Sign Out", message: "Are you sure?", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Sign Out", style: .destructive) { [weak self] _ in
            do {
                try Auth.auth().signOut()
                let nav = UINavigationController(rootViewController: SignInController())
                nav.modalPresentationStyle = .fullScreen
                self?.view.window?.rootViewController = nav
                self?.view.window?.makeKeyAndVisible()
            } catch let err {
                print("Failed to sign out with error ", err)
            }
        })
        present(alert, animated: true)
    }
    
    @objc func handleDarkModeToggle(_ sender: UISwitch) {
        print("darkmode is on ", sender.isOn)
    }
    
    @objc func handleMyRecipesLayoutToggle(_ sender: UISwitch) {
        print("layout view is", sender.isOn)
    }


    
    let cardNameLabel: UILabel = {
        let lbl = UILabel()
        lbl.font = UIFont(name: "SourceSansPro-Regular", size: 20)!
        lbl.textColor = UIColor.brown
        lbl.text = "Missing Name"
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
    
    let darkModeLabel = ForkLabel.make(text: "Dark Mode")
    lazy var darkModeToggle = AccountRow.toggle(target: self, action: #selector(handleDarkModeToggle))
    
    let myRecipesLayoutLabel = ForkLabel.make(text: "My Recipes Card View")
    lazy var myRecipesLayoutToggle = AccountRow.toggle(target: self, action: #selector(handleMyRecipesLayoutToggle))
    
    let cardUsernameAccentLabel = ForkLabel.accent(text: "@username", fontStyle: "Light")
    let forkedCountLabel = ForkLabel.accent(text: "-- Recipes Forked", fontStyle: "Light")
    let starredCountLabel = ForkLabel.accent(text: "-- Recipes Starred", fontStyle: "Light")
    
    
    let emailLabel = ForkLabel.make(text: "Email")
    let emailAccentLabel = ForkLabel.accent(text: "fake@forkfolio.com")
    lazy var emailChevron = ForkButton.chevron(target: self, action: #selector(handleEditAccount))
    
    let usernameLabel = ForkLabel.make(text: "Username")
    let usernameAccentLabel = ForkLabel.accent(text: "@username")
    lazy var usernameChevron = ForkButton.chevron(target: self, action: #selector(handleEditAccount))
    
    let nameLabel = ForkLabel.make(text: "Display Name")
    let nameAccentLabel = ForkLabel.accent(text: "Missing Name")
    lazy var nameChevron = ForkButton.chevron(target: self, action: #selector(handleEditAccount))

    let passwordLabel = ForkLabel.make(text: "Password")
    lazy var passwordChevron = ForkButton.chevron(target: self, action: #selector(handleResetPassword))
        
    let logoutLabel = ForkLabel.make(text: "Logout")
    lazy var logoutChevron = ForkButton.chevron(target: self, action: #selector(handleSignOut))

    
    lazy var accountCard: UIView = {
        // Outer view handles shadow only
        let shadow = UIView()
        shadow.translatesAutoresizingMaskIntoConstraints = false
        shadow.backgroundColor = .clear
        shadow.layer.shadowColor = UIColor.black.cgColor
        shadow.layer.shadowOpacity = 0.10
        shadow.layer.shadowOffset = CGSize(width: 0, height: 2)
        shadow.layer.shadowRadius = 8
        shadow.layer.masksToBounds = false

        // Inner view handles corner radius + background
        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.backgroundColor = UIColor.lightBg
        card.layer.cornerRadius = 11
        card.layer.masksToBounds = true
        shadow.addSubview(card)

        card.addSubview(cardNameLabel)
        card.addSubview(cardUsernameAccentLabel)
        card.addSubview(forkedCountLabel)
        card.addSubview(starredCountLabel)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: shadow.topAnchor),
            card.leadingAnchor.constraint(equalTo: shadow.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: shadow.trailingAnchor),
            card.bottomAnchor.constraint(equalTo: shadow.bottomAnchor),
            
            cardNameLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 12),
            cardNameLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            
            cardUsernameAccentLabel.topAnchor.constraint(equalTo: cardNameLabel.bottomAnchor, constant: 3),
            cardUsernameAccentLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            
            forkedCountLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 15),
            forkedCountLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            
            starredCountLabel.topAnchor.constraint(equalTo: forkedCountLabel.bottomAnchor, constant: 6),
            starredCountLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
        ])
        return shadow
    }()
    func setupUI() {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        contentView.addSubview(accountCard)
        
        
        let darkModeRow = AccountRow.row(darkModeLabel, darkModeToggle)
        let myRecipesLayoutRow = AccountRow.row(myRecipesLayoutLabel, myRecipesLayoutToggle)
        let displayNameRow = AccountRow.row(nameLabel, nameAccentLabel, nameChevron)
        let usernameRow = AccountRow.row(usernameLabel, usernameAccentLabel, usernameChevron)
        let emailRow = AccountRow.row(emailLabel, emailAccentLabel, emailChevron)
        let passwordRow = AccountRow.row(passwordLabel, passwordChevron)
        let logoutRow = AccountRow.row(logoutLabel, logoutChevron)
        
        
        // bottom options stack
        let optionsStack = UIStackView(arrangedSubviews: [darkModeRow, myRecipesLayoutRow, displayNameRow, usernameRow, emailRow, passwordRow, logoutRow])
        optionsStack.axis = .vertical
        optionsStack.spacing = 12
        optionsStack.alignment = .fill
        optionsStack.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(optionsStack)
        
        
        NSLayoutConstraint.activate([
            // Scroll view
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // top card
            accountCard.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            accountCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            accountCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            accountCard.heightAnchor.constraint(equalToConstant: 70),

            // Options stack
            optionsStack.topAnchor.constraint(equalTo: accountCard.bottomAnchor, constant: 24),
            optionsStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            optionsStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            optionsStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -24)
        ])

    }

}
