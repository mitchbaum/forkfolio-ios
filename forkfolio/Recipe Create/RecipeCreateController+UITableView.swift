//
//  RecipeCreateController+UITableView.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/12/26.
//
import UIKit

extension RecipeCreateController: UITableViewDataSource, UITableViewDelegate, UITextFieldDelegate {
 
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        tableView === stepsTableView ? steps.count : ingredients.count
    }
 
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView === stepsTableView {
            let cell = tableView.dequeueReusableCell(withIdentifier: CreateStepsCell.reuseID, for: indexPath) as! CreateStepsCell
            if editingRecipe != nil || recipeUrl != nil {
                cell.textField.textColor = UIColor.brown
            }
            cell.textField.delegate = self
            addUndoToolbar(to: cell.textField)
            cell.textField.text = steps[indexPath.row]
            cell.textField.tag = indexPath.row
            if cell.textField.text.hasPrefix("SEC:") {
                cell.textField.font = UIFont.systemFont(ofSize: 16, weight: .bold)
                cell.textField.text = String(cell.textField.text.dropFirst(4)).trimmingCharacters(in: .whitespaces) // hide prefix visually
                cell.textField.accessibilityHint = "section"
            } else {
                cell.textField.font = UIFont.systemFont(ofSize: 16, weight: .regular)
                cell.textField.text = cell.textField.text
                cell.textField.accessibilityHint = nil
            }
            cell.textField.accessibilityIdentifier = "steps"
            cell.showsReorderControl = true
            cell.onTextChanged = { [weak self] text in
                self?.steps[indexPath.row] = text
            }
            cell.onHeightChanged = { [weak self] in
                UIView.performWithoutAnimation {
                    tableView.beginUpdates()
                    tableView.endUpdates()
                    self?.updateTableHeight()
                }
            }
            cell.onDelete = { [weak self, weak cell] in
                guard let self, let cell = cell else { return }
                guard let currentIndexPath = tableView.indexPath(for: cell) else { return }
                guard self.steps.count > 1 else { return }
                saveUndoState()
                self.steps.remove(at: currentIndexPath.row)
                tableView.deleteRows(at: [currentIndexPath], with: .fade)
                self.updateTableHeight()
            }
            cell.configure(index: indexPath.row)
            return cell
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: CreateIngredientCell.reuseID, for: indexPath) as! CreateIngredientCell
            if editingRecipe != nil || recipeUrl != nil {
                cell.textField.textColor = UIColor.brown
            }
            addUndoToolbar(to: cell.textField)
            cell.textField.delegate = self
            cell.textField.text = ingredients[indexPath.row]
            cell.textField.tag = indexPath.row
            if cell.textField.text.hasPrefix("SEC:") {
                cell.textField.font = UIFont.systemFont(ofSize: 16, weight: .bold)
                cell.textField.text = String(cell.textField.text.dropFirst(4)).trimmingCharacters(in: .whitespaces) // hide prefix visually
                cell.textField.accessibilityHint = "section"
            } else {
                cell.textField.font = UIFont.systemFont(ofSize: 16, weight: .regular)
                cell.textField.text = cell.textField.text
                cell.textField.accessibilityHint = nil
            }
            cell.textField.accessibilityIdentifier = "ingredients"
            cell.showsReorderControl = true
            cell.onTextChanged = { [weak self] text in
                self?.ingredients[indexPath.row] = text
            }
            cell.onHeightChanged = { [weak self] in
                UIView.performWithoutAnimation {
                    tableView.beginUpdates()
                    tableView.endUpdates()
                    self?.updateTableHeight()
                }
            }
            cell.onDelete = { [weak self, weak cell] in
                guard let self, let cell = cell else { return }
                guard let currentIndexPath = tableView.indexPath(for: cell) else { return }
                guard self.ingredients.count > 1 else { return }
                saveUndoState()
                self.ingredients.remove(at: currentIndexPath.row)
                tableView.deleteRows(at: [currentIndexPath], with: .fade)
                self.updateTableHeight()
            }
            cell.configure(index: indexPath.row)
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
 
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 44
    }
}
 
