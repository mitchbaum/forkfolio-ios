//
//  CookbookCache.swift
//  forkfolio
//
//  Created by Mitch on 12/18/26.
//

import UIKit

actor CookbookCache {
    static let shared = CookbookCache()

    private let fileURL: URL

    init() {
        let dir = FileManager.default
            .urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("cookbooks.json")
    }

    func load() -> [Cookbook]? {
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode([Cookbook].self, from: data)
    }

    func save(_ cookbooks: [Cookbook]) {
        guard let data = try? JSONEncoder().encode(cookbooks) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    func clear() {
        try? FileManager.default.removeItem(at: fileURL)
    }
}
