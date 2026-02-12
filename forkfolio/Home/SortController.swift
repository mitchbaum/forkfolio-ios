//
//  SortController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/11/26.
//

import UIKit

class SortController: UITableViewController {
    
    var selectedSort: RecipeSort
    var onSelect: ((RecipeSort) -> Void)?

    init(selected: RecipeSort) {
       self.selectedSort = selected
       super.init(style: .plain)
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationItem.title = "Sort Recipes"
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(handleCancel))
        view.backgroundColor = UIColor.lightBg
        tableView.separatorColor = UIColor.lightBg
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        RecipeSort.allCases.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let option = RecipeSort.allCases[indexPath.row]
        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        cell.textLabel?.text = option.rawValue
        cell.accessoryType = option == selectedSort ? .checkmark : .none
        cell.tintColor = UIColor.olive
        cell.textLabel?.textColor = UIColor.brown
        cell.backgroundColor = UIColor.lightBg

        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let option = RecipeSort.allCases[indexPath.row]
        onSelect?(option)
        dismiss(animated: true)
    }
    
    @objc func handleCancel() {
        dismiss(animated: true, completion: nil)
    }

}
