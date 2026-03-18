//
//  CookbooksController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/14/26.
//
import UIKit

struct Cookbook {
    let id: Int
    let ownerId: String
    let title: String
    let createdAt: Date
    let updatedAt: Date
}
enum CookbooksSort: String, CaseIterable {
    case alphabetical = "Alphabetical"
    case lastModified = "Last Modified"
    case oldestFirst = "Oldest First"
    case newestFirst = "Newest First"
}
class CookbooksController: UITableViewController, UISearchResultsUpdating {

    var cookbooks: [Cookbook] = [
        Cookbook(id: 1, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Lunch", createdAt: Date(), updatedAt: Date()),
        Cookbook(id: 2, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Dinner", createdAt: Date(), updatedAt: Date()),
        Cookbook(id: 3, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Special Occasion", createdAt: Date(), updatedAt: Date()),
        Cookbook(id: 4, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Desserts", createdAt: Date(), updatedAt: Date()),
        Cookbook(id: 5, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Family Secrets", createdAt: Date(), updatedAt: Date())
    ]
    var filteredCookbooks: [Cookbook] = []


    var searchController: UISearchController!
    var isSearching: Bool {
        return searchController.isActive && !(searchController.searchBar.text?.isEmpty ?? true)
    }
    var selectedSort: CookbooksSort = .newestFirst

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "My Cookbooks"
        navigationItem.largeTitleDisplayMode = .always
        navigationController?.navigationBar.prefersLargeTitles = true
        let sortButton = UIBarButtonItem(image: UIImage(systemName: "chevron.up.chevron.down"), style: .plain, target: self, action: #selector(sortTapped))
        let plusButton = UIBarButtonItem(
            image: UIImage(systemName: "plus"),
            style: .plain,
            target: self,
            action: #selector(handleAddCookbook)
        )
        sortButton.tintColor = UIColor.olive
        plusButton.tintColor = UIColor.olive
        navigationItem.rightBarButtonItems = [plusButton, sortButton]
        tableView.backgroundColor = UIColor.lightBg
        tableView.separatorColor = .clear
        tableView.register(CookbookCell.self, forCellReuseIdentifier: CookbookCell.reuseID)

        
        if let saved = UserDefaults.standard.string(forKey: "cookbooksSort"),
           let sort = CookbooksSort(rawValue: saved) {
            selectedSort = sort
        }
        
//        setupUI()
        setupSearch()
//        loadCookbooks()
        
    }
    
    @objc func handleAddCookbook() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        let editCookbookController = EditCookbookController(editingCookbook: nil)
        let nav = UINavigationController(rootViewController: editCookbookController)
        if let sheet = nav.sheetPresentationController {
            sheet.detents = [.custom{ context in return 300 }, .large()] // Set to medium (half height) and large (full screen)
            sheet.prefersGrabberVisible = true   // Show grabber at the top of the modal
            sheet.preferredCornerRadius = 16     // Optional: add corner radius
        }
        self.present(nav, animated: true, completion: nil)
    }
    
    @objc func sortTapped() {
        let vc = SortController(selected: selectedSort, title: "Sort Cookbooks")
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
                cookbooks.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            case .lastModified:
                cookbooks.sort { $0.updatedAt > $1.updatedAt }
            case .oldestFirst:
                cookbooks.sort { $0.createdAt < $1.createdAt }
            case .newestFirst:
                cookbooks.sort { $0.createdAt > $1.createdAt }
            }
        tableView.reloadData()
    }
    
    func updateSearchResults(for searchController: UISearchController) {
        guard let query = searchController.searchBar.text?.lowercased() else { return }
        filteredCookbooks = cookbooks.filter { $0.title.lowercased().contains(query) }
        tableView.reloadData()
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
