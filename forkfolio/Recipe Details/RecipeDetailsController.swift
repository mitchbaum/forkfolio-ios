//
//  RecipeDetailsController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/6/26.
//

import UIKit

class RecipeDetailsController: UIViewController {

    let recipe: HomeRecipe

    private var ingredientsTableHeightConstraint: NSLayoutConstraint!
    private var stepsTableHeightConstraint: NSLayoutConstraint!

    
    init(recipe: HomeRecipe) {
        self.recipe = recipe
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.lightBg
        navigationItem.title = recipe.title
        let editButton = UIBarButtonItem(image: UIImage(systemName: "square.and.pencil"), style: .plain, target: self, action: #selector(editTapped))
        editButton.tintColor = UIColor.olive
        navigationItem.rightBarButtonItem = editButton
        
        setupUI()
        configure(with: recipe)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        stepsTableView.layoutIfNeeded()
        stepsTableHeightConstraint.constant = stepsTableView.contentSize.height

        ingredientsTableView.layoutIfNeeded()
        ingredientsTableHeightConstraint.constant = ingredientsTableView.contentSize.height
    }
    
    func configure(with recipe: HomeRecipe) {

        forkedDate.setAccentText(recipe.createdAt.formatted(date: .long, time: .omitted))
        notesTextView.text = recipe.notes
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
    
    @objc func editTapped() {
        print("going to edit controller")
    }
    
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
    
    let forkedByLabel = ForkLabel.accent(text: "Fake Person", icon: "logo-simple", isSystemIcon: false)
    let forkedDate = ForkLabel.accent(text: "--", icon: "clock")
    let cookbookLabel = ForkLabel.accent(text: "Cookbook Not Assigned", icon: "books.vertical.fill")
    let authorLabel = ForkLabel.accent(text: "Author Big", icon: "pencil.tip.crop.circle")
    let cookbookButton = ForkButton.fill(title: nil, imageName: "books.vertical.fill")
    let linkButton = ForkButton.fill(title: nil, imageName: "cursorarrow.rays")
    let shareButton = ForkButton.fill(title: nil, imageName: "square.and.arrow.up.fill")
    
    let ingredientsLabel = ForkLabel.makeBig(text: "Ingredients")
    lazy var ingredientsTableView: UITableView = {
        let tv = UITableView()
        tv.register(DetailsIngredientCell.self, forCellReuseIdentifier: DetailsIngredientCell.reuseID)
        tv.dataSource = self
        tv.delegate = self
        tv.separatorStyle = .singleLine
        tv.separatorColor = UIColor.olive
        tv.backgroundColor = UIColor.blue
        tv.isScrollEnabled = false
        tv.layer.cornerRadius = 11
        tv.layer.borderWidth = 1
        tv.layer.borderColor = UIColor.olive.cgColor
        tv.clipsToBounds = true
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    let stepsLabel = ForkLabel.makeBig(text: "Steps")
    lazy var stepsTableView: UITableView = {
        let tv = UITableView()
        tv.register(DetailsStepCell.self, forCellReuseIdentifier: DetailsStepCell.reuseID)
        tv.dataSource = self
        tv.delegate = self
        tv.backgroundColor = UIColor.red
        tv.separatorStyle = .singleLine
        tv.separatorColor = UIColor.olive
        tv.isScrollEnabled = false
        tv.layer.cornerRadius = 11
        tv.layer.borderWidth = 1
        tv.layer.borderColor = UIColor.olive.cgColor
        tv.clipsToBounds = true
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    let notesLabel = ForkLabel.makeBig(text: "Notes")
    let notesTextView: UITextView = {
        let textView = UITextView()
        textView.isUserInteractionEnabled = false
        textView.text = "--"
        textView.textColor = UIColor.brown
        textView.backgroundColor = UIColor.lightBg
        textView.tintColor = UIColor.olive
        textView.font = UIFont.systemFont(ofSize: 15)
        textView.layer.borderWidth = 1;
        textView.layer.borderColor = UIColor.olive.cgColor
        textView.textContainerInset = UIEdgeInsets(top: 8, left: 5, bottom: 8, right: 5)
        textView.layer.cornerRadius = 11;
        textView.isScrollEnabled = false
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()
    
    func setupUI() {
        let scrollView = KeyboardAwareScrollView()
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        let contentView = scrollView.contentView
        
        // Photo + details stack
        let photoStack = UIStackView(arrangedSubviews: [coverImage, buildRightStack()])
        photoStack.axis = .horizontal
        photoStack.spacing = 12
        photoStack.alignment = .fill
        photoStack.translatesAutoresizingMaskIntoConstraints = false
        
        contentView.addSubview(photoStack)
        contentView.addSubview(ingredientsLabel)
        contentView.addSubview(ingredientsTableView)
        contentView.addSubview(stepsLabel)
        contentView.addSubview(stepsTableView)
        contentView.addSubview(notesLabel)
        contentView.addSubview(notesTextView)
        
        ingredientsTableHeightConstraint = ingredientsTableView.heightAnchor.constraint(equalToConstant: 44)
        stepsTableHeightConstraint = stepsTableView.heightAnchor.constraint(equalToConstant: 44)
        NSLayoutConstraint.activate([
            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
 
            // Photo + title row
            photoStack.topAnchor.constraint(equalTo: contentView.topAnchor),
            photoStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            photoStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            photoStack.heightAnchor.constraint(equalToConstant: 120),
 
            coverImage.widthAnchor.constraint(equalToConstant: 120),
            
            ingredientsLabel.topAnchor.constraint(equalTo: photoStack.bottomAnchor, constant: 16),
            ingredientsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
 
            ingredientsTableView.topAnchor.constraint(equalTo: ingredientsLabel.bottomAnchor, constant: 8),
            ingredientsTableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            ingredientsTableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            ingredientsTableHeightConstraint,

            stepsLabel.topAnchor.constraint(equalTo: ingredientsTableView.bottomAnchor, constant: 16),
            stepsLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
 
            stepsTableView.topAnchor.constraint(equalTo: stepsLabel.bottomAnchor, constant: 8),
            stepsTableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stepsTableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stepsTableHeightConstraint,
            
            notesLabel.topAnchor.constraint(equalTo: stepsTableView.bottomAnchor, constant: 16),
            notesLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            notesTextView.topAnchor.constraint(equalTo: notesLabel.bottomAnchor, constant: 8),
            notesTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            notesTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            notesTextView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)

        ])
    }
    
    func buildRightStack() -> UIView {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        
        let topStack = UIStackView(arrangedSubviews: [forkedByLabel, forkedDate, cookbookLabel, authorLabel])
        topStack.axis = .vertical
        topStack.spacing = 5
        topStack.alignment = .fill
        topStack.distribution = .fill
        topStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(topStack)
        
        let bottomStack = UIStackView(arrangedSubviews: [cookbookButton, linkButton, shareButton])
        bottomStack.axis = .horizontal
        bottomStack.spacing = 10
        bottomStack.alignment = .fill
        bottomStack.distribution = .fillEqually
        bottomStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bottomStack)
        forkedByLabel.heightAnchor.constraint(equalToConstant: 17).isActive = true
        cookbookLabel.heightAnchor.constraint(equalToConstant: 17).isActive = true
        forkedDate.heightAnchor.constraint(equalToConstant: 17).isActive = true
        authorLabel.heightAnchor.constraint(equalToConstant: 17).isActive = true
        
        NSLayoutConstraint.activate([
            topStack.topAnchor.constraint(equalTo: view.topAnchor),
            topStack.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topStack.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            bottomStack.topAnchor.constraint(equalTo: topStack.bottomAnchor, constant: 5),
            bottomStack.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomStack.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomStack.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        return view
    }

        
}

