//
//  AccountStore.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 4/2/26.
//
struct AccountDetails  {
    var displayName: String
    var createdCount: Int
    var forkedCount: Int
}

class AccountDetailsStore {
    static let shared = AccountDetailsStore()
    var accountDetails: AccountDetails?
    private init() {}
    
    enum RecipeType {
        case forked
        case starred
    }
    
    func fetchAccount(_ firebaseId: String) async -> (Bool, String?, User?) {
        let (success, error, user) = await usersApi.fetchMe(firebaseId: firebaseId)
        if success {
            self.initialize(user?.name ?? "--", user?.createdCount ?? 0, user?.forkedCount ?? 0)
        }
        return (success, error, user)
    }
    
    func initialize(_ displayName: String, _ createdCount: Int, _ forkedCount: Int) {
        accountDetails = AccountDetails(
            displayName: displayName,
            createdCount: createdCount,
            forkedCount: forkedCount
        )
    }
    
    func updateName(_ displayName: String) {
        guard var deets = accountDetails else { return }
        deets.displayName = displayName
        accountDetails = deets
    }
    
    func add(_ type: RecipeType) {
        guard var deets = accountDetails else { return }
        switch type {
            case .forked:
                deets.createdCount += 1
            case .starred:
                deets.forkedCount += 1
        }
        accountDetails = deets
    }
    
    
    func remove(_ type: RecipeType) {
        guard var deets = accountDetails else { return }
        switch type {
            case .forked:
                deets.createdCount -= 1
            case .starred:
            deets.forkedCount -= 1
        }
        accountDetails = deets
    }
}
