//
//  RecipeDetailsController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/6/26.
//

import UIKit
import FirebaseAuth
extension RecipeDetailsController: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard let previousVC = navigationController?.viewControllers.dropLast().last else { return }
        if scrollView.contentOffset.y > 20 {
            previousVC.navigationItem.backBarButtonItem = UIBarButtonItem(title: nil, style: .plain, target: nil, action: nil)
            navigationItem.title = recipe.title
        } else {
            previousVC.navigationItem.backBarButtonItem = UIBarButtonItem(title: previousVC.navigationItem.title ?? "", style: .plain, target: nil, action: nil)
            navigationItem.title = nil
        }
    }
}
class RecipeDetailsController: UIViewController {

    var onRecipeUpdated: ((Recipe) -> Void)?

    var recipe: Recipe

    var assignedCookbooks: [Cookbook] = []
    private var ingredientsTableHeightConstraint: NSLayoutConstraint!
    private var stepsTableHeightConstraint: NSLayoutConstraint!
    private let refreshControl = UIRefreshControl()

    
    init(recipe: Recipe) {
        self.recipe = recipe
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.lightBg

        setupUI()
        configure(with: recipe)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        cookbookButton.addTarget(self, action: #selector(assignCookbook), for: .touchUpInside)
        linkButton.addTarget(self, action: #selector(openUrl), for: .touchUpInside)
        shareButton.addTarget(self, action: #selector(openShare), for: .touchUpInside)

        ingredientsTableView.layoutIfNeeded()
        ingredientsTableHeightConstraint.constant = ingredientsTableView.contentSize.height
        
        stepsTableView.layoutIfNeeded()
        stepsTableHeightConstraint.constant = stepsTableView.contentSize.height
                
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let previousVC = navigationController?.viewControllers.dropLast().last {
            previousVC.navigationItem.backBarButtonItem = UIBarButtonItem(title: previousVC.navigationItem.title, style: .plain, target: nil, action: nil)
        }
        navigationController?.navigationBar.prefersLargeTitles = false
        assignedCookbooks = assignedCookbooks.compactMap { assigned in
            CookbookStore.shared.cookbooks.first(where: { $0.id == assigned.id })
        }
        assignedLabelText()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if let previousVC = navigationController?.viewControllers.dropLast().last {
            previousVC.navigationItem.backBarButtonItem = UIBarButtonItem(title: previousVC.navigationItem.title, style: .plain, target: nil, action: nil)
        }
        navigationController?.navigationBar.prefersLargeTitles = true
    }

    func configure(with recipe: Recipe) {
        self.recipe = recipe
        guard let uid = Auth.auth().currentUser?.uid else { return }
        if recipe.ownerId == uid {
            let editButton = UIBarButtonItem(image: UIImage(systemName: "square.and.pencil"), style: .plain, target: self, action: #selector(editTapped))
            editButton.tintColor = UIColor.olive
            navigationItem.rightBarButtonItem = editButton
            assignedCookbooks = recipe.cookbooks
            assignedLabelText()
        } else {
            // check if recipe is in forked list for curr user
            Task {
                let (_, _, cookbooks) = await forkedApi.isForked(recipeId: recipe.id)
                let isForked = cookbooks != nil
                let action = isForked ? #selector(unForkTapped) : #selector(forkTapped)
                let forkButton = UIBarButtonItem(title: isForked ? "Unfork" : "Fork", style: .done, target: self, action: action)
                forkButton.tintColor = UIColor.olive
                navigationItem.rightBarButtonItem = forkButton
                cookbookButton.isHidden = !isForked
                assignedCookbooks = cookbooks ?? []
                assignedLabelText()
            }
        }
        titleLabel.text = recipe.title
        linkButton.isHidden = recipe.sourceUrl == nil
        shareButton.isHidden = recipe.isPrivate
        Task {
            if let ownerName = recipe.ownerName {
                forkedByLabel.setAccentText(ownerName)
            } else {
                let ownerName = await owner()
                forkedByLabel.setAccentText(ownerName)
            }
        }
       
        forkedDate.setAccentText(recipe.createdAt.formatted(date: .long, time: .omitted))
        notesTextView.text = recipe.notes
        coverImage.loadImage(from: recipe.imageUrl, placeholder: UIImage(named: "logo-simple"))
        privacyLabel.setAccent(text: recipe.isPrivate ? "Private" : "Public", icon: recipe.isPrivate ? "lock.fill" : "lock.open.fill")
        DispatchQueue.main.async {
            self.stepsTableView.reloadData()
            self.ingredientsTableView.reloadData()
            self.stepsTableView.layoutIfNeeded()
            self.ingredientsTableView.layoutIfNeeded()
            self.stepsTableHeightConstraint.constant = self.stepsTableView.contentSize.height
            self.ingredientsTableHeightConstraint.constant = self.ingredientsTableView.contentSize.height
            self.view.layoutIfNeeded()
        }
    }
    
    func owner() async -> String {
        if let details = AccountDetailsStore.shared.accountDetails {
            return details.displayName
        } else {
            guard let uid = Auth.auth().currentUser?.uid else { return "--" }

            let (success, _, user) = await AccountDetailsStore.shared.fetchAccount(uid)

            if success {
                return user?.name ?? "--"
            } else {
                return "--"
            }
        }
    }
    
    @objc private func assignCookbook() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        let vc = AssignCookbookController(assigned: assignedCookbooks)
        vc.onAssign = { [weak self] assignedCookbooksRes in
            self?.assignedCookbooks = assignedCookbooksRes
            Task {
                let cookbookIds = assignedCookbooksRes.map { $0.id }
                await self?.assignCookbookHandler(cookbookIds: cookbookIds)
            }
            
        }
        let nav = UINavigationController(rootViewController: vc)
        present(nav, animated: true)
    }
    
    func assignCookbookHandler(cookbookIds: [Int]) async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let (_, error, res): (Bool, String?, Recipe?) = await recipesApi.setRecipeCookbooks(recipeId: recipe.id, userId: uid, cookbooks: cookbookIds)
        if let errorMessage = error {
            Utilities.showDialog(on: self, title: "Failed to Assign Cookbooks", message: errorMessage)
            return
        }
        guard let res else { return }
        await RecipeStore.shared.update(res)
        let cookbooksToUpdate = res.cookbooks + (res.unassignedCookbooks ?? [])
        for cb in cookbooksToUpdate {
            CookbookStore.shared.update(cb)
        }
        CookbookStore.shared.updateRecipes(res)
        assignedLabelText()
    }
    
    func assignedLabelText() {
        if assignedCookbooks.count > 0 {
            let cbLabel = assignedCookbooks.count > 2 ? "Multiple Cookbooks" : assignedCookbooks.map({ $0.title }).joined(separator: ", ")
            cookbookLabel.setAccentText(cbLabel)
        } else {
            cookbookLabel.setAccentText("--")
        }
    }
    
    @objc func openUrl() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        guard let urlString = recipe.sourceUrl, let url = URL(string: urlString) else { return }
        UIApplication.shared.open(url)
    }
    
    @objc func openShare() {
        guard let url = URL(string: "\(Constants.UI_URL)/recipe?id=\(recipe.id)") else { return }
        share([url])
    }

    @objc func editTapped() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        let recipeCreateController = RecipeCreateController(editing: recipe)
        let navController = CustomNavigationController(rootViewController: recipeCreateController)
        recipeCreateController.onSave = { [weak self] editedRecipe in
            RecipeStore.shared.resetPagination()
            Task {
                await RecipeStore.shared.update(editedRecipe)
            }
            let cookbooksToUpdate = editedRecipe.cookbooks + (editedRecipe.unassignedCookbooks ?? [])
            for cb in cookbooksToUpdate {
                CookbookStore.shared.update(cb)
            }
            CookbookStore.shared.updateRecipes(editedRecipe)
            self?.recipe = editedRecipe
            self?.configure(with: editedRecipe)
            
        }
        self.present(navController, animated: true, completion: nil)
    }
    
