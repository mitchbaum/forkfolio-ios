//
//  Api.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/3/26.
//
import UIKit

class usersApi {
    static func fetchMe(firebaseId: String) async -> (success: Bool, error: String?, user: User?) {
        guard let url = URL(string: "http://localhost:3003/users/me/\(firebaseId)") else { return (false, "Invalid URL", nil)}
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()

            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                return (false, "Server error", nil)
            }
            
            let user = try JSONDecoder.api.decode(User.self, from: data)
            
            return (true, nil, user)
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }
    }
    
    static func updateUser(firebaseId: String, username: String, displayName: String) async -> (success: Bool, error: String?, user: EditedUserRes?) {
        guard let url = URL(string: "http://localhost:3003/users/edit/\(firebaseId)") else { return (false, "Invalid URL", nil) }
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()
            
            // Create JSON body matching your API's expected structure
            let body: [String: Any] = [
                "username": username,
                "displayName": displayName
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else { return (false, "Invalid response from server", nil) }
            
            if httpResponse.statusCode == 200 {
                let user = try JSONDecoder.api.decode(EditedUserRes.self, from: data)
                return (true, nil, user)
            }
            
            // Parse error message from response body
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
            let errorMsg = json?["error"] as? String

            switch httpResponse.statusCode {
            case 409:
                return (false, errorMsg ?? "Username already exists.", nil)
            default:
                return (false, errorMsg ?? "Unknown error occurred", nil)
            }
            
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }
    }
    
    static func createUser(username: String, email: String, password: String, displayName: String) async -> (success: Bool, error: String?, user: [String: Any]?) {
        guard let url = URL(string: "http://localhost:3003/users/new") else { return (false, "Invalid URL", nil) }
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            // Create JSON body matching your API's expected structure
            let body: [String: Any] = [
                "username": username,
                "email": email,
                "password": password,
                "name": displayName
            ]
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else { return (false, "Invalid response from server", nil) }
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else { return (false, "Invalid JSON response", nil) }
            
            // Handle successful response (200)
            if httpResponse.statusCode == 200 { return (true, nil, json) }
            // Handle specific error cases from your API
            switch httpResponse.statusCode {
            case 409:
                // Username already exists
                let errorMsg = json["error"] as? String ?? "Username already exists."
                return (false, errorMsg, nil)
                
            case 400:
                // Firebase user creation failed or database insert failed
                let errorMsg = json["error"] as? String ?? "Failed to create user"
                let details = json["details"] as? String
                let fullError = details != nil ? "\(errorMsg): \(details!)" : errorMsg
                return (false, fullError, nil)
                
            default:
                // Any other error
                let errorMsg = json["error"] as? String ?? "Unknown error occurred"
                return (false, errorMsg, nil)
            }
            
        } catch {
            return (false, "Network error: \(error.localizedDescription)", nil)
        }
    }
    static func deleteMe(firebaseId: String) async -> (success: Bool, error: String?) {
        guard let url = URL(string: "http://localhost:3003/users/delete/me/\(firebaseId)") else { return (false, "Invalid URL")}
        
        do {
            var request = URLRequest(url: url)
            request.httpMethod = "DELETE"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            await request.addAuthToken()

            let (_, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                return (false, "Server error on delete user")
            }
                        
            return (true, nil)
        } catch {
            return (false, "Network error: \(error.localizedDescription)")
        }
    }
}
