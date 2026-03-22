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
    let imageUrl: String?
    let recipeUrl: String?
    let ownerId: String
    let ingredients: [String]?
    let steps: [String]?
    let notes: String?
    let isPrivate: Bool
    let createdAt: Date
    let updatedAt: Date
    let cookbooks: [Cookbook]
}

enum RecipeSort: String, CaseIterable {
    case alphabetical = "Alphabetical"
    case lastModified = "Last Modified"
    case oldestFirst = "Oldest First"
    case newestFirst = "Newest First"
}

class HomeController: UIViewController, UISearchResultsUpdating {
    var controllerTitle: String = "My Recipes"
    var recipes: [Recipe] = []
    var filteredRecipes: [Recipe] = []
    var searchController: UISearchController!
    var isSearching: Bool {
        return searchController.isActive && !(searchController.searchBar.text?.isEmpty ?? true)
    }
    
    var selectedSort: RecipeSort = .newestFirst
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = controllerTitle
        navigationItem.largeTitleDisplayMode = .always
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.backBarButtonItem = UIBarButtonItem(title: controllerTitle, style: .plain, target: nil, action: nil)
        let sortButton = UIBarButtonItem(image: UIImage(systemName: "chevron.up.chevron.down"), style: .plain, target: self, action: #selector(sortTapped))
        sortButton.tintColor = UIColor.olive
        navigationItem.rightBarButtonItem = sortButton
        view.backgroundColor = UIColor.lightBg
        collectionView.delegate = self

        if let saved = UserDefaults.standard.string(forKey: "recipeSort"),
           let sort = RecipeSort(rawValue: saved) {
            selectedSort = sort
        }
        
        setupUI()
        setupSearch()
        loadRecipes()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        checkIfSignedIn()
    }
    
    func checkIfSignedIn() {
        guard Auth.auth().currentUser == nil else { return } // user signed in
        let signInController = SignInController()
        signInController.modalPresentationStyle = .fullScreen
        present(signInController, animated: true, completion: nil)
    }
    
