//
//  CreateController+Undo.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 5/6/26.
//
import UIKit

extension RecipeCreateController {
    func saveUndoState() {
        let state: [String: Any] = [
            "selectedImage": selectedImage ?? NSNull(),
            "imageUrl": imageUrl ?? "",
            "userChosenImage": userChosenImage,
            "title": titleTextField.text ?? "",
            "notes": notesTextView.text ?? "",
            "ingredients": ingredients,
            "steps": steps
        ]
        undoStack.append(state)
    }
    
    func restoreUndoState(_ state: [String: Any]) {
        imageUrl = state["imageUrl"] as? String
        userChosenImage = state["userChosenImage"] as? Bool ?? false
        titleTextField.text = state["title"] as? String
        notesTextView.text = state["notes"] as? String
        ingredients = state["ingredients"] as? [String] ?? []
        steps = state["steps"] as? [String] ?? []
        // reload table views etc
        ingredientsTableView.reloadData()
        stepsTableView.reloadData()
        if imageUrl == nil {
            selectedImage = state["selectedImage"] as? UIImage
        } else {
            loadImage(with: imageUrl)
        }
    }
    
    @objc func undoTapped() {
        view.endEditing(true)
        guard let last = undoStack.popLast() else { return }
        restoreUndoState(last)
        ingredientsTableView.reloadData()
        stepsTableView.reloadData()
        updateTableHeights()
    }
    
    func updateTableHeights() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.ingredientsTableHeightConstraint.constant = self.ingredientsTableView.contentSize.height
            self.stepsTableHeightConstraint.constant = self.stepsTableView.contentSize.height
            UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut) {
                self.view.layoutIfNeeded()
            }
        }
    }
}
