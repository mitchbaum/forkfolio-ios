//
//  CookbooksController+UITableView.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/15/26.
//

import UIKit

extension CookbooksController {
 
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cookbook = isSearching ? filteredCookbooks[indexPath.item] : cookbooks[indexPath.item]
        let recipesController = HomeController()
        recipesController.controllerTitle = cookbook.title
        navigationController?.pushViewController(recipesController, animated: true)
        navigationItem.backBarButtonItem = UIBarButtonItem(title: "My Cookbooks", style: .plain, target: nil, action: nil)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return isSearching ? filteredCookbooks.count : cookbooks.count
    }
    
    override func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let label = UILabel()
        if cookbooks.count == 0 {
            label.text = "\n\n\n Tap the plus button to create a cookbook!"
        }
        label.textColor = UIColor.gray
        label.textAlignment = .center
        label.numberOfLines = 0
        label.contentMode = .scaleToFill
 
        return label
    }
 
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CookbookCell.reuseID, for: indexPath) as! CookbookCell
        let cookbook = isSearching ? filteredCookbooks[indexPath.item] : cookbooks[indexPath.item]
        cell.title.text = cookbook.title
        return cell
    }
    
    override func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let edit = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, completion in
            let cookbook = self!.isSearching ? self!.filteredCookbooks[indexPath.item] : self!.cookbooks[indexPath.item]
            print("Opening cookbook: \(cookbook.title ?? "")")
            let editCookbookController = EditCookbookController(editingCookbook: cookbook)
            let navController = CustomNavigationController(rootViewController: editCookbookController)
            if let sheet = navController.sheetPresentationController {
                sheet.detents = [.custom{ context in return 300 }, .large()] // Set to medium (half height) and large (full screen)
                sheet.prefersGrabberVisible = true   // Show grabber at the top of the modal
                sheet.preferredCornerRadius = 16     // Optional: add corner radius
            }
            self!.present(navController, animated: true, completion: nil)
            completion(true)
        }
        edit.backgroundColor = UIColor.olive
        return UISwipeActionsConfiguration(actions: [edit])
    }
 
}
