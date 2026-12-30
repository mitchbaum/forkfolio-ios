//
//  HomeController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/4/26.
//

import UIKit
import FirebaseAuth

struct Recipe: Codable {
    let id: Int
    let title: String
    var imageUrl: String?
    var sourceUrl: String?
    let ownerId: String
    let ownerUsername: String?
    let ownerName: String?
    let ingredients: [String]
    let steps: [String]
    let notes: String?
    let isPrivate: Bool
    let createdAt: Date
    let updatedAt: Date
    var cookbooks: [Cookbook]
    let unassignedCookbooks: [Cookbook]?
}

enum RecipeSort: String, CaseIterable {
    case alphabetical = "Alphabetical"
    case lastModified = "Last Modified"
    case oldestFirst = "Oldest First"
    case newestFirst = "Newest First"
}

class HomeController: UIViewController, UISearchResultsUpdating {
    var controllerTitle: String = "My Recipes"
    var recipeOverride: [Recipe]? = nil // if opening cookbook, pass different recipes array to this controller
    private var isCookbookMode: Bool { recipeOverride != nil }
    var recipes: [Recipe] {
        get { recipeOverride ?? RecipeStore.shared.recipes }
        set { // WRITE: newValue is whatever was assigned (e.g. recipes[i] = x or recipes = list).
            if isCookbookMode {
                // Cookbook mode: save to the local override so the home feed is untouched.
                recipeOverride = newValue
            } else {
                // Home mode: save to the shared store so every screen sees the change.
                RecipeStore.shared.recipes = newValue
            }
        }
    }
    var filteredRecipes: [Recipe] = []
    var searchController: UISearchController!
    var isSearching: Bool {
        return searchController.isActive && !(searchController.searchBar.text?.isEmpty ?? true)
    }
    var searchTask: Task<Void, Never>? = nil
    
