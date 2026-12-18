//
//  CookbookStore.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/24/26.
//

class CookbookStore {
    static let shared = CookbookStore()
    var cookbooks: [Cookbook] = [] {
        didSet { persist() } // fires on every mutation
    }
    private init() {}
    
    private func persist() {
        let snapshot = cookbooks
        Task { await CookbookCache.shared.save(snapshot) }
    }
    
    func load() async {
        if let cached = await CookbookCache.shared.load() {
            cookbooks = cached
        } else {
            await fetch()
        }
    }
    
    func fetch() async {
        let (success, _, res) = await cookbooksApi.fetchCookbooks()
        if success, let res {
            self.cookbooks = res
        }
    }
    
    func add(_ cookbook: Cookbook) {
        cookbooks.append(cookbook)
    }
    
    func update(_ cookbook: Cookbook) {
        if let index = cookbooks.firstIndex(where: { $0.id == cookbook.id}) {
            var updated = cookbook
            updated.recipes = cookbooks[index].recipes
            cookbooks[index] = updated
        }
    }
    
    func setRecipes(_ cookbookId: Int, _ recipes: [Recipe]) {
        print("cookbook setRecipes cookbookId:", cookbookId, "recipes count: ", recipes.count)
        if let index = cookbooks.firstIndex(where: { $0.id == cookbookId}) {
            cookbooks[index].recipes = recipes
        }
    }
    
    func updateRecipes(_ recipe: Recipe) {
        // Add or update recipe in assigned cookbooks
        for aCb in recipe.cookbooks {
            if let cbIndex = cookbooks.firstIndex(where: { $0.id == aCb.id }) {
                if let recipeIndex = cookbooks[cbIndex].recipes?.firstIndex(where: { $0.id == recipe.id }) {
                    // Recipe exists in cookbook — update it
                    cookbooks[cbIndex].recipes?[recipeIndex] = recipe
                } else {
                    // Recipe not in cookbook yet — add it
                    cookbooks[cbIndex].recipes?.append(recipe)
                }
            }
        }

        // Remove recipe from unassigned cookbooks
        for uCb in recipe.unassignedCookbooks ?? [] {
            if let cbIndex = cookbooks.firstIndex(where: { $0.id == uCb.id }) {
                cookbooks[cbIndex].recipes?.removeAll { $0.id == recipe.id }
            }
        }
        
    }
    
    func recipeDeletedOrUnfork(_ recipe: Recipe) {
        for cb in recipe.cookbooks {
            if let cbIndex = cookbooks.firstIndex(where: { $0.id == cb.id }) {
                cookbooks[cbIndex].recipes?.removeAll { $0.id == recipe.id }
                cookbooks[cbIndex].recipeCount! -= 1
            }
        }
    }
    
    func remove(_ cookbook: Cookbook) {
        cookbooks.removeAll { $0.id == cookbook.id }
    }
}
