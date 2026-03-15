//
//  HomeController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/4/26.
//

import UIKit
import FirebaseAuth

struct HomeRecipe {
    let id: String
    let title: String
    let imageURL: String?
}

enum RecipeSort: String, CaseIterable {
    case alphabetical = "Alphabetical"
    case lastModified = "Last Modified"
    case oldestFirst = "Oldest First"
    case newestFirst = "Newest First"
}

class HomeController: UIViewController, UISearchResultsUpdating {
    var controllerTitle: String = "My Recipes"
    var recipes: [HomeRecipe] = []
    var filteredRecipes: [HomeRecipe] = []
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
        let sortButton = UIBarButtonItem(image: UIImage(systemName: "chevron.up.chevron.down"), style: .plain, target: self, action: #selector(sortTapped))
        sortButton.tintColor = UIColor.olive
        navigationItem.rightBarButtonItem = sortButton
        view.backgroundColor = UIColor.lightBg
        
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
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 16
        }

        present(nav, animated: true)
    }
    
    private func applySort() {
        switch selectedSort {
            case .alphabetical:
                recipes.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }

            case .lastModified:
                //recipes.sort { $0.lastModified > $1.lastModified }
                recipes.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }

            case .oldestFirst:
                //recipes.sort { $0.createdAt < $1.createdAt }
                recipes.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }

            case .newestFirst:
                //recipes.sort { $0.createdAt > $1.createdAt }
                recipes.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            }

        collectionView.reloadData()
    }

    
    
    private func loadRecipes() {
        recipes = [
            HomeRecipe(id: "1", title: "Pasta", imageURL: "https://www.smartschoolhouse.com/wp-content/uploads/2015/03/CHICKEN-BROCCOLI-PASTA-17-of-25.jpg"),
            HomeRecipe(id: "2", title: "Burger", imageURL: "https://assets.epicurious.com/photos/556dd2d1d8348b711704fee9/1:1/w_1920,c_limit/56389604_insanity-burger_6x4.jpg"),
            HomeRecipe(id: "3", title: "Sandwich", imageURL: nil),
            HomeRecipe(id: "4", title: "Pizza", imageURL: "https://feelgoodfoodie.net/wp-content/uploads/2021/02/Sheet-Pan-Pizza-6.jpg"),
            HomeRecipe(id: "5", title: "French Fries with Ketchup and Mustard", imageURL: nil),
            HomeRecipe(id: "6", title: "Ice Cream", imageURL: "https://barefeetinthekitchen.com/wp-content/uploads/2018/05/Easiest-Ice-Cream-1-1-of-1-1024x731.jpg"),
            HomeRecipe(id: "7", title: "Muffins", imageURL: nil)

        ]
        collectionView.reloadData()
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
