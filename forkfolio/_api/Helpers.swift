//
//  Helpers.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/18/26.
//
import UIKit
import FirebaseAuth

extension URLRequest {
    mutating func addAuthToken() async {
        if let token = try? await Auth.auth().currentUser?.getIDToken() {
            setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
    }
}
