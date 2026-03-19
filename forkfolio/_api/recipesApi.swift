//
//  recipesApi.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/19/26.
//

import UIKit

class recipesApi {
    static func createRecipe(ownerId: String, title: String, imageUrl: String?, ingredients: [String]?, steps: [String]?, notes: String?, isPrivate: Bool, recipeUrl: String?, cookbooks: [Int]?) async -> (success: Bool, error: String?, recipe: Recipe?) {
        guard let url = URL(string: "http://localhost:3003/recipe/new") else { return (false, "Invalid URL", nil) }
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()
            
            // Create JSON body matching your API's expected structure
            let body: [String: Any] = [
                "ownerId": ownerId,
                "title": title,
                "imageUrl": imageUrl as Any, // as Any defaults to null
                "ingredients": ingredients as Any,
                "steps": steps as Any,
                "notes": notes as Any,
                "isPrivate": isPrivate,
                "sourceUrl": recipeUrl as Any,
                "cookbooks": cookbooks as Any
                
            ]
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
}
