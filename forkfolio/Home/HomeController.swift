//
//  HomeController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/4/26.
//

import UIKit

class HomeController: BaseViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "My Recipes"
        navigationItem.largeTitleDisplayMode = .always
        navigationController?.navigationBar.prefersLargeTitles = true
        
    }
    
}