    @objc func forkTapped() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        Task {
            let (success, error) = await forkedApi.createForked(recipeId: recipe.id)
            if let errorMessage = error {
                Utilities.showDialog(on: self, title: "Failed to Fork Recipe", message: errorMessage)
                return
            }
            if success {
                Utilities.showToast(on: self, message: "Recipe Forked!")
                cookbookButton.isHidden = false
                let forkButton = UIBarButtonItem(title: "Unfork", style: .done, target: self, action: #selector(unForkTapped))
                navigationItem.rightBarButtonItem = forkButton
                RecipeStore.shared.resetPagination()
                RecipeStore.shared.add(recipe)
                AccountDetailsStore.shared.add(.fork)
            }
        }
    }
    
    @objc func unForkTapped() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        Task {
            let (success, error) = await forkedApi.removeFork(recipeId: recipe.id)
            if let errorMessage = error {
                Utilities.showDialog(on: self, title: "Failed to Unfork Recipe", message: errorMessage)
                return
            }
            if success {
                Utilities.showToast(on: self, message: "Recipe Unforked!")
                cookbookButton.isHidden = true
                let forkButton = UIBarButtonItem(title: "Fork", style: .done, target: self, action: #selector(forkTapped))
                navigationItem.rightBarButtonItem = forkButton
                assignedCookbooks = []
                assignedLabelText()
                RecipeStore.shared.remove(recipe)
                AccountDetailsStore.shared.remove(.fork)
                CookbookStore.shared.recipeDeletedOrUnfork(recipe)
            }
        }
    }
    
