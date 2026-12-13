//
//  CookbooksController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/14/26.
//
import UIKit

struct Cookbook: Codable {
    let id: Int
    let ownerId: String
    let title: String
    let createdAt: Date
    let updatedAt: Date
    var recipeCount: Int?
    var recipes: [Recipe]?
}
enum CookbooksSort: String, CaseIterable {
    case alphabetical = "Alphabetical"
    case lastModified = "Last Modified"
    case oldestFirst = "Oldest First"
    case newestFirst = "Newest First"
}
class CookbooksController: UITableViewController, UISearchResultsUpdating {

    var cookbooks: [Cookbook] = CookbookStore.shared.cookbooks
    var filteredCookbooks: [Cookbook] = []


    var searchController: UISearchController!
    var isSearching: Bool {
        return searchController.isActive && !(searchController.searchBar.text?.isEmpty ?? true)
    }
    var selectedSort: CookbooksSort = .newestFirst
    let refresher = UIRefreshControl()

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "My Cookbooks"
        navigationItem.largeTitleDisplayMode = .always
        navigationController?.navigationBar.prefersLargeTitles = true
        let sortButton = UIBarButtonItem(image: UIImage(systemName: "chevron.up.chevron.down"), style: .plain, target: self, action: #selector(sortTapped))
        let plusButton = UIBarButtonItem(image: UIImage(systemName: "plus"), style: .plain, target: self, action: #selector(handleAddCookbook))
        sortButton.tintColor = UIColor.olive
        plusButton.tintColor = UIColor.olive
        navigationItem.rightBarButtonItems = [plusButton, sortButton]
        tableView.backgroundColor = UIColor.lightBg
        tableView.separatorColor = .clear
        tableView.register(CookbookCell.self, forCellReuseIdentifier: CookbookCell.reuseID)
        refresher.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        tableView.refreshControl = refresher
        
        if let saved = UserDefaults.standard.string(forKey: "cookbooksSort"),
           let sort = CookbooksSort(rawValue: saved) {
            selectedSort = sort
        }
        setupSearch()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        initCookbooks()
    }
    
    func initCookbooks() {
        cookbooks = CookbookStore.shared.cookbooks
        applySort()
        updateEmptyState()
    }
    
    @objc func handleAddCookbook() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        let editCookbookController = EditCookbookController(editingCookbook: nil)
        let nav = UINavigationController(rootViewController: editCookbookController)
        editCookbookController.onSave = { [weak self] newCookbook in
            CookbookStore.shared.add(newCookbook)
            self?.cookbooks = CookbookStore.shared.cookbooks
            self?.applySort()
        }
        self.present(nav, animated: true, completion: nil)
    }
    
    @objc func sortTapped() {
        let vc = SortController(selected: selectedSort, title: "Sort Cookbooks")
        vc.onSelect = { [weak self] newSort in
            self?.selectedSort = newSort
            UserDefaults.standard.set(newSort.rawValue, forKey: "cookbookSort")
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
                cookbooks.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            case .lastModified:
                cookbooks.sort { $0.updatedAt > $1.updatedAt }
            case .oldestFirst:
                cookbooks.sort { $0.createdAt < $1.createdAt }
            case .newestFirst:
                cookbooks.sort { $0.createdAt > $1.createdAt }
            }
        tableView.reloadData()
        updateEmptyState()
    }
    
    func updateSearchResults(for searchController: UISearchController) {
        guard let query = searchController.searchBar.text?.lowercased() else { return }
        filteredCookbooks = cookbooks.filter { $0.title.lowercased().contains(query) }
        tableView.reloadData()
        updateEmptyState()
    }
    
    @objc private func handleRefresh() {
        Task {
            defer { refresher.endRefreshing() }
            await CookbookStore.shared.fetch()
            initCookbooks()
        }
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
    
    func updateEmptyState() {
        guard cookbooks.isEmpty else {
            tableView.backgroundView = nil
            return
        }

        let emptyStateImage: UIImageView = {
            let imageView = UIImageView(image: UIImage(systemName: "text.book.closed.fill"))
            imageView.tintColor = UIColor.brown
            imageView.contentMode = .scaleAspectFit
            imageView.alpha = 0.4
            imageView.translatesAutoresizingMaskIntoConstraints = false
            return imageView
        }()

        let emptyStateLabel = ForkLabel.accent(text: "No cookbooks yet")
        let emptyStateSubLabel = ForkLabel.accent(text: "Tap + to open your first cookbook")

        let stack = UIStackView(arrangedSubviews: [emptyStateImage, emptyStateLabel, emptyStateSubLabel])
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        let container = UIView()
        container.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: container.centerYAnchor, constant: 10),
            emptyStateImage.widthAnchor.constraint(equalToConstant: 60),
            emptyStateImage.heightAnchor.constraint(equalToConstant: 60),
        ])

        tableView.backgroundView = container
    }
}
