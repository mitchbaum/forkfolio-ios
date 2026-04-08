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
        tableView.deselectRow(at: indexPath, animated: true)
        Task {
            var (success, _, cbRecipes): (Bool, String?, [Recipe]?) = (false, "", [])
            if let index = cookbooks.firstIndex(where: { $0.id == cookbook.id}) {
                success = true
                cbRecipes = cookbooks[index].recipes
                if cbRecipes == nil {
                    (success, _, cbRecipes) = await recipesApi.fetchRecipesByCookbook(cookbookId: cookbook.id)
                    CookbookStore.shared.setRecipes(cookbook.id, cbRecipes!)
                }
            }
            await MainActor.run {
                if success, let cbRecipes {
                    recipesController.recipeOverride = cbRecipes
                }
                navigationController?.pushViewController(recipesController, animated: true)
                navigationItem.backBarButtonItem = UIBarButtonItem(title: "My Cookbooks", style: .plain, target: nil, action: nil)
            }
        }
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return isSearching ? filteredCookbooks.count : cookbooks.count
    }
    
    override func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let label = UILabel()
        if cookbooks.count == 0 {
            label.text = "\n\n\n Tap the plus button to create a cookbook!"
        }
        label.textColor = UIColor.brown
        label.textAlignment = .center
        label.numberOfLines = 0
        label.contentMode = .scaleToFill
 
        return label
    }
 
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CookbookCell.reuseID, for: indexPath) as! CookbookCell
        let cookbook = isSearching ? filteredCookbooks[indexPath.item] : cookbooks[indexPath.item]
        cell.title.text = cookbook.title
        let plural = cookbook.recipeCount == 1 ? "Recipe" : "Recipes"
        cell.subtitle.setAccentText("\(cookbook.recipeCount!) \(plural)")
        return cell
    }
    
    override func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let edit = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, completion in
            let cookbook = self!.isSearching ? self!.filteredCookbooks[indexPath.item] : self!.cookbooks[indexPath.item]
            let editCookbookController = EditCookbookController(editingCookbook: cookbook)
            let navController = CustomNavigationController(rootViewController: editCookbookController)
            editCookbookController.onSave = { [weak self] editedCookbook in
                CookbookStore.shared.update(editedCookbook)
                self?.cookbooks = CookbookStore.shared.cookbooks
                self?.filteredCookbooks = self?.filteredCookbooks.map { $0.id == editedCookbook.id ? editedCookbook : $0 } ?? []
                self?.tableView.reloadData()
            }
            self!.present(navController, animated: true, completion: nil)
            completion(true)
        }
        edit.image = UIImage(systemName: "square.and.pencil")
        edit.backgroundColor = UIColor.olive
        return UISwipeActionsConfiguration(actions: [edit])
    }
    
    override func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            guard let self else { completion(false); return }
            let cookbook = self.cookbooks[indexPath.row]
            
            let alert = UIAlertController(title: "Delete Cookbook", message: "Are you sure you want to delete \"\(cookbook.title)\"? This will unassign all recipes added to this cookbook.", preferredStyle: .actionSheet)
            alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
                Task {
                    let (success, error) = await cookbooksApi.deleteCookbook(cookbookId: cookbook.id)
                    await MainActor.run {
                        if success {
                            RecipeStore.shared.removeCookbook(cookbook)
                            CookbookStore.shared.remove(cookbook)
                            self.cookbooks.remove(at: indexPath.row)
                            tableView.deleteRows(at: [indexPath], with: .automatic)
                            completion(true)
                        } else {
                            Utilities.showDialog(on: self, title: "Error", message: error ?? "Failed to delete cookbook")
                            completion(false)
                        }
                    }
                }
            })
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
                completion(false)
            })
            
            if let popover = alert.popoverPresentationController {
                popover.sourceView = tableView.cellForRow(at: indexPath)
            }
            
            self.present(alert, animated: true)
        }
        
        deleteAction.image = UIImage(systemName: "trash")
        deleteAction.backgroundColor = UIColor.systemRed
        
        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
    
 
}
