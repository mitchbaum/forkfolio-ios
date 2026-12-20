//
//  recipesApi.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/19/26.
//

import UIKit
struct PaginatedResponse<T: Decodable>: Decodable {
    let data: [T]
    let pagination: Pagination
}

struct Pagination: Decodable {
    let page: Int
    let limit: Int
    let total: Int
    let hasMore: Bool
}
class recipesApi {
    static func fetchUpdates(recipeIds: [Int], since: Date) async -> (success: Bool, error: String?, recipes: [Recipe]) {
        guard !recipeIds.isEmpty else { return (true, nil, []) }
        guard let url = URL(string: "\(Constants.API_URL)/recipe/updates") else { return (false, "Invalid URL", []) }
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()

            let body: [String: Any] = [
                "ids": recipeIds,
                "since": ISO8601DateFormatter().string(from: since)
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
                return (false, json?["error"] as? String ?? "Server error", [])
            }

            let recipes = try JSONDecoder.api.decode([Recipe].self, from: data)
            return (true, nil, recipes)
        } catch {
            return (false, "Network error: \(error.localizedDescription)", [])
        }
    }
    static func fetchRecipe(recipeId: Int, userId: String) async -> (success: Bool, error: String?, recipe: Recipe?) {
        guard let url = URL(string: "\(Constants.API_URL)/recipe/\(recipeId)?firebaseId=\(userId)") else { return (false, "Invalid URL", nil)}
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                return (false, "Server error", nil)
            }
            
            let recipe = try JSONDecoder.api.decode(Recipe.self, from: data)
            
            return (true, nil, recipe)
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }
    }
    static func searchRecipes(query: String) async -> [Recipe] {
        guard let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
        let url = URL(string: "\(Constants.API_URL)/recipe/search?q=\(encoded)") else { return [] }
        
        var request = URLRequest(url: url)
        await request.addAuthToken()
        
        do {
                let (data, _) = try await URLSession.shared.data(for: request)
                let recipes = try JSONDecoder.api.decode([Recipe].self, from: data)
                return recipes
            } catch is CancellationError {
                print("cancellation error")
                return []
            } catch {
                print("Search error:", error.localizedDescription)
                return []
            }
    }
    static func fetchRecipes(page: Int = 1, limit: Int = 8, sort: String? = nil) async -> (success: Bool, error: String?, res: PaginatedResponse<Recipe>?) {
        var urlString = "\(Constants.API_URL)/recipe?page=\(page)&limit=\(limit)"
        if let sort { urlString += "&sort=\(sort)" }
        guard let url = URL(string: urlString) else { return (false, "Invalid URL", nil) }
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()

            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                return (false, "Server error", nil)
            }
            
            let recipes = try JSONDecoder.api.decode(PaginatedResponse<Recipe>.self, from: data)
            
            return (true, nil, recipes)
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }
    }
    static func fetchRecipesByCookbook(cookbookId: Int) async -> (success: Bool, error: String?, recipes: [Recipe]?) {
        guard let url = URL(string: "\(Constants.API_URL)/cookbook/\(cookbookId)/recipes") else { return (false, "Invalid URL", nil)}
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()

            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                return (false, "Server error", nil)
            }
            
            let recipes = try JSONDecoder.api.decode([Recipe].self, from: data)
            
            return (true, nil, recipes)
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }
    }
    static func updateImageUrl(recipeId: Int, imageUrl: String?) async -> (success: Bool, error: String?) {
        guard let url = URL(string: "\(Constants.API_URL)/recipe/edit/\(recipeId)/imageUrl") else { return (false, "Invalid URL") }
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()
            
            // Create JSON body matching your API's expected structure
            let body: [String: Any] = [
                "imageUrl": imageUrl ?? NSNull(),
            ]
            
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else { return (false, "Invalid response from server") }
            
            if httpResponse.statusCode == 200 {
                return (true, nil)
            }
            
            // Parse error message from response body
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let errorMsg = json?["error"] as? String

            switch httpResponse.statusCode {
                case 403:
                    return (false, errorMsg ?? "Not authorized to edit this recipe.")
                case 404:
                    return (false, errorMsg ?? "Recipe not found.")
                default:
                    return (false, errorMsg ?? "Unknown error occurred")
            }
            
        } catch {
            return (false, "Network error: \(error.localizedDescription)")
        }
    }
    
    static func setRecipeCookbooks(recipeId: Int, userId: String, cookbooks: [Int]?) async -> (success: Bool, error: String?, recipe: Recipe?) {
        guard let url = URL(string: "\(Constants.API_URL)/recipe/edit/\(recipeId)/cookbooks") else { return (false, "Invalid URL", nil) }
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()
            
            // Create JSON body matching your API's expected structure
            var body: [String: Any] = [:]
            
            // optional props here. Will be included if defined
            if !cookbooks!.isEmpty { body["cookbooks"] = cookbooks }
            
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else { return (false, "Invalid response from server", nil) }
            
            if httpResponse.statusCode == 200 {
                let recipe = try JSONDecoder.api.decode(Recipe.self, from: data)
                return (true, nil, recipe)
            }
            
            // Parse error message from response body
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let errorMsg = json?["error"] as? String

            switch httpResponse.statusCode {
                case 404:
                    return (false, errorMsg ?? "Recipe not found.", nil)
                case 500:
                    return (false, errorMsg ?? "Could not assign cookbooks.", nil)
                default:
                    return (false, errorMsg ?? "Unknown error occurred", nil)
            }
            
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }
    }
    static func updateRecipe(recipeId: Int, title: String, imageUrl: String?, ingredients: [String]?, steps: [String]?, notes: String?, isPrivate: Bool, recipeUrl: String?, cookbooks: [Int]?) async -> (success: Bool, error: String?, recipe: Recipe?) {
        guard let url = URL(string: "\(Constants.API_URL)/recipe/edit/\(recipeId)") else { return (false, "Invalid URL", nil) }
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()
            
            // Create JSON body matching your API's expected structure
            var body: [String: Any] = [
                "title": title,
                "imageUrl": imageUrl as Any, // as Any drops the value if null
                "isPrivate": isPrivate,
            ]
            
            // optional props here. Will be included if defined
            if let notes = notes, !notes.isEmpty { body["notes"] = notes }
            if let imageUrl = imageUrl { body["imageUrl"] = imageUrl }
            if let sourceUrl = recipeUrl { body["sourceUrl"] = sourceUrl }
            if !ingredients!.isEmpty { body["ingredients"] = ingredients }
            if !steps!.isEmpty { body["steps"] = steps }
            if !cookbooks!.isEmpty { body["cookbooks"] = cookbooks }
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else { return (false, "Invalid response from server", nil) }
            
            if httpResponse.statusCode == 200 {
                let recipe = try JSONDecoder.api.decode(Recipe.self, from: data)
                return (true, nil, recipe)
            }
            
            // Parse error message from response body
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let errorMsg = json?["error"] as? String

            switch httpResponse.statusCode {
                case 403:
                    return (false, errorMsg ?? "Not authorized to edit this recipe.", nil)
                case 404:
                    return (false, errorMsg ?? "Recipe not found.", nil)
                default:
                    return (false, errorMsg ?? "Unknown error occurred", nil)
            }
            
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }
    }
    static func generateRecipe(recipeUrl: String) async -> (success: Bool, error: String?, genRecipe: GenRecipe?) {
        guard let url = URL(string: "\(Constants.API_URL)/recipe/gen") else { return (false, "Invalid URL", nil) }
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()
            
            // Create JSON body matching your API's expected structure
            let body: [String: Any] = [
                "url": recipeUrl,
            ]

            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else { return (false, "Invalid response from server", nil) }
            
            if httpResponse.statusCode == 200 {
                let genRecipe = try JSONDecoder.api.decode(GenRecipe.self, from: data)
                return (true, nil, genRecipe)
            }
            
            // Parse error message from response body
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let errorMsg = json?["error"] as? String

            switch httpResponse.statusCode {
                case 400:
                    return (false, errorMsg ?? "Error generating recipe.", nil)
                case 500:
                    return (false, errorMsg ?? "Server error. Could not generate recipe. Please try again later.", nil)
                default:
                    return (false, errorMsg ?? "Unknown error occurred", nil)
            }
            
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }

    }
    static func createRecipe(ownerId: String, title: String, imageUrl: String?, ingredients: [String], steps: [String], notes: String?, isPrivate: Bool, recipeUrl: String?, cookbooks: [Int]?) async -> (success: Bool, error: String?, recipe: Recipe?) {
        guard let url = URL(string: "\(Constants.API_URL)/recipe/new") else { return (false, "Invalid URL", nil) }
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()
            
            // Create JSON body matching your API's expected structure
            var body: [String: Any] = [
                "ownerId": ownerId,
                "title": title,
                "ingredients": ingredients,
                "steps": steps,
                "isPrivate": isPrivate
            ]
            // optional props here. Will be included if defined
            if let notes = notes, !notes.isEmpty { body["notes"] = notes }
            if let imageUrl = imageUrl { body["imageUrl"] = imageUrl }
            if let sourceUrl = recipeUrl { body["sourceUrl"] = sourceUrl }
            if !cookbooks!.isEmpty { body["cookbooks"] = cookbooks }
            
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else { return (false, "Invalid response from server", nil) }
            
            if httpResponse.statusCode == 200 {
                let recipe = try JSONDecoder.api.decode(Recipe.self, from: data)
                return (true, nil, recipe)
            }
            
            // Parse error message from response body
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let errorMsg = json?["error"] as? String

            switch httpResponse.statusCode {
                case 400:
                    return (false, errorMsg ?? "Error creating recipe.", nil)
                case 500:
                    return (false, errorMsg ?? "Recipe created. Could not assign to cookbooks.", nil)
                default:
                    return (false, errorMsg ?? "Unknown error occurred", nil)
            }
            
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }
    }
    static func deleteRecipe(recipeId: Int) async -> (success: Bool, error: String?) {
        guard let url = URL(string: "\(Constants.API_URL)/recipe/delete/\(recipeId)") else { return (false, "Invalid URL")}
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "DELETE"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()

            let (_, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                return (false, "Server error")
            }
            
            return (true, nil)
        } catch {
            return (false, "Network error: \(error.localizedDescription)")
        }
    }
}
