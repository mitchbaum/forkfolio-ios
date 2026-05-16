//
//  forkedApi.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 5/16/26.
//

import UIKit

class forkedApi {
    static func isForked(recipeId: Int) async -> Bool {
        guard let url = URL(string: "\(Constants.API_URL)/fork/exists/\(recipeId)") else { return false}
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                return false
            }
                        
            return (try? JSONDecoder().decode(Bool.self, from: data)) ?? false
        } catch {
            print("isForked api error:", error.localizedDescription)
            return false
        }
    }
    
    static func createForked(recipeId: Int) async -> (success: Bool, error: String?) {
        guard let url = URL(string: "\(Constants.API_URL)/fork/new/\(recipeId)") else { return (false, "Invalid URL")}
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                return (false, "Server error")
            }
            if httpResponse.statusCode == 200 {
                return (true, nil)
            }
            
            // Parse error message from response body
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let errorMsg = json?["error"] as? String
            
            switch httpResponse.statusCode {
                case 400:
                    return (false, errorMsg ?? "Could not fork recipe.")
                default:
                    return (false, errorMsg ?? "Unknown error occurred")
            }
        } catch {
            return (false, "Network error: \(error.localizedDescription)")
        }
    }
    
    static func removeFork(recipeId: Int) async -> (success: Bool, error: String?) {
        guard let url = URL(string: "\(Constants.API_URL)/fork/delete/\(recipeId)") else { return (false, "Invalid URL")}
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "DELETE"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                return (false, "Server error")
            }
            if httpResponse.statusCode == 200 {
                return (true, nil)
            }
            
            // Parse error message from response body
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let errorMsg = json?["error"] as? String
            
            switch httpResponse.statusCode {
                case 403:
                    return (false, errorMsg ?? "Unauthorized.")
                case 404:
                    return (false, errorMsg ?? "Recipe not found in forked list.")
                default:
                    return (false, errorMsg ?? "Unknown error occurred")
            }
        } catch {
            return (false, "Network error: \(error.localizedDescription)")
        }
    }

    
}