    @objc private func handleRefresh() {
        Task {
            defer { refreshControl.endRefreshing() }
            guard let newRecipeData = await Utilities.findRecipeById(id: recipe.id, forceServer: true) else { return }
            configure(with: newRecipeData)
        }
    }
    
    
    let coverImage: UIImageView = {
        let image = UIImage(named: "logo-simple")
        let imageView = UIImageView(image: image)
        imageView.tintColor = UIColor.olive
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFit
        imageView.layer.cornerRadius = 12
        imageView.alpha = 0.90
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    let titleLabel = ForkLabel.makeBigGloock(text: "--")
    let forkedByLabel = ForkLabel.accent(text: "--", icon: "logo-simple", isSystemIcon: false)
    let forkedDate = ForkLabel.accent(text: "--", icon: "clock")
    let cookbookLabel = ForkLabel.accent(text: "--", icon: "books.vertical.fill")
    let privacyLabel = ForkLabel.accent(text: "Private", icon: "lock.fill")
    let cookbookButton = ForkButton.fill(title: nil, imageName: "books.vertical.fill")
    let linkButton = ForkButton.fill(title: nil, imageName: "cursorarrow.rays")
    let shareButton = ForkButton.fill(title: nil, imageName: "square.and.arrow.up")
    
    let ingredientsLabel = ForkLabel.makeBig(text: "Ingredients")
    lazy var ingredientsTableView: UITableView = {
        let tv = UITableView()
        tv.register(DetailsIngredientCell.self, forCellReuseIdentifier: DetailsIngredientCell.reuseID)
        tv.dataSource = self
        tv.delegate = self
        tv.separatorStyle = .singleLine
        tv.backgroundColor = UIColor.lightBg
        tv.isScrollEnabled = false
        tv.clipsToBounds = true
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    let stepsLabel = ForkLabel.makeBig(text: "Steps")
    lazy var stepsTableView: UITableView = {
        let tv = UITableView()
        tv.register(DetailsStepCell.self, forCellReuseIdentifier: DetailsStepCell.reuseID)
        tv.dataSource = self
        tv.delegate = self
        tv.backgroundColor = UIColor.lightBg
        tv.separatorStyle = .singleLine
        tv.isScrollEnabled = false
        tv.clipsToBounds = true
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    let notesLabel = ForkLabel.makeBig(text: "Notes")
    let notesTextView: UITextView = {
        let textView = UITextView()
        textView.isUserInteractionEnabled = false
        textView.text = "--"
        textView.textColor = UIColor.brown
        textView.backgroundColor = UIColor.lightBg
        textView.tintColor = UIColor.olive
        textView.font = UIFont.systemFont(ofSize: 15)
        textView.textContainerInset = UIEdgeInsets(top: 0, left: 2, bottom: 8, right: 2)
        textView.layer.cornerRadius = 11;
        textView.isScrollEnabled = false
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()
    
    func setupUI() {
        let scrollView = UIScrollView()
        scrollView.delegate = self
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)

        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Photo + details stack
        let photoStack = UIStackView(arrangedSubviews: [coverImage, buildRightStack()])
        photoStack.axis = .horizontal
        photoStack.spacing = 12
        photoStack.alignment = .fill
        photoStack.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(photoStack)
        contentView.addSubview(ingredientsLabel)
        contentView.addSubview(ingredientsTableView)
        contentView.addSubview(stepsLabel)
        contentView.addSubview(stepsTableView)
        contentView.addSubview(notesLabel)
        contentView.addSubview(notesTextView)
        
        ingredientsTableHeightConstraint = ingredientsTableView.heightAnchor.constraint(equalToConstant: 44)
        stepsTableHeightConstraint = stepsTableView.heightAnchor.constraint(equalToConstant: 44)

        NSLayoutConstraint.activate([
            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
 
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // Photo
            photoStack.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            photoStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            photoStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            photoStack.heightAnchor.constraint(equalToConstant: 120),
 
            coverImage.widthAnchor.constraint(equalToConstant: 120),
            
            ingredientsLabel.topAnchor.constraint(equalTo: photoStack.bottomAnchor, constant: 16),
            ingredientsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
 
            ingredientsTableView.topAnchor.constraint(equalTo: ingredientsLabel.bottomAnchor, constant: 4),
            ingredientsTableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            ingredientsTableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            ingredientsTableHeightConstraint,

            stepsLabel.topAnchor.constraint(equalTo: ingredientsTableView.bottomAnchor, constant: 16),
            stepsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
 
            stepsTableView.topAnchor.constraint(equalTo: stepsLabel.bottomAnchor, constant: 4),
            stepsTableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stepsTableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stepsTableHeightConstraint,
            
            notesLabel.topAnchor.constraint(equalTo: stepsTableView.bottomAnchor, constant: 16),
            notesLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            notesTextView.topAnchor.constraint(equalTo: notesLabel.bottomAnchor, constant: 8),
            notesTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            notesTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            notesTextView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)

        ])
    }
    
    func buildRightStack() -> UIView {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        
        let topStack = UIStackView(arrangedSubviews: [forkedByLabel, forkedDate, cookbookLabel, privacyLabel])
        topStack.axis = .vertical
        topStack.spacing = 5
        topStack.alignment = .fill
        topStack.distribution = .fill
        topStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(topStack)
        
        let bottomStack = UIStackView(arrangedSubviews: [cookbookButton, linkButton, shareButton])
        bottomStack.axis = .horizontal
        bottomStack.spacing = 10
        bottomStack.alignment = .fill
        bottomStack.distribution = .fillEqually
        bottomStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bottomStack)
        forkedByLabel.heightAnchor.constraint(equalToConstant: 17).isActive = true
        cookbookLabel.heightAnchor.constraint(equalToConstant: 17).isActive = true
        forkedDate.heightAnchor.constraint(equalToConstant: 17).isActive = true
        privacyLabel.heightAnchor.constraint(equalToConstant: 17).isActive = true
        
        NSLayoutConstraint.activate([
            topStack.topAnchor.constraint(equalTo: view.topAnchor),
            topStack.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topStack.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            bottomStack.topAnchor.constraint(equalTo: topStack.bottomAnchor, constant: 5),
            bottomStack.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomStack.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomStack.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        return view
    }

        
}

