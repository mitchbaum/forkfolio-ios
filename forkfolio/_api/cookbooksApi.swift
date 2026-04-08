//
//  cookbooksApi.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/23/26.
//

import UIKit

class cookbooksApi {
    static func fetchCookbooks() async -> (success: Bool, error: String?, cookbooks: [Cookbook]?) {
        guard let url = URL(string: "http://localhost:3003/cookbook") else { return (false, "Invalid URL", nil)}
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()

            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                return (false, "Server error", nil)
            }
            
            let cookbooks = try JSONDecoder.api.decode([Cookbook].self, from: data)
            
            return (true, nil, cookbooks)
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }
    }
    static func updateCookbook(cookbookId: Int, ownerId: String, title: String) async -> (success: Bool, error: String?, cookbook: Cookbook?) {
        guard let url = URL(string: "http://localhost:3003/cookbook/edit/\(cookbookId)") else { return (false, "Invalid URL", nil) }
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()
            
            // Create JSON body matching your API's expected structure
            let body: [String: Any] = [
                "ownerId": ownerId,
                "title": title
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else { return (false, "Invalid response from server", nil) }
            
            if httpResponse.statusCode == 200 {
                let cookbook = try JSONDecoder.api.decode(Cookbook.self, from: data)
                return (true, nil, cookbook)
            }
            
            // Parse error message from response body
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let errorMsg = json?["error"] as? String

            switch httpResponse.statusCode {
                case 400:
                    return (false, errorMsg ?? "No fields provided to edit.", nil)
                case 403:
                    return (false, errorMsg ?? "Not authorized to edit this cookbook.", nil)
                case 404:
                    return (false, errorMsg ?? "Cookbook not found.", nil)
                default:
                    return (false, errorMsg ?? "Unknown error occurred", nil)
            }
            
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }
    }
    static func createCookbook(ownerId: String, title: String) async -> (success: Bool, error: String?, cookbook: Cookbook?) {
        guard let url = URL(string: "http://localhost:3003/cookbook/new") else { return (false, "Invalid URL", nil) }
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()
            
            // Create JSON body matching your API's expected structure
            let body: [String: Any] = [
                "ownerId": ownerId,
                "title": title,
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else { return (false, "Invalid response from server", nil) }
            
            if httpResponse.statusCode == 200 {
                let cookbook = try JSONDecoder.api.decode(Cookbook.self, from: data)
                return (true, nil, cookbook)
            }
            
            // Parse error message from response body
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let errorMsg = json?["error"] as? String

            switch httpResponse.statusCode {
                case 400:
                    return (false, errorMsg ?? "Error creating cookbook.", nil)
                default:
                    return (false, errorMsg ?? "Unknown error occurred", nil)
            }
            
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }
    }
    static func deleteCookbook(cookbookId: Int) async -> (success: Bool, error: String?) {
        guard let url = URL(string: "http://localhost:3003/cookbook/delete/\(cookbookId)") else { return (false, "Invalid URL")}
        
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
