//
//  RecipeStore.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/26/26.
//
import UIKit

class RecipeStore {
    static let shared = RecipeStore()
    var recipes: [Recipe] = []
    var currentPage = 1
    var hasMore = true
    var isFetching = false
    private init() {}
    
    func fetch(page: Int = 1) async {
        guard !isFetching, hasMore || page == 1 else { return }
        isFetching = true
        let sort = UserDefaults.standard.string(forKey: "recipeSort")
        let (success, _, res) = await recipesApi.fetchRecipes(page: page, sort: sort)
        if success, let res {
            if page == 1 {
                self.recipes = res.data
            } else {
                self.recipes.append(contentsOf: res.data)
            }
            self.hasMore = res.pagination.hasMore
            self.currentPage = page
        }
        isFetching = false
    }
    
    func fetchNextPage() async {
        await fetch(page: currentPage + 1)
    }
    
    func refresh() async {
        recipes = []
        hasMore = true
        currentPage = 1
        isFetching = false
        await fetch(page: 1)
    }
    
    func resetPagination() {
        hasMore = true
        currentPage = 0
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
