//
//  MainTabBarController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/6/26.
//

import UIKit

class MainTabBarController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpTabs()
    }
    
    func setUpTabs() {
        let home = CustomNavigationController(rootViewController: HomeController())
        home.tabBarItem = UITabBarItem(
            title: "",
            image: UIImage(systemName: "house.fill"),
            tag: 0
        )

        let cookbooks = CustomNavigationController(rootViewController: HomeController())
        cookbooks.tabBarItem = UITabBarItem(
            title: "",
            image: UIImage(systemName: "books.vertical.fill"),
            tag: 1
        )
        
        let add = CustomNavigationController(rootViewController: HomeController())
        add.tabBarItem = UITabBarItem(
            title: "",
            image: UIImage(systemName: "document.badge.plus.fill"),
            tag: 2
        )

        let user = CustomNavigationController(rootViewController: HomeController())
        user.tabBarItem = UITabBarItem(
            title: "",
            image: UIImage(systemName: "person.fill"),
            tag: 2
        )

        viewControllers = [home, add, cookbooks, user]
    }
}
