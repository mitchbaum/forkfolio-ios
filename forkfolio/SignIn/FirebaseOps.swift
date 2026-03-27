//
//  FirebaseOps.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/4/26.
//

import FirebaseAuth
import UIKit

class FirebaseOps {
    static func transitionToHome(on viewController: UIViewController) {
        Task {
            await RecipeStore.shared.fetch()
            await CookbookStore.shared.fetch()
            await MainActor.run {
                let mainTabBarController = MainTabBarController()
                let navigationController = UINavigationController(rootViewController: mainTabBarController)
                navigationController.modalPresentationStyle = .fullScreen
                viewController.present(navigationController, animated: true, completion: nil)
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
