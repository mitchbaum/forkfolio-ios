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
    var onUnfork: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with recipe: Recipe) {
        textOverlay.text = recipe.title
        coverImage.loadImage(from: recipe.imageUrl, placeholder: UIImage(named: "logo-simple"))
        
        let destructiveAction: UIAction
        guard let uid = Auth.auth().currentUser?.uid else { return }
        if recipe.ownerId == uid {
            destructiveAction = UIAction(title: "Delete", image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in
                guard let self else { return }
                let alert = UIAlertController(title: "Delete Recipe", message: "Are you sure you want to delete \(recipe.title)? This action cannot be undone.", preferredStyle: .actionSheet)
                alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { _ in
                    self.onDelete?()
                })
                alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
                self.parentViewController?.present(alert, animated: true)
            }
        } else {
            destructiveAction = UIAction(title: "Unfork", image: UIImage(systemName: "bookmark.slash")) { [weak self] _ in
                guard let self else { return }
                let alert = UIAlertController(title: "Unfork Recipe", message: "Are you sure you want to unfork \(recipe.title)?", preferredStyle: .actionSheet)
                alert.addAction(UIAlertAction(title: "Unfork", style: .destructive) { _ in
                    self.onUnfork?()
                })
                alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
                self.parentViewController?.present(alert, animated: true)
            }
        }
        
        let shareAction: UIAction = UIAction(title: "Share Recipe", image: UIImage(systemName: "square.and.arrow.up")) { [weak self] _ in
            guard let self else { return }
            guard let url = URL(string: "\(Constants.UI_URL)/recipe?id=\(recipe.id)") else { return }
            self.parentViewController?.share([url], from: self.menuButton)
        }
        
        
        menuButton.menu = UIMenu(children: [shareAction, destructiveAction])
        menuButton.showsMenuAsPrimaryAction = true
    }
    
    let contentContainer: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 12
        return view
    }()
    let coverImage: UIImageView = {
        let image = UIImage(named: "logo-simple")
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
        let label = PaddingLabel(top: 5, left: 5, bottom: 5, right: 32)
        label.text = "--"
        label.textColor = UIColor.brown
        label.textAlignment = .left
        label.font = UIFont(name: "SourceSansPro-Light", size: 15)!
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    let menuButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 11, weight: .semibold)
        btn.setImage(UIImage(systemName: "ellipsis", withConfiguration: config), for: .normal)
        btn.tintColor = UIColor.brown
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
        
        // Image
        contentContainer.addSubview(coverImage)
        NSLayoutConstraint.activate([
            coverImage.topAnchor.constraint(equalTo: contentContainer.topAnchor),
            coverImage.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
            coverImage.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor),
            
            // 👇 KEY: image takes ~75% of height (adjust as needed)
            coverImage.heightAnchor.constraint(equalTo: contentContainer.heightAnchor, constant: -32)
        ])
        
        let textContainer = UIView()
        textContainer.translatesAutoresizingMaskIntoConstraints = false
        
        // Text container
        contentContainer.addSubview(textContainer)
        NSLayoutConstraint.activate([
            textContainer.topAnchor.constraint(equalTo: coverImage.bottomAnchor),
            textContainer.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
            textContainer.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor),
            textContainer.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor)
        ])
        
        // Menu button inside text area
        textContainer.addSubview(textOverlay)
        NSLayoutConstraint.activate([
            textOverlay.topAnchor.constraint(equalTo: textContainer.topAnchor),
            textOverlay.leadingAnchor.constraint(equalTo: textContainer.leadingAnchor),
            textOverlay.trailingAnchor.constraint(equalTo: textContainer.trailingAnchor),
            textOverlay.bottomAnchor.constraint(equalTo: textContainer.bottomAnchor)
        ])
        
        textContainer.addSubview(menuButton)
        NSLayoutConstraint.activate([
            menuButton.topAnchor.constraint(equalTo: textContainer.topAnchor),
            menuButton.trailingAnchor.constraint(equalTo: textContainer.trailingAnchor, constant: -2),
            menuButton.widthAnchor.constraint(equalToConstant: 32),
            menuButton.heightAnchor.constraint(equalToConstant: 32)
        ])
        textOverlay.trailingAnchor.constraint(lessThanOrEqualTo: menuButton.leadingAnchor).isActive = true
    }
    
//    func setup() {
//        contentView.addSubview(contentContainer)
//        NSLayoutConstraint.activate([
//            contentContainer.topAnchor.constraint(equalTo: contentView.topAnchor),
//            contentContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
//            contentContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
//            contentContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor)
//        ])
//
//        // Stack
//        let stack = UIStackView(arrangedSubviews: [coverImage, textOverlay])
//        stack.axis = .vertical
//        stack.translatesAutoresizingMaskIntoConstraints = false
//
//        contentContainer.addSubview(stack)
//        NSLayoutConstraint.activate([
//            stack.topAnchor.constraint(equalTo: contentContainer.topAnchor),
//            stack.bottomAnchor.constraint(equalTo: contentContainer.bottomAnchor),
//            stack.leadingAnchor.constraint(equalTo: contentContainer.leadingAnchor),
//            stack.trailingAnchor.constraint(equalTo: contentContainer.trailingAnchor)
//        ])
//
//        // 👇 Control image vs text height
//        coverImage.heightAnchor.constraint(equalTo: contentContainer.heightAnchor, multiplier: 0.75).isActive = true
//        
//
//        // Menu button inside text area
//        textOverlay.addSubview(menuButton)
//        NSLayoutConstraint.activate([
//            menuButton.topAnchor.constraint(equalTo: textOverlay.topAnchor),
//            menuButton.trailingAnchor.constraint(equalTo: textOverlay.trailingAnchor),
//            menuButton.widthAnchor.constraint(equalToConstant: 32),
//            menuButton.heightAnchor.constraint(equalToConstant: 32)
//        ])
//    }
    
}
