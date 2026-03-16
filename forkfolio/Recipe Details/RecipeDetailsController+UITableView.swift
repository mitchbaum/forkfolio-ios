//
//  RecipeDetailsController+UITableView.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/16/26.
//

import UIKit


extension RecipeDetailsController: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        tableView === stepsTableView ? recipe.steps.count : recipe.ingredients.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView === stepsTableView {
            let cell = tableView.dequeueReusableCell(withIdentifier: DetailsStepCell.reuseID, for: indexPath) as! DetailsStepCell
            cell.configure(index: indexPath.row + 1, step: recipe.steps[indexPath.row])
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: DetailsIngredientCell.reuseID, for: indexPath) as! DetailsIngredientCell
            cell.configure(ingredient: recipe.ingredients[indexPath.row])
            return cell
            
        }
    }
        
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    
}
