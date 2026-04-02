//
//  AccountStore.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 4/2/26.
//
struct AccountDetails  {
    var forkedCount: Int
    var starredCount: Int
}

class AccountDetailsStore {
    static let shared = AccountDetailsStore()
    var accountDetails: AccountDetails?
    private init() {}
    
    enum RecipeType {
        case forked
        case starred
    }
    
    func initialize(_ forkedCount: Int, _ starredCount: Int) {
        accountDetails = AccountDetails(
            forkedCount: forkedCount,
            starredCount: starredCount
        )
    }
    
    func add(_ type: RecipeType) {
        guard var deets = accountDetails else { return }
        switch type {
            case .forked:
                deets.forkedCount += 1
            case .starred:
                deets.starredCount += 1
        }
        accountDetails = deets
    }
    
    
    func remove(_ type: RecipeType) {
        guard var deets = accountDetails else { return }
        switch type {
            case .forked:
                deets.forkedCount -= 1
            case .starred:
            deets.starredCount -= 1
        }
        accountDetails = deets
    }
}
