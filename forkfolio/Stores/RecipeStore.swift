//
//  RecipeStore.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/26/26.
//

class RecipeStore {
    static let shared = RecipeStore()
    var recipes: [Recipe] = []
    private init() {}
    
    func fetch() async {
        let (success, _, res) = await recipesApi.fetchRecipes()
        if success, let res {
            self.recipes = res
        }
    }
    
    func add(_ recipe: Recipe) {
        recipes.append(recipe)
    }
    
    func update(_ recipe: Recipe) {
        if let index = recipes.firstIndex(where: { $0.id == recipe.id}) {
            recipes[index] = recipe
        }
    }
    
    func remove(_ recipe: Recipe) {
        recipes.removeAll { $0.id == recipe.id }
    }
    
    func removeCookbook(_ cookbook: Cookbook) {
        for i in recipes.indices {
            recipes[i].cookbooks.removeAll { $0.id == cookbook.id}
        }
    }
}
