//
//  RecipeCell.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/6/26.
//

import UIKit
import FirebaseAuth
extension UIView {
    var parentViewController: UIViewController? {
        var responder: UIResponder? = self
        while let r = responder {
            if let vc = r as? UIViewController { return vc }
            responder = r.next
        }
        return nil
    }
}
class RecipeCell: UICollectionViewCell {
    static let reuseID = "RecipeCell"
    var onDelete: (() -> Void)?
    var onUnstar: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with recipe: Recipe) {
        textOverlay.text = recipe.title
        coverImage.contentMode = .scaleAspectFill
        coverImage.loadImage(from: recipe.imageUrl, placeholder: UIImage(systemName: "book.pages"))
        
        let action: UIAction
        guard let uid = Auth.auth().currentUser?.uid else { return }
        if recipe.ownerId == uid {
            action = UIAction(title: "Delete", image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in
                guard let self else { return }
                let alert = UIAlertController(title: "Delete Recipe", message: "Are you sure you want to delete this recipe? This action cannot be undone.", preferredStyle: .actionSheet)
                alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
                    self.onDelete?()
                })
                alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
                self.parentViewController?.present(alert, animated: true)
            }
        } else {
            action = UIAction(title: "Unstar", image: UIImage(systemName: "star.slash")) { [weak self] _ in
                self?.onUnstar?()
            }
        }
        
        menuButton.menu = UIMenu(children: [action])
        menuButton.showsMenuAsPrimaryAction = true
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
        imageView.alpha = 0.90
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    let textOverlay: UILabel = {
        let label = PaddingLabel(top: 5, left: 10, bottom: 5, right: 10)
        label.text = "--"
        label.textColor = UIColor.brown
        label.textAlignment = .left
        label.font = UIFont(name: "SourceSansPro-Light", size: 15)!
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        label.backgroundColor = UIColor(red: 253/255, green: 247/255, blue: 234/255, alpha: 0.90)
        return label
    }()
    
    let menuButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
        btn.setImage(UIImage(systemName: "ellipsis", withConfiguration: config), for: .normal)
        btn.tintColor = UIColor.brown
        btn.backgroundColor = UIColor(red: 253/255, green: 247/255, blue: 234/255, alpha: 0.90)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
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
        contentContainer.addSubview(menuButton)

        NSLayoutConstraint.activate([
            textOverlay.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor),
            textOverlay.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
            textOverlay.trailingAnchor.constraint(equalTo: menuButton.leadingAnchor),

            menuButton.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor),
            menuButton.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor),
            menuButton.widthAnchor.constraint(equalToConstant: 32),
            menuButton.heightAnchor.constraint(equalTo: textOverlay.heightAnchor)
        ])
    }
    
}
