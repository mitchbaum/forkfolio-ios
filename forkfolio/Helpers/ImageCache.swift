//
//  ImageCache.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/18/26.
//

import UIKit

extension UIImageView {
    // checks the cache first, fetching if needed, and storing the result for next time
    func loadImage(from urlString: String?, placeholder: UIImage? = nil) {
        // applies only to placeholder image
        image = placeholder
        contentMode = .scaleAspectFit
        transform = CGAffineTransform(scaleX: 0.80, y: 0.80)
        guard let urlString, let url = URL(string: urlString) else { return }

        // Return cached image immediately if available
        if let cached = ImageCache.shared.get(urlString) {
            image = cached
            contentMode = .scaleAspectFill
            transform = .identity
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data, let image = UIImage(data: data) else { return }
            ImageCache.shared.set(image, for: urlString)
            DispatchQueue.main.async {
                self?.image = image
                self?.contentMode = .scaleAspectFill
                self?.transform = .identity
            }
        }.resume()
    }
}

final class ImageCache {
    static let shared = ImageCache()
    private let cache = NSCache<NSString, UIImage>()
    private init() {}

    func get(_ url: String) -> UIImage? {
        cache.object(forKey: url as NSString)
    }

    func set(_ image: UIImage, for url: String) {
        cache.object(forKey: url as NSString)
        cache.setObject(image, forKey: url as NSString)
    }
}
