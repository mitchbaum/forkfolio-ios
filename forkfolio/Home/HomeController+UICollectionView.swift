//
//  HomeController+UICollectionView.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/6/26.
//

import UIKit

extension HomeController: UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UICollectionViewDelegate {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return isSearching ? filteredRecipes.count : recipes.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: RecipeCell.reuseID, for: indexPath) as! RecipeCell
        let recipe = isSearching ? filteredRecipes[indexPath.item] : recipes[indexPath.item]
        cell.configure(with: recipe)
        cell.onDelete = { [weak self] in
            guard let self else { return }
            Task {
                let (success, error) = await recipesApi.deleteRecipe(recipeId: recipe.id)
                await MainActor.run {
                    if success {
                        Task {
                            await FirebaseOps.deleteRecipeImage(recipeId: recipe.id)
                        }
                        RecipeStore.shared.remove(recipe)
                        AccountDetailsStore.shared.remove(.create)
                        CookbookStore.shared.recipeDeletedOrUnfork(recipe)
                        self.recipes.removeAll { $0.id == recipe.id }
                        
                        if self.isSearching {
                            self.filteredRecipes.removeAll { $0.id == recipe.id }
                        }
                        collectionView.deleteItems(at: [indexPath])
                        self.updateEmptyState()
                        Utilities.clearLastRecipe(id: recipe.id)
                        Utilities.updateLastRecipeButton(for: self, target: self, action: #selector(self.lastTapped))
                    } else {
                        Utilities.showDialog(on: self, title: "Error", message: error ?? "Failed to delete recipe")
                    }
                }
            }
        }
        cell.onUnfork = { [weak self] in
            guard let self else { return }
            Task {
                let (success, error) = await forkedApi.removeFork(recipeId: recipe.id)
                if let errorMessage = error {
                    Utilities.showDialog(on: self, title: "Failed to Unfork Recipe", message: errorMessage)
                    return
                }
                if success {
                    RecipeStore.shared.remove(recipe)
                    AccountDetailsStore.shared.remove(.fork)
                    CookbookStore.shared.recipeDeletedOrUnfork(recipe)
                    self.recipes.removeAll { $0.id == recipe.id }
                    
                    if self.isSearching {
                        self.filteredRecipes.removeAll { $0.id == recipe.id }
                    }
                    collectionView.deleteItems(at: [indexPath]) // this line is the problem
                    self.updateEmptyState()
                    Utilities.clearLastRecipe(id: recipe.id)
                    Utilities.updateLastRecipeButton(for: self, target: self, action: #selector(self.lastTapped))
                }
            }
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {

        let spacing: CGFloat = 6
        let totalSpacing = spacing * 3   // left + middle + right
        let width = (collectionView.bounds.width - totalSpacing) / 2

        return CGSize(width: width, height: width + 32)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let recipe = isSearching ? filteredRecipes[indexPath.item] : recipes[indexPath.item]
        let detailVC = RecipeDetailsController(recipe: recipe)
        navigationController?.pushViewController(detailVC, animated: true)
        UserDefaults.standard.set(recipe.id, forKey: "lastRecipeId")
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForFooterInSection section: Int) -> UIView? {
        let recipeCount = isSearching ? filteredRecipes.count : recipes.count
        guard recipeCount == 0 else { return nil }
        
        let notFoundLabel = ForkLabel.accent(text: "\n\n\n No recipes found.")
        return notFoundLabel
    }
    

 
}
