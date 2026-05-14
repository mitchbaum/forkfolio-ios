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
            let step = recipe.steps[indexPath.row]
            // count how many SEC: headers appear before this row
            let sectionCount = recipe.steps[0..<indexPath.row].filter { $0.hasPrefix("SEC:") }.count
            let stepNumber = indexPath.row - sectionCount + 1
            cell.configure(index: stepNumber, step: step)
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: DetailsIngredientCell.reuseID, for: indexPath) as! DetailsIngredientCell
            let ingredient = recipe.ingredients[indexPath.row]
            cell.configure(ingredient: ingredient)
            return cell
            
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 500
    }
    
    
}
