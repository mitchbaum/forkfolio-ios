//
//  RecipeCreateController+UITableView.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/12/26.
//
import UIKit


extension RecipeCreateController: UITableViewDataSource, UITableViewDelegate {
 
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        tableView === stepsTableView ? steps.count : ingredients.count

    }
 
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView === stepsTableView {
            let cell = tableView.dequeueReusableCell(withIdentifier: CreateStepsCell.reuseID, for: indexPath) as! CreateStepsCell
            cell.textField.text = steps[indexPath.row]
            cell.textField.tag = indexPath.row
            cell.showsReorderControl = true
            cell.textField.addTarget(self, action: #selector(stepsTextChanged(_:)), for: .editingChanged)
            cell.onDelete = { [weak self] in
                guard let self, self.steps.count > 1 else { return }
                self.steps.remove(at: indexPath.row)
                tableView.deleteRows(at: [indexPath], with: .automatic)
                // Reload remaining cells to fix step numbers
                tableView.reloadData()
                self.updateTableHeight()
            }
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: CreateIngredientCell.reuseID, for: indexPath) as! CreateIngredientCell
            cell.textField.text = ingredients[indexPath.row]
            cell.textField.tag = indexPath.row
            cell.showsReorderControl = true
            cell.textField.addTarget(self, action: #selector(ingredientTextChanged(_:)), for: .editingChanged)
            cell.onDelete = { [weak self] in
                guard let self, self.ingredients.count > 1 else { return }
                self.ingredients.remove(at: indexPath.row)
                tableView.deleteRows(at: [indexPath], with: .automatic)
                self.updateTableHeight()
            }
            return cell
            
        }
    }
    
    func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    func tableView(_ tableView: UITableView, moveRowAt sourceIndexPath: IndexPath, to destinationIndexPath: IndexPath) {
        tableView === stepsTableView ? steps.swapAt(sourceIndexPath.row, destinationIndexPath.row) : ingredients.swapAt(sourceIndexPath.row, destinationIndexPath.row)
    }
    
    // removes editing icon to left of cell when reordering
    func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .none
    }
    
    // removes indent to left of cell when reordering
    func tableView(_ tableView: UITableView, shouldIndentWhileEditingRowAt indexPath: IndexPath) -> Bool {
        return false
    }

 
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 44 }
 
    @objc private func ingredientTextChanged(_ textField: UITextField) {
        ingredients[textField.tag] = textField.text ?? ""
    }
    
    @objc private func stepsTextChanged(_ textField: UITextField) {
        steps[textField.tag] = textField.text ?? ""
    }
}
 
