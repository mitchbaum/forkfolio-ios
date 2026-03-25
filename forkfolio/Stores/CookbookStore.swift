//
//  CookbookStore.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/24/26.
//

class CookbookStore {
    static let shared = CookbookStore()
    var cookbooks: [Cookbook] = []
    private init() {}
    
    func fetch() async {
        let (success, _, res) = await cookbooksApi.fetchCookbooks()
        print(res)
        if success, let res {
            self.cookbooks = res
        }
    }
    
    func add(_ cookbook: Cookbook) {
        cookbooks.append(cookbook)
    }
    
    func update(_ cookbook: Cookbook) {
        if let index = cookbooks.firstIndex(where: { $0.id == cookbook.id}) {
            cookbooks[index] = cookbook
        }
    }
    
    func remove(_ cookbook: Cookbook) {
        cookbooks.removeAll { $0.id == cookbook.id }
    }
}
