//
//  SceneDelegate.swift
//  f
//
//  Created by Mitch Baumgartner on 2/1/26.
//

import UIKit
import FirebaseAuth

// Define the notification name
extension Notification.Name {
    static let initFetchRecipesAndCookbooks = Notification.Name("initFetchRecipesAndCookbooks")
}
class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?


    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        if let windowScene = scene as? UIWindowScene {
            let window = UIWindow(windowScene: windowScene)
            
            let mainTabBarController = MainTabBarController()
            window.rootViewController = mainTabBarController
            self.window = window
            window.overrideUserInterfaceStyle = .light
            window.makeKeyAndVisible()
            UIApplication.shared.isIdleTimerDisabled = UserDefaults.standard.bool(forKey: "cookModeOn")
            
            Task {
                await MainActor.run {
                    // Notify home controller to reload after recipes fetch completes
                    NotificationCenter.default.post(name: .initFetchRecipesAndCookbooks, object: nil)
                }
            }
        }
    }
    
    // custom url scheme
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url,
              let components = URLComponents(url: url, resolvingAgainstBaseURL: true),
              let recipeIdString = components.queryItems?.first(where: { $0.name == "id" })?.value,
              let recipeId = Int(recipeIdString)
        else { return }

        navigateToRecipe(recipeId: recipeId)
    }
    
    // universal links
    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        guard userActivity.activityType == NSUserActivityTypeBrowsingWeb,
              let url = userActivity.webpageURL,
              let components = URLComponents(url: url, resolvingAgainstBaseURL: true),
              let recipeIdString = components.queryItems?.first(where: { $0.name == "id" })?.value,
              let recipeId = Int(recipeIdString)
        else { return }
        
        navigateToRecipe(recipeId: recipeId)
    }
    
    func navigateToRecipe(recipeId: Int) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let tabBarController = windowScene.windows.first?.rootViewController as? UITabBarController,
              let navController = tabBarController.viewControllers?.first as? UINavigationController
        else { return }

        tabBarController.selectedIndex = 0

        Task {
            let recipe: Recipe
            if let index = RecipeStore.shared.recipes.firstIndex(where: { $0.id == recipeId }) {
                recipe = RecipeStore.shared.recipes[index]
            } else {
                guard let uid = Auth.auth().currentUser?.uid else { return } // user signed in
                let (success, _, res) = await recipesApi.fetchRecipe(recipeId: recipeId, userId: uid)
                guard success else { return }
                recipe = res!
            }
            
            await MainActor.run {
                let detailVC = RecipeDetailsController(recipe: recipe)
                navController.popToRootViewController(animated: false)
                navController.pushViewController(detailVC, animated: true)
            }
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
        // This occurs shortly after the scene enters the background, or when its session is discarded.
        // Release any resources associated with this scene that can be re-created the next time the scene connects.
        // The scene may re-connect later, as its session was not necessarily discarded (see `application:didDiscardSceneSessions` instead).
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Called when the scene has moved from an inactive state to an active state.
        // Use this method to restart any tasks that were paused (or not yet started) when the scene was inactive.
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // This may occur due to temporary interruptions (ex. an incoming phone call).
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
        // Use this method to undo the changes made on entering the background.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Use this method to save data, release shared resources, and store enough scene-specific state information
        // to restore the scene back to its current state.
    }


}

