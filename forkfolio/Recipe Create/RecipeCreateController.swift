//
//  RecipeCreateController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/12/26.
//

import UIKit

class RecipeCreateController: BaseFormViewController {

    var ingredients: [String] = [""]
    var steps: [String] = [""]

    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "Create Recipe"
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .done, target: self, action: #selector(saveTapped))
        ingredientsTableView.setEditing(true, animated: false)
        stepsTableView.setEditing(true, animated: false)
        notesTextView.delegate = self
        setupUI()
    }
    
    @objc private func saveTapped() {
        guard let title = titleTextField.text, !title.isEmpty else {
            return Utilities.showDialog(on: self, title: "Save Failed", message: "Recipe title cannot be blank")
        }
        let filledIngredients = ingredients.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        guard !filledIngredients.isEmpty else {
            return Utilities.showDialog(on: self, title: "Save Failed", message: "Please add at least one ingredient.")
            
        }
        // TODO: persist recipe
        print("Saving recipe: \(title), ingredients: \(filledIngredients)")
    }
    
    @objc private func addIngredient() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        ingredients.append("")
        let newIndex = IndexPath(row: ingredients.count - 1, section: 0)
        ingredientsTableView.insertRows(at: [newIndex], with: .automatic)
        updateTableHeight()
 
        // Focus the new cell's text field
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            if let cell = self.ingredientsTableView.cellForRow(at: newIndex) as? CreateIngredientCell {
                cell.textField.becomeFirstResponder()
            }
        }
    }
    
    @objc private func addStep() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        steps.append("")
        let newIndex = IndexPath(row: steps.count - 1, section: 0)
        stepsTableView.insertRows(at: [newIndex], with: .automatic)
        updateTableHeight()
 
        // Focus the new cell's text field
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            if let cell = self.stepsTableView.cellForRow(at: newIndex) as? CreateStepsCell {
                cell.textField.becomeFirstResponder()
            }
        }
    }

    let photoButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = UIColor.gray
        btn.layer.cornerRadius = 11
        btn.clipsToBounds = true
 
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: "camera.fill")
        config.imagePlacement = .top
        config.imagePadding = 8
        config.title = "Add Photo"
        config.baseForegroundColor = UIColor.brown
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
            var a = attrs
            a.font = UIFont.systemFont(ofSize: 12, weight: .medium)
            return a
        }
        btn.configuration = config
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
 
    let selectedPhotoView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 11
        iv.isHidden = true
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
     
    let titleTextField = ForkTextField.make(placeholder: "Title")
    let importButton = ForkButton.fill(title: "Import Recipe", imageName: "square.and.arrow.down")

          
    let ingredientsLabel: UILabel = {
        let lbl = UILabel()
        lbl.text = "Ingredients"
        lbl.font = .systemFont(ofSize: 18, weight: .semibold)
        lbl.textColor = UIColor.brown
        lbl.translatesAutoresizingMaskIntoConstraints = false
        return lbl
    }()
     
    lazy var addIngredientButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = UIColor.olive
        config.image = UIImage(systemName: "plus")
        config.cornerStyle = .medium
        let btn = UIButton(configuration: config)
        btn.addTarget(self, action: #selector(addIngredient), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
     
    lazy var ingredientsTableView: UITableView = {
        let tv = UITableView()
        tv.register(CreateIngredientCell.self, forCellReuseIdentifier: CreateIngredientCell.reuseID)
        tv.dataSource = self
        tv.delegate = self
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
    
    
    let stepsLabel = ForkLabel.make(text: "Steps")
     
    lazy var addStepButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = UIColor.olive
        config.image = UIImage(systemName: "plus")
        config.cornerStyle = .medium
        let btn = UIButton(configuration: config)
        btn.addTarget(self, action: #selector(addStep), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    lazy var stepsTableView: UITableView = {
        let tv = UITableView()
        tv.register(CreateStepsCell.self, forCellReuseIdentifier: CreateStepsCell.reuseID)
        tv.dataSource = self
        tv.delegate = self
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
    
    let notesLabel = ForkLabel.make(text: "Notes")

    let notesTextView: UITextView = {
        let textView = UITextView()
        textView.text = "e.g. Really good with warm bread."
        textView.textColor = UIColor.olive
        textView.backgroundColor = UIColor.lightBg
        textView.tintColor = UIColor.olive
        textView.font = UIFont.systemFont(ofSize: 17)
        textView.layer.borderWidth = 1;
        textView.layer.borderColor = UIColor.olive.cgColor
        textView.textContainerInset = UIEdgeInsets(top: 8, left: 5, bottom: 8, right: 5)
        textView.layer.cornerRadius = 11;
        textView.isScrollEnabled = true
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()
 
    private let contentView: UIView = {
        let v = UIView()
        v.translatesAutoresizingMaskIntoConstraints = false
        return v
    }()
 
    private var ingredientsTableHeightConstraint: NSLayoutConstraint!
    private var stepsTableHeightConstraint: NSLayoutConstraint!

    func setupUI() {
        let scrollView = KeyboardAwareScrollView()
        scrollView.parentVC = self
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
 
        // Photo + title stack
        let photoStack = UIStackView(arrangedSubviews: [photoButton, buildRightStack()])
        photoStack.axis = .horizontal
        photoStack.spacing = 12
        photoStack.alignment = .fill
        photoStack.translatesAutoresizingMaskIntoConstraints = false
 
        // Ingredients header row
        let ingredientsHeader = UIStackView(arrangedSubviews: [addIngredientButton, ingredientsLabel])
        ingredientsHeader.axis = .horizontal
        ingredientsHeader.alignment = .center
        ingredientsHeader.distribution = .fill
        ingredientsHeader.spacing = 8
        ingredientsHeader.translatesAutoresizingMaskIntoConstraints = false
        
        let stepsHeader = UIStackView(arrangedSubviews: [addStepButton, stepsLabel])
        stepsHeader.axis = .horizontal
        stepsHeader.alignment = .center
        stepsHeader.distribution = .fill
        stepsHeader.spacing = 8
        stepsHeader.translatesAutoresizingMaskIntoConstraints = false
 
        contentView.addSubview(photoStack)
        contentView.addSubview(selectedPhotoView)
        contentView.addSubview(ingredientsHeader)
        contentView.addSubview(ingredientsTableView)
        contentView.addSubview(stepsHeader)
        contentView.addSubview(stepsTableView)
        contentView.addSubview(notesLabel)
        contentView.addSubview(notesTextView)
 
        ingredientsTableHeightConstraint = ingredientsTableView.heightAnchor.constraint(equalToConstant: 44)
        stepsTableHeightConstraint = stepsTableView.heightAnchor.constraint(equalToConstant: 44)

        NSLayoutConstraint.activate([
            // Scroll view
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
 
            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
 
            // Photo + title row
            photoStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            photoStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            photoStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            photoStack.heightAnchor.constraint(equalToConstant: 120),
 
            photoButton.widthAnchor.constraint(equalToConstant: 120),
 
            // Selected photo overlays the button placeholder
            selectedPhotoView.topAnchor.constraint(equalTo: photoStack.topAnchor),
            selectedPhotoView.leadingAnchor.constraint(equalTo: photoStack.leadingAnchor),
            selectedPhotoView.widthAnchor.constraint(equalToConstant: 120),
            selectedPhotoView.heightAnchor.constraint(equalToConstant: 120),
 
            // Ingredients section
            ingredientsHeader.topAnchor.constraint(equalTo: photoStack.bottomAnchor, constant: 28),
            ingredientsHeader.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
 
            ingredientsTableView.topAnchor.constraint(equalTo: ingredientsHeader.bottomAnchor, constant: 10),
            ingredientsTableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            ingredientsTableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            ingredientsTableHeightConstraint,
           
            // Steps section
            stepsHeader.topAnchor.constraint(equalTo: ingredientsTableView.bottomAnchor, constant: 28),
            stepsHeader.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
 
            stepsTableView.topAnchor.constraint(equalTo: stepsHeader.bottomAnchor, constant: 10),
            stepsTableView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            stepsTableView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            stepsTableHeightConstraint,
            
            notesLabel.topAnchor.constraint(equalTo: stepsTableView.bottomAnchor, constant: 28),
            notesLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            notesTextView.topAnchor.constraint(equalTo: notesLabel.bottomAnchor, constant: 10),
            notesTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            notesTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            notesTextView.heightAnchor.constraint(equalToConstant: 100),
            notesTextView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -110)
        ])
    }
 
     func buildRightStack() -> UIStackView {
        let stack = UIStackView(arrangedSubviews: [titleTextField, importButton])
        stack.axis = .vertical
        stack.spacing = 10
        stack.alignment = .fill
        stack.distribution = .fill
 
        titleTextField.heightAnchor.constraint(equalToConstant: 44).isActive = true
 
        return stack
    }
    
    func updateTableHeight() {
        let rowHeight: CGFloat = 44
        ingredientsTableHeightConstraint.constant = CGFloat(ingredients.count) * rowHeight
        stepsTableHeightConstraint.constant = CGFloat(steps.count) * rowHeight

        UIView.animate(withDuration: 0.25) { self.view.layoutIfNeeded() }
    }
}

