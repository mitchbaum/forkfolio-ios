//
//  RecipeDetailsController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/6/26.
//

import UIKit

class RecipeDetailsController: UIViewController {

    private let recipe: HomeRecipe

    init(recipe: HomeRecipe) {
        self.recipe = recipe
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        navigationItem.title = recipe.title
    }
}

