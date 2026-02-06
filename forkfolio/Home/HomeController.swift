//
//  HomeController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/4/26.
//

import UIKit
import FirebaseAuth

class HomeController: BaseViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "My Recipes"
        navigationItem.largeTitleDisplayMode = .always
        navigationController?.navigationBar.prefersLargeTitles = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        checkIfSignedIn()
    }
    
    func checkIfSignedIn() {
        guard Auth.auth().currentUser == nil else { return } // user signed in
        let signInController = SignInController()
        signInController.modalPresentationStyle = .fullScreen
        present(signInController, animated: true, completion: nil)
    }
    
    
}
