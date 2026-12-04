//
//  AppDelegate.swift
//  f
//
//  Created by Mitch Baumgartner on 2/1/26.
//

import UIKit
import FirebaseCore
class CustomNavigationController: UINavigationController {
    override var preferredStatusBarStyle: UIStatusBarStyle {
        // white color
        return .darkContent
    }
}

func setupNavigationBarAppearance() {
    let appearance = UINavigationBarAppearance()
    if #unavailable(iOS 26.0) {
        appearance.configureWithOpaqueBackground() // removes translucency
        appearance.backgroundColor = UIColor.lightBg
    }
    appearance.shadowColor = .clear
    
    if let largeFont = UIFont(name: "Gloock-Regular", size: 32) {
        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor.brown,
            .font: largeFont
        ]
    }
    
    if let smallFont = UIFont(name: "Gloock-Regular", size: 20) {
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.brown,
            .font: smallFont
        ]
    }

    let navBar = UINavigationBar.appearance()
    navBar.standardAppearance = appearance
    navBar.scrollEdgeAppearance = appearance
    navBar.compactAppearance = appearance // optional, for small nav bars
    navBar.tintColor = UIColor.olive // back button color

    let tabAppearance = UITabBarAppearance()
    tabAppearance.configureWithOpaqueBackground()
    tabAppearance.shadowColor = .clear
    tabAppearance.backgroundColor = UIColor.lightBg // your tab bar color
    tabAppearance.stackedLayoutAppearance.normal.iconColor = UIColor.brown
    tabAppearance.stackedLayoutAppearance.selected.iconColor = UIColor.olive
    tabAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.brown]
    tabAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor.olive]

    let tabBar = UITabBar.appearance()
    tabBar.standardAppearance = tabAppearance
    if #available(iOS 15.0, *) {
        tabBar.scrollEdgeAppearance = tabAppearance
    }
    tabBar.tintColor = UIColor.olive // selected icon / text color
    
}


@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        setupNavigationBarAppearance()
        UIView.appearance(whenContainedInInstancesOf: [UIAlertController.self]).tintColor = UIColor.olive
        FirebaseApp.configure()
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }


}

