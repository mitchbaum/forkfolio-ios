//
//  FirebaseOps.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/4/26.
//

import FirebaseAuth
import UIKit
import FirebaseStorage

class FirebaseOps {
    
    static func deleteRecipeImage(recipeId: Int) async -> (fbSuccess: Bool, fbError: String?) {
        do {
            let storage = Storage.storage()
            let storageRef = storage.reference()
            let imageRef = storageRef.child("recipes/\(recipeId).jpg")
            
            try await imageRef.delete()
            
            return (true, nil)
        } catch {
            return (false, "Failed to delete image: \(error.localizedDescription)")
        }
    }
    
    
    static func uploadRecipeImage(on viewController: UIViewController, imageData: Data, recipeId: String) async -> (fbSuccess: Bool, fbError: String?, fbRes: String?) {
        guard !imageData.isEmpty else { return (false, "Image data is empty", nil) }
        
        do {
            let storage = Storage.storage()
            let storageRef = storage.reference()
            let imageRef = storageRef.child("recipes/\(recipeId).jpg")
            
            let metadata = StorageMetadata()
            metadata.contentType = "image/jpeg"
            
            let _ = try await imageRef.putDataAsync(imageData, metadata: metadata)
            let downloadURL = try await imageRef.downloadURL()
            
            return (true, nil, downloadURL.absoluteString)
        } catch {
            return (false, "Failed to upload image: \(error.localizedDescription)", nil)
        }
    }
    
    static func transitionToHome(on viewController: UIViewController) {
        Task {
            await MainActor.run {
                guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                      let window = windowScene.windows.first else { return }

                let mainTabBarController = MainTabBarController()

                UIView.transition(with: window,
                                  duration: 0.3,
                                  options: .transitionCrossDissolve,
                                  animations: {
                    window.rootViewController = mainTabBarController
                })
                
                // Access the HomeController at tab index 0
                if let navController = mainTabBarController.viewControllers?.first as? UINavigationController,
                   let homeController = navController.viewControllers.first as? HomeController {
                    homeController.fetchRecipesAndCookbooks()
                }
                
            }
        }
    }
    
    
    static func signInAsync(on viewController: UIViewController, email: String, password: String) async {
        let loadingAlert = await MainActor.run { Utilities.showLoadingDialog(on: viewController, message: "Signing In...") }
        do {
            let _ = try await Auth.auth().signIn(withEmail: email, password: password)
            await MainActor.run {
                loadingAlert.dismiss(animated: true) {
                    FirebaseOps.transitionToHome(on: viewController)
                }
            }
        } catch {
            await MainActor.run {
                loadingAlert.dismiss(animated: true) {
                    Utilities.showDialog(on: viewController, title: "Unable to Sign In", message: error.localizedDescription)
                }
            }
        }
    }
    
    static func resetPassword(on viewController: UIViewController, email: String) async {
        let loadingAlert = await MainActor.run { Utilities.showLoadingDialog(on: viewController, message: "Sending Email...") }
        do {
            let _ = try await Auth.auth().sendPasswordReset(withEmail: email)
            await MainActor.run {
                loadingAlert.dismiss(animated: true) {
                    Utilities.showDialog(on: viewController, title: "Email Sent", message: "An email with password reset instructions has been sent to \(email)")
                }
            }
        } catch {
            await MainActor.run {
                loadingAlert.dismiss(animated: true) {
                    Utilities.showDialog(on: viewController, title: "Email Failed to Send", message: error.localizedDescription)
                }
            }
        }

    }
    
}