    var selectedSort: RecipeSort = .newestFirst
    private let refreshControl = UIRefreshControl()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        spinnerLabel.isHidden = true
        NotificationCenter.default.addObserver(self, selector: #selector(fetchRecipesAndCookbooks), name: .initFetchRecipesAndCookbooks, object: nil)
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        navigationItem.title = controllerTitle
        navigationItem.largeTitleDisplayMode = .always
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.backBarButtonItem = UIBarButtonItem(title: controllerTitle, style: .plain, target: nil, action: nil)
        let sortButton = UIBarButtonItem(image: UIImage(systemName: "chevron.up.chevron.down"), style: .plain, target: self, action: #selector(sortTapped))
        sortButton.tintColor = UIColor.olive
        navigationItem.rightBarButtonItems = [sortButton]
        Utilities.updateLastRecipeButton(for: self, target: self, action: #selector(lastTapped))
        view.backgroundColor = UIColor.lightBg
        collectionView.delegate = self
        collectionView.refreshControl = refreshControl
        collectionView.alwaysBounceVertical = true

        if let saved = UserDefaults.standard.string(forKey: "recipeSort"),
           let sort = RecipeSort(rawValue: saved) {
            selectedSort = sort
        }
        
        setupUI()
        setupSearch()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard Auth.auth().currentUser != nil else {
            checkIfSignedIn()
            return
        }
        Utilities.updateLastRecipeButton(for: self, target: self, action: #selector(lastTapped))
        applyLocalSort()
    }
    
    
    @objc func fetchRecipesAndCookbooks() {
        emptyStateView.isHidden = true
        spinnerStack.isHidden = false
        spinner.startAnimating()
        spinnerLabel.isHidden = false
        collectionView.isHidden = true

        
        Task {
            await RecipeStore.shared.initFetch()
            await CookbookStore.shared.load()
            recipesLoaded()
            applyLocalSort()
            await checkForUpdates()
        }
    }
    
    func recipesLoaded() {
        recipes = RecipeStore.shared.recipes
        collectionView.reloadData()
        updateEmptyState()
        spinnerStack.isHidden = true
        emptyStateView.isHidden = true
        spinnerLabel.isHidden = true
        spinner.stopAnimating()
        
    }
    
    func checkForUpdates() async {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        let forkedIds: [Int] = recipes.filter { $0.ownerId != uid }.map(\.id)
        guard !forkedIds.isEmpty else { return }

        let checkStart = Date()
        let lastCheck = (UserDefaults.standard.object(forKey: "lastUpdateCheck") as? Date)?.addingTimeInterval(-60) ?? Date(timeIntervalSince1970: 0)
        let (success, error, updated) = await recipesApi.fetchUpdates(recipeIds: forkedIds, since: lastCheck)
        guard success else {
            print("checkForUpdates error:", error ?? "unknown error")
            Utilities.showToast(on: self, message: "Unable to check for forked recipe updates, we'll try again soon. No action is required.", style: .warning, duration: 5000)
            return
        }
        if !updated.isEmpty {
            // 1. Merge: keep the user's local cookbook membership
            var merged: [Recipe] = []
            for var recipe in updated {
                if let local = recipes.first(where: { $0.id == recipe.id }) {
                    recipe.cookbooks = local.cookbooks
                } else if let cached = await RecipeCache.shared.get(recipe.id) {
                    recipe.cookbooks = cached.cookbooks
                }
                merged.append(recipe)
            }
            
            // 2. Cache the merged copies
            await RecipeCache.shared.setAll(updated)
            
            // 3. Update memory + cookbooks, tracking changed rows
            var changed: [IndexPath] = []
            for recipe in merged {
                if let index = recipes.firstIndex(where: { $0.id == recipe.id }) {
                    recipes[index] = recipe
                    changed.append(IndexPath(item: index, section: 0))
                }
                CookbookStore.shared.updateRecipes(recipe)
            }
            
            // 4. Refresh UI
            collectionView.reloadItems(at: changed)
        }
        UserDefaults.standard.set(checkStart, forKey: "lastUpdateCheck")
    }
    
    @objc private func handleRefresh() {
        Task {
            defer { refreshControl.endRefreshing() }
            guard !isCookbookMode else { return }   // cookbook recipes are already loaded, pull to refresh would load home recipes in cookbook
            await RecipeStore.shared.initFetch() // TODO: refresh doesnt requery the server anymore (change after cache concept was done)
            recipesLoaded()
            applyLocalSort()
        }
    }
    
    deinit { NotificationCenter.default.removeObserver(self) } // cleanup notification to prevent memory leaks/crashes, this gets called as part of the deallocation memory process by the system
    
    func checkIfSignedIn() {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first else { return }
        let newRoot = SignInController()
        let navController = UINavigationController(rootViewController: newRoot)
        UIView.transition(with: window,
                          duration: 0.3,
                          options: .transitionCrossDissolve,
                          animations: {
            window.rootViewController = navController
            window.makeKeyAndVisible()
        })
    }
    
    func updateEmptyState() {
        let isEmpty = RecipeStore.shared.recipes.isEmpty
        emptyStateView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }
    
    @objc func lastTapped() {
        Task {
            let recipeId = UserDefaults.standard.integer(forKey: "lastRecipeId")
            guard let recipe = await Utilities.findRecipeById(id: recipeId) else { return }
            await MainActor.run {
                let detailVC = RecipeDetailsController(recipe: recipe)
                navigationController?.pushViewController(detailVC, animated: true)
            }
        }
    }
    
    @objc func sortTapped() {
        let vc = SortController(selected: selectedSort, title: "Sort Recipes")
        vc.onSelect = { [weak self] newSort in
            self?.selectedSort = newSort
            UserDefaults.standard.set(newSort.rawValue, forKey: "recipeSort")
            if self?.recipeOverride != nil {
                self?.applyLocalSort()
            } else {
                self?.applyServerSort()
            }
            
        }
        let nav = UINavigationController(rootViewController: vc)

        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.custom { _ in 250 }]
            sheet.preferredCornerRadius = 16
        }

        present(nav, animated: true)
    }
    
    func applyServerSort() {
        Task {
            await RecipeStore.shared.initFetch()
            recipes = RecipeStore.shared.recipes
            await MainActor.run {
                collectionView.reloadData()
            }
        }
    }
    
    func applyLocalSort() {
        switch selectedSort {
        case .alphabetical:
            recipes.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .lastModified:
            recipes.sort { $0.updatedAt > $1.updatedAt }
        case .oldestFirst:
            recipes.sort { $0.createdAt < $1.createdAt }
        case .newestFirst:
            recipes.sort { $0.createdAt > $1.createdAt }
        }
        collectionView.reloadData()
    }

    var lastContentOffset: CGFloat = 0

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentOffset = scrollView.contentOffset.y
        let isScrollingDown = currentOffset > lastContentOffset
        lastContentOffset = currentOffset
        if let previousVC = navigationController?.viewControllers.dropLast().last {
            if currentOffset > -120.0 {
                previousVC.navigationItem.backBarButtonItem = UIBarButtonItem(title: nil, style: .plain, target: nil, action: nil)
            } else {
                previousVC.navigationItem.backBarButtonItem = UIBarButtonItem(title: previousVC.navigationItem.title ?? "", style: .plain, target: nil, action: nil)
            }
        }
        guard recipeOverride == nil else { return }
        
        guard isScrollingDown,
              scrollView.frame.height > 0,
              scrollView.contentSize.height > 0,
              !RecipeStore.shared.isFetching,
              RecipeStore.shared.hasMore
        else { return }
        
        let threshold = scrollView.contentSize.height - scrollView.frame.height - 200
        guard currentOffset > threshold else { return }
        
        Task {
            await RecipeStore.shared.fetchNextPage()
            recipes = RecipeStore.shared.recipes
            await MainActor.run { applyLocalSort() }
        }
    }
    
    
    func updateSearchResults(for searchController: UISearchController) {
        let query = (searchController.searchBar.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            filteredRecipes = []
            collectionView.reloadData()
            return
        }

        let words = query.split(separator: " ").map(String.init) // handles multi-word queries like "chicken soup" matches "soup with chicken"
        filteredRecipes = recipes.filter { recipe in
            words.allSatisfy { recipe.title.localizedCaseInsensitiveContains($0) }
        }
        collectionView.reloadData()
    }
    
    lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 12
        layout.minimumLineSpacing = 12

        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.translatesAutoresizingMaskIntoConstraints = false
        cv.contentInsetAdjustmentBehavior = .automatic
        cv.backgroundColor = .clear
        cv.keyboardDismissMode = .onDrag
        cv.showsVerticalScrollIndicator = false
        cv.showsHorizontalScrollIndicator = false
        cv.alwaysBounceVertical = true
        cv.delegate = self
        cv.dataSource = self
        cv.register(RecipeCell.self, forCellWithReuseIdentifier: RecipeCell.reuseID)
        return cv
    }()
    
    let spinner: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.color = UIColor.brown
        spinner.translatesAutoresizingMaskIntoConstraints = false
        return spinner
    }()

    let spinnerLabel = ForkLabel.make(text: "Loading recipes...")

    lazy var spinnerStack: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [spinner, spinnerLabel])
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()
    
    let emptyStateView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.isHidden = true
        return view
    }()

    let emptyStateImage: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "logo-simple"))
        imageView.tintColor = UIColor.brown
        imageView.contentMode = .scaleAspectFit
        imageView.alpha = 0.4
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()

    let emptyStateLabel = ForkLabel.accent(text: "No recipes yet")
    let emptyStateSubLabel = ForkLabel.accent(text: "Use the menu below to fork your first recipe")

    
    func setupUI() {
        view.addSubview(collectionView)
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        view.addSubview(spinnerStack)
        NSLayoutConstraint.activate([
            spinnerStack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinnerStack.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        emptyStateView.addSubview(emptyStateImage)
        emptyStateView.addSubview(emptyStateLabel)
        emptyStateView.addSubview(emptyStateSubLabel)
        view.addSubview(emptyStateView)

        NSLayoutConstraint.activate([
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            emptyStateImage.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
            emptyStateImage.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyStateImage.widthAnchor.constraint(equalToConstant: 80),
            emptyStateImage.heightAnchor.constraint(equalToConstant: 80),
            
            emptyStateLabel.topAnchor.constraint(equalTo: emptyStateImage.bottomAnchor, constant: 12),
            emptyStateLabel.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            
            emptyStateSubLabel.topAnchor.constraint(equalTo: emptyStateLabel.bottomAnchor, constant: 12),
            emptyStateSubLabel.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyStateSubLabel.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor),
        ])
    }
    
    func setupSearch() {
        searchController = UISearchController(searchResultsController: nil)
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false

        // Style
        searchController.searchBar.backgroundColor = UIColor.lightBg
        let searchTextField = searchController.searchBar.searchTextField
        searchTextField.layer.backgroundColor = UIColor.lightBg.cgColor
        searchTextField.backgroundColor = UIColor.lightBg
        searchTextField.textColor = UIColor.brown

        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = true
        definesPresentationContext = true
    }
    
    
}
