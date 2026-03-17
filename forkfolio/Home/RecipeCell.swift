//
//  RecipeCell.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/6/26.
//

import UIKit

class RecipeCell: UICollectionViewCell {
    static let reuseID = "RecipeCell"
        
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with recipe: HomeRecipe) {
        textOverlay.text = recipe.title
        
        guard let urlString = recipe.imageUrl, let url = URL(string: urlString) else { return }
        
        // Fetch image asynchronously
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                self.coverImage.image = image
                self.coverImage.contentMode = .scaleAspectFill

            }
        }.resume()
    }
    
    let contentContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 12
        return view
    }()
    let coverImage: UIImageView = {
        let symbolConfig = UIImage.SymbolConfiguration(pointSize: 10, weight: .light)
        let image = UIImage(systemName: "book.pages", withConfiguration: symbolConfig)?.withRenderingMode(.alwaysTemplate)
        let imageView = UIImageView(image: image)
        imageView.tintColor = UIColor.olive
        imageView.clipsToBounds = true
        imageView.contentMode = .scaleAspectFit
        imageView.layer.cornerRadius = 12
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    let textOverlay: UILabel = {
        let label = PaddingLabel(top: 5, left: 10, bottom: 5, right: 10)
        label.text = "--"
        label.textColor = UIColor.brown
        label.textAlignment = .center
        label.font = UIFont(name: "SourceSansPro-Light", size: 16)!
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        label.backgroundColor = UIColor(red: 253/255, green: 247/255, blue: 234/255, alpha: 0.90)
        return label
    }()
    
    func setup() {

        contentView.addSubview(contentContainer)
        NSLayoutConstraint.activate([
            contentContainer.topAnchor.constraint(equalTo: contentView.topAnchor),
            contentContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            contentContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            contentContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
        ])
        
        contentContainer.addSubview(coverImage)
        NSLayoutConstraint.activate([
            coverImage.topAnchor.constraint(equalTo: contentContainer.topAnchor),
            coverImage.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor),
            coverImage.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
            coverImage.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor)
        ])
        
        contentContainer.addSubview(textOverlay)
        NSLayoutConstraint.activate([
            textOverlay.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor),
            textOverlay.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
            textOverlay.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor)
        ])
    }
    
}
