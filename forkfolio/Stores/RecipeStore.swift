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
        defer { isFetching = false }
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
            await RecipeCache.shared.saveFeedPage(
                res.data,
                pageNumber: page,
                hasMore: res.pagination.hasMore,
                sort: sort
            )
        }
    }
    
    func fetchNextPage() async {
        await fetch(page: currentPage + 1)
    }
    
    func initFetch() async {
        isFetching = false
        
        let sort = UserDefaults.standard.string(forKey: "recipeSort")
        if let cached = await RecipeCache.shared.getFeed(sort: sort) {
            recipes = cached.recipes
            currentPage = cached.currentPage
            hasMore = cached.hasMore      // true if the server still has more pages
        } else {
            recipes = []
            hasMore = true
            currentPage = 1
            await fetch(page: 1)
        }
    }
    
    func resetPagination() {
        print("resetting pagination")
        hasMore = true
        currentPage = 0
    }
    
    func add(_ recipe: Recipe) async {
        recipes.append(recipe)
        await RecipeCache.shared.addToFeed(recipe)
    }
    
    func update(_ recipe: Recipe) async {
        if let index = recipes.firstIndex(where: { $0.id == recipe.id}) {
            recipes[index] = recipe
        }
        await RecipeCache.shared.set(recipe)
    }
    
    func remove(_ recipe: Recipe) async {
        recipes.removeAll { $0.id == recipe.id }
        await RecipeCache.shared.removeFromFeed(recipe.id)
    }
    
    func removeCookbook(_ cookbook: Cookbook) async {
        for i in recipes.indices {
            recipes[i].cookbooks.removeAll { $0.id == cookbook.id}
        }
        await RecipeCache.shared.removeCookbook(cookbook)
    }
}
