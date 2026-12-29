//
//  AccountStore.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 4/2/26.
//
import UIKit

struct AccountDetails  {
    var displayName: String
    var createdCount: Int
    var forkedCount: Int
}

class AccountDetailsStore {
    static let shared = AccountDetailsStore()
    var accountDetails: AccountDetails?
    
    private let key = "cachedUser" // userdefaults key
    
    private(set) var user: User? {
        didSet {
            if let user, let data = try? JSONEncoder().encode(user) {
                UserDefaults.standard.set(data, forKey: key)
            } else {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
    }
    
    private init() {
        if let data = UserDefaults.standard.data(forKey: key) {
            user = try? JSONDecoder().decode(User.self, from: data)
        }
    }

    // returns local copy, only hits server when nothing is stored
    func loadUser(uid: String) async -> (success: Bool, error: String?, user: User?) {
        if let user, user.firebaseId == uid {
            return (true, nil, user)
        }
        print("loadUser: hitting API. stored user:", user as Any)
        let (success, error, fetched) = await usersApi.fetchMe(firebaseId: uid)
        if success, let fetched { user = fetched }
        return (success, error, success ? fetched : nil)
    }

    func initialize(_ displayName: String, _ createdCount: Int, _ forkedCount: Int) {
        accountDetails = AccountDetails(
            displayName: displayName,
            createdCount: createdCount,
            forkedCount: forkedCount
        )
    }
    
    func updateName(_ displayName: String) {
        user?.name = displayName
    }
    
    func refreshCounts(uid: String) async {
        guard user != nil else { return }
        
        if !RecipeStore.shared.hasMore {
            // all recipes are locally stored, return count from here
            let all = RecipeStore.shared.recipes
            user?.createdCount = all.filter { $0.ownerId == uid }.count
            user?.forkedCount = all.filter { $0.ownerId != uid }.count
        } else {
            // more recipes on server, get true count from server
            print("refreshCounts: hitting API. stored user:", user as Any)
            print("RecipeStore.shared.hasMore", RecipeStore.shared.hasMore)
            let (success, _, fresh) = await usersApi.fetchMe(firebaseId: uid)
            if success, let fresh {
                user?.createdCount = fresh.createdCount
                user?.forkedCount = fresh.forkedCount
            }
        }
    }
    
    // on signout
    func clear() { user = nil }
}