    @objc func sortTapped() {
        let vc = SortController(selected: selectedSort, title: "Sort Recipes")
        vc.onSelect = { [weak self] newSort in
            self?.selectedSort = newSort
            UserDefaults.standard.set(newSort.rawValue, forKey: "recipeSort")
            self?.applySort()
        }
        let nav = UINavigationController(rootViewController: vc)

        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.custom { _ in 250 }]
            sheet.preferredCornerRadius = 16
        }

        present(nav, animated: true)
    }
    
    private func applySort() {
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

    
    
    private func loadRecipes() {
        recipes = [
            Recipe(id: 1, title: "Creamy Garlic Pasta", imageUrl: "https://www.smartschoolhouse.com/wp-content/uploads/2015/03/CHICKEN-BROCCOLI-PASTA-17-of-25.jpg", recipeUrl: "https://www.smartschoolhouse.com/easy-recipe/chicken-and-broccoli-pasta",  ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", ingredients: [ "8 ounces uncooked pasta (such as rotini or penne)",
                                                                                                                                                                                     "2 tablespoons butter", "3 cloves garlic, minced",
                                                                                                                                                                                          "2 tablespoons all-purpose flour", "1 cup chicken broth",
                                                                                                                                                                                          "¾ cup milk", "¼ teaspoon dried parsley", "¼ teaspoon salt, or to taste",
                                                                                                                                                                                          "¼ teaspoon ground black pepper, or to taste",
                                                                                                                                                                                          "¼ cup grated Parmesan cheese"
                                                                                                                                                                                        ], steps: [ "Bring a large pot of lightly salted water to a boil. Cook pasta in boiling water, stirring occasionally, until tender yet firm to the bite, 8 to 10 minutes. Drain.",
                                                                                                                                                                                                    "Meanwhile, melt butter in a medium saucepan over medium heat. Add garlic and cook until fragrant, 1 to 2 minutes.",
                                                                                                                                                                                                    "Whisk in flour until smooth and bubbly, about 1 minute.",
                                                                                                                                                                                                    "Gradually whisk in chicken broth and milk. Bring to a simmer, whisking constantly, until sauce has thickened, about 5 minutes.",
                                                                                                                                                                                                    "Stir in parsley, salt, and pepper. Remove from heat and stir in Parmesan cheese until melted.",
                                                                                                                                                                                                    "Toss cooked pasta with the sauce and serve."
                                                                                                                                                                                                  ], notes: "Dont forget to warm up the overn! Gradually whisk in chicken broth and milk. Bring to a simmer, whisking constantly, until sauce has thickened, about 5 minutes. Gradually whisk in chicken broth and milk. Bring to a simmer, whisking constantly, until sauce has thickened, about 5 minutes. Gradually whisk in chicken broth and milk. Bring to a simmer, whisking constantly, until sauce has thickened, about 5 minutes. Gradually whisk in chicken broth and milk. Bring to a simmer, whisking constantly, until sauce has thickened, about 5 minutes. Gradually whisk in chicken broth and milk. Bring to a simmer, whisking constantly, until sauce has thickened, about 5 minutes. Gradually whisk in chicken broth and milk. Bring to a simmer, whisking constantly, until sauce has thickened, about 5 minutes. Gradually whisk in chicken broth and milk. Bring to a simmer, whisking constantly, until sauce has thickened, about 5 minutes.", isPrivate: false,  createdAt: Date(), updatedAt: Date(), cookbooks: [Cookbook(id: 1, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Lunch", createdAt: Date(), updatedAt: Date())]),
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               Recipe(id: 2, title: "Burger", imageUrl: "https://assets.epicurious.com/photos/556dd2d1d8348b711704fee9/1:1/w_1920,c_limit/56389604_insanity-burger_6x4.jpg", recipeUrl: nil, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", ingredients: [], steps: [], notes: nil,  isPrivate: false, createdAt: Date(), updatedAt: Date(), cookbooks: [Cookbook(id: 1, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Lunch", createdAt: Date(), updatedAt: Date())]),
            Recipe(id: 3, title: "Sandwich", imageUrl: nil, recipeUrl: nil, ownerId: "000000wXFvP9uFN8hh0GAK3iR2z2", ingredients: [], steps: [], notes: nil,  isPrivate: false, createdAt: Date(), updatedAt: Date(), cookbooks: [Cookbook(id: 1, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Lunch", createdAt: Date(), updatedAt: Date())]),
            Recipe(id: 4, title: "Pizza", imageUrl: "https://feelgoodfoodie.net/wp-content/uploads/2021/02/Sheet-Pan-Pizza-6.jpg", recipeUrl: nil, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", ingredients: [], steps: [], notes: nil,  isPrivate: false, createdAt: Date(), updatedAt: Date(), cookbooks: [Cookbook(id: 1, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Lunch", createdAt: Date(), updatedAt: Date())]),
            Recipe(id: 5, title: "French Fries with Ketchup and Mustard", imageUrl: nil, recipeUrl: nil, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", ingredients: [], steps: [], notes: nil,  isPrivate: false, createdAt: Date(), updatedAt: Date(), cookbooks: [Cookbook(id: 1, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Lunch", createdAt: Date(), updatedAt: Date())]),
            Recipe(id: 6, title: "Ice Cream", imageUrl: "https://barefeetinthekitchen.com/wp-content/uploads/2018/05/Easiest-Ice-Cream-1-1-of-1-1024x731.jpg", recipeUrl: nil, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", ingredients: [], steps: [], notes: nil, isPrivate: true, createdAt: Date(), updatedAt: Date(), cookbooks: [Cookbook(id: 1, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Lunch", createdAt: Date(), updatedAt: Date())]),
                       Recipe(id: 7, title: "Muffins", imageUrl: nil, recipeUrl: nil, ownerId: "000000wXFvP9uFN8hh0GAK3iR2z2", ingredients: [], steps: [], notes: nil, isPrivate: true, createdAt: Date(), updatedAt: Date(), cookbooks: [Cookbook(id: 1, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Lunch", createdAt: Date(), updatedAt: Date())]),

        ]
        collectionView.reloadData()
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard let previousVC = navigationController?.viewControllers.dropLast().last else { return }
        if scrollView.contentOffset.y > -120.0 {
            previousVC.navigationItem.backBarButtonItem = UIBarButtonItem(title: nil, style: .plain, target: nil, action: nil)
        } else {
            previousVC.navigationItem.backBarButtonItem = UIBarButtonItem(title: previousVC.navigationItem.title ?? "", style: .plain, target: nil, action: nil)
        }
    }
    
    func updateSearchResults(for searchController: UISearchController) {
        guard let query = searchController.searchBar.text?.lowercased() else { return }
        filteredRecipes = recipes.filter { $0.title.lowercased().contains(query) }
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
        cv.delegate = self
        cv.dataSource = self
        cv.register(RecipeCell.self, forCellWithReuseIdentifier: RecipeCell.reuseID)
        return cv
    }()
    
    func setupUI() {
        view.addSubview(collectionView)

        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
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
