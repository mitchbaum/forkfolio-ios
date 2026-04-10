//
//  AccountStore.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 4/2/26.
//
struct AccountDetails  {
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
    
    func initialize(_ createdCount: Int, _ forkedCount: Int) {
        accountDetails = AccountDetails(
            createdCount: createdCount,
            forkedCount: forkedCount
        )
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
