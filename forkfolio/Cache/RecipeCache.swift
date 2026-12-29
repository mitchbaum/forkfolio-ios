//
//  RecipeCache.swift
//  forkfolio
//
//  Created by Mitch on 12/18/26.
//
import UIKit

// saves the state of the last fetch so the UI knows if theres more recipes to fetch
struct FeedState: Codable {
    var ids: [Int] = []
    var currentPage = 0
    var hasMore = true
    var sort: String?
}

actor RecipeCache { // actor type protects it's state from data race conditions. So that only one piece of code can touch its properties at a time (a regular class can have tow threads mutating recipes simultaneously which can corrupt or crash)
    static let shared = RecipeCache()
    
    private var feed = FeedState()
    private let feedURL: URL

    private var recipes: [Int: Recipe] = [:]
    private let fileURL: URL

    init() {
        let dir = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]

        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

        // Optional: keep it out of iCloud/iTunes backups since it's re-fetchable
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        var mutableDir = dir
        try? mutableDir.setResourceValues(values)

        fileURL = dir.appendingPathComponent("recipes.json")
        feedURL = dir.appendingPathComponent("feed.json")

        if let data = try? Data(contentsOf: fileURL),
           let saved = try? JSONDecoder().decode([Int: Recipe].self, from: data) {
            recipes = saved
        }
        if let data = try? Data(contentsOf: feedURL),
           let saved = try? JSONDecoder().decode(FeedState.self, from: data) {
            feed = saved
        }
    }
    
    func getAll() -> [Recipe] {
        Array(recipes.values)
    }

    func get(_ id: Int) -> Recipe? { recipes[id] }
    
    func setAll(_ newRecipes: [Recipe]) {
        for recipe in newRecipes {
            recipes[recipe.id] = recipe
        }
        save()
    }

    func set(_ recipe: Recipe) {
        recipes[recipe.id] = recipe
        save()
    }
    
    func addToFeed(_ recipe: Recipe) {
        recipes[recipe.id] = recipe
        feed.ids.removeAll { $0 == recipe.id }   // avoid duplicates
        feed.ids.insert(recipe.id, at: 0)
        save()
        saveFeed()
    }

    func removeFromFeed(_ id: Int) {
        recipes[id] = nil
        feed.ids.removeAll { $0 == id }
        save()
        saveFeed()
    }
    
    func removeCookbook(_ cookbook: Cookbook) {
        var changed = false

        for id in recipes.keys {
            guard let before = recipes[id]?.cookbooks.count else { continue }
            recipes[id]?.cookbooks.removeAll { $0.id == cookbook.id }
            if recipes[id]?.cookbooks.count != before { changed = true }
        }

        if changed { save() }
    }

    func clear() {
        recipes = [:]
        try? FileManager.default.removeItem(at: fileURL)
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(recipes) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
    
    // Returns the cached feed, or nil if there is none or it was saved under a different sort
    func getFeed(sort: String?) -> (recipes: [Recipe], currentPage: Int, hasMore: Bool)? {
        guard feed.currentPage > 0, feed.sort == sort else { return nil }
        let list = feed.ids.compactMap { recipes[$0] }  // skips recipes deleted since
        return (list, feed.currentPage, feed.hasMore)
    }
    
    // Stores a fetched page and the pagination state in one write
    func saveFeedPage(_ page: [Recipe], pageNumber: Int, hasMore: Bool, sort: String?) {
        for recipe in page {
            recipes[recipe.id] = recipe
        }

        let newIds = page.map(\.id)
        if pageNumber == 1 {
            feed.ids = newIds
        } else {
            let existing = Set(feed.ids)
            feed.ids += newIds.filter { !existing.contains($0) }
        }
        feed.currentPage = pageNumber
        feed.hasMore = hasMore
        feed.sort = sort

        save()
        saveFeed()
    }
    
    private func saveFeed() {
        if let data = try? JSONEncoder().encode(feed) {
            try? data.write(to: feedURL, options: .atomic)
        }
    }
}
