//
//  RecipeCreateController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/12/26.
//

import UIKit
import PhotosUI
import FirebaseAuth
import FirebaseStorage
extension UIButton.Configuration {
    static func photoButtonDefault() -> UIButton.Configuration {
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: "camera.fill")
        config.imagePlacement = .top
        config.imagePadding = 8
        config.title = "Add Photo"
        config.baseForegroundColor = UIColor.brown
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attrs in
            var a = attrs
            a.font = UIFont(name: "SourceSansPro-Regular", size: 12)!
            return a
        }
        return config
    }
}
extension RecipeCreateController: UITextViewDelegate, PHPickerViewControllerDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        Utilities.textViewDidBeginEditing(textView)
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        Utilities.textViewDidEndEditing(textView)
        switch textView.accessibilityIdentifier {
            case "steps":
                if textView.accessibilityHint == "section" {
                    steps[textView.tag] = "SEC:\(textView.text ?? "")"
                } else {
                    steps[textView.tag] = textView.text
                }

            case "ingredients":
                if textView.accessibilityHint == "section" {
                    ingredients[textView.tag] = "SEC:\(textView.text ?? "")"
                } else {
                    ingredients[textView.tag] = textView.text
                }

            default:
                break
        }
    }
    
    func textViewDidChange(_ textView: UITextView) {
        textView.invalidateIntrinsicContentSize()
        
        // find which tableview this belongs to
        let tableView = textView.accessibilityIdentifier == "steps" ? stepsTableView : ingredientsTableView
        
        UIView.performWithoutAnimation {
            tableView.beginUpdates()
            tableView.endUpdates()
            updateTableHeight()
        }
    }
    
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        dismiss(animated: true)
        guard let result = results.first else { return }
        result.itemProvider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            guard let image = object as? UIImage else { return }
            DispatchQueue.main.async {
                self?.saveUndoState()
                self?.selectedImage = image
                self?.imageUrl = nil
                var config = UIButton.Configuration.plain()
                config.background.image = image
                config.background.imageContentMode = .scaleAspectFill
                self?.photoButton.configuration = config
                self?.photoButton.clipsToBounds = true
                self?.photoButton.layer.cornerRadius = 11
                self?.userChosenImage = true
            }
        }
    }
}

struct GenRecipe: Codable {
    let title: String
    var imageUrl: String?
    let ingredients: [String]
    let steps: [String]
    let notes: String?
}

class RecipeCreateController: BaseFormViewController {

    var editingRecipe: Recipe?
    var recipeUrl: String?
    var imageUrl: String?{
        didSet { updateDeleteButton() }
    }
    var selectedImage: UIImage? {
        didSet { updateDeleteButton() }
    }
    var userChosenImage: Bool = false
    var ingredients: [String] = [""]
    var steps: [String] = [""]
    var assignedCookbooks: [Cookbook] = []
    var undoStack: [[String: Any]] = []
    
    var onSave: ((Recipe) -> Void)?


    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    

    init(editing: Recipe?) {
        self.editingRecipe = editing
        if editing != nil {
            recipeUrl = editingRecipe?.sourceUrl
            titleTextField.text = editingRecipe?.title
            assignedCookbooks = editingRecipe?.cookbooks ?? []
            importButton.isHidden = true
            ingredients = editingRecipe?.ingredients ?? [""]
            steps = editingRecipe?.steps ?? [""]
        }
        super.init(nibName: nil, bundle: nil)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "\(editingRecipe != nil ? "Edit" : "Create") Recipe"
        let clearButton = UIBarButtonItem(title: "Clear", style: .plain, target: self, action: #selector(handleClear))
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Save", style: .done, target: self, action: #selector(saveTapped))
        let undoButton = UIBarButtonItem(image: UIImage(systemName: "arrow.uturn.backward.circle"), style: .plain, target: self, action: #selector(undoTapped))
        undoButton.tintColor = UIColor.olive
        navigationItem.leftBarButtonItems = [clearButton, undoButton]
        photoButton.addTarget(self, action: #selector(photoTapped), for: .touchUpInside)
        cookbookButton.addTarget(self, action: #selector(assignCookbook), for: .touchUpInside)
        importButton.addTarget(self, action: #selector(handleOpenImportOptions), for: .touchUpInside)
        notesClearBtn.addTarget(self, action: #selector(clearNotes), for: .touchUpInside)
        ingredientsTableView.setEditing(true, animated: false)
        stepsTableView.setEditing(true, animated: false)
        notesTextView.delegate = self
        setupUI()
        if let recipe = editingRecipe {
            navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(handleCancel))
            configureNotesTextView(with: editingRecipe?.notes)
            privacyToggle.isOn = editingRecipe?.isPrivate == true
            loadImage(with: recipe.imageUrl)
        }
        updateDeleteButton()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        updateTableHeight()
        assignedCookbooks = assignedCookbooks.compactMap { assigned in
            CookbookStore.shared.cookbooks.first(where: { $0.id == assigned.id })
        }
        assignedButtonText()
    }
    
    func configureNotesTextView(with notes: String?) {
        if let notes = notes, !notes.isEmpty {
            notesTextView.text = notes
            notesTextView.textColor = UIColor.brown
        } else {
            notesTextView.text = Utilities.EMPTY_PLACEHOLDER
            notesTextView.textColor = UIColor.olive
        }
    }
    
    func loadImage(with imageUrl: String?) {
        guard let urlString = imageUrl, let url = URL(string: urlString) else { return }
        self.imageUrl = urlString
        // Fetch image asynchronously
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil, let image = UIImage(data: data) else { return }
            DispatchQueue.main.async {
                self.selectedImage = image
                var config = UIButton.Configuration.plain()
                config.background.image = image
                config.background.imageContentMode = .scaleAspectFill
                self.photoButton.configuration = config
                self.photoButton.clipsToBounds = true
                self.photoButton.layer.cornerRadius = 11
            }
        }.resume()
    }
    
    func clearImage() {
        userChosenImage = false
        selectedImage = nil
        imageUrl = nil
        photoButton.configuration = .photoButtonDefault()
    }
    
    @objc private func saveTapped() {
        view.endEditing(true)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        guard let title = titleTextField.text, !title.isEmpty else {
            return Utilities.showDialog(on: self, title: "Save Failed", message: "Recipe title cannot be blank")
        }
        let filledIngredients = ingredients.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        guard !filledIngredients.isEmpty else {
            return Utilities.showDialog(on: self, title: "Save Failed", message: "Please add at least one ingredient.")
        }
        let filledSteps = steps.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        guard !filledSteps.isEmpty else {
            return Utilities.showDialog(on: self, title: "Save Failed", message: "Please add at least one step.")
        }
        let notes = Utilities.isPlaceholder(text: notesTextView.text) ? nil : notesTextView.text ?? nil
        
        Task {
            let loadingAlert = await MainActor.run {
                Utilities.showLoadingDialog(on: self, message: "Saving Recipe...")
            }
            let cookbookIds = assignedCookbooks.map { $0.id }
            guard let uid = Auth.auth().currentUser?.uid else { return }
            var (success, error, res): (Bool, String?, Recipe?)
            if let recipe = self.editingRecipe {
                (success, error, res) = await recipesApi.updateRecipe(recipeId: recipe.id, title: title, imageUrl: imageUrl, ingredients: filledIngredients, steps: filledSteps, notes: notes, isPrivate: privacyToggle.isOn, recipeUrl: recipe.sourceUrl, cookbooks: cookbookIds)
            } else {
                (success, error, res) = await recipesApi.createRecipe(ownerId: uid, title: title, imageUrl: imageUrl, ingredients: filledIngredients, steps: filledSteps, notes: notes, isPrivate: privacyToggle.isOn, recipeUrl: recipeUrl, cookbooks: cookbookIds)
            }
            // upload image to firebase if there's image data and there is not a source url defined.
            if let imageData = selectedImage?.jpegData(compressionQuality: 0.1), userChosenImage == true {
                var (fbSuccess, fbError, fbRes): (Bool, String?, String?) = (false, nil, nil)
                if success {
                    (fbSuccess, fbError, fbRes) = await FirebaseOps.uploadRecipeImage(on: self, imageData: imageData, recipeId: "\(res!.id)")
                    if fbSuccess, var updatedRecipe = res {
                        updatedRecipe.imageUrl = fbRes
                        res = updatedRecipe
                    }
                    if let fbError {
                        print("Error updating imageUrl to Firebase storage: \(fbError)")
                    }
                }
                // update image url and recipe source url (if imported from website)
                if success && fbRes != nil {
                    let (_, error) = await recipesApi.updateImageUrl(recipeId: res!.id, imageUrl: fbRes!)
                    if let error {
                        print("Error updating imageUrl: \(error)")
                    }
                }
            } else if selectedImage == nil && imageUrl == nil { // image is completely gone, remove url from db and remove image from firebase
                var (fbSuccess, fbError): (Bool, String?) = (false, nil)
                if success {
                    (fbSuccess, fbError) = await FirebaseOps.deleteRecipeImage(recipeId: res!.id)
                    if fbSuccess, var updatedRecipe = res {
                        updatedRecipe.imageUrl = nil
                        res = updatedRecipe
                    }
                    if let fbError {
                        print("Error deleting image from Firebase storage: \(fbError)")
                    }
                }
                // set imageUrl to null
                if success && fbSuccess {
                    let (_, error) = await recipesApi.updateImageUrl(recipeId: res!.id, imageUrl: nil)
                    if let error {
                        print("Error clearing imageUrl: \(error)")
                    }
                }
            }
            

            await MainActor.run {
                loadingAlert.dismiss(animated: true) {
                    if let errorMessage = error {
                        Utilities.showDialog(on: self, title: "Failed to Create Recipe", message: errorMessage)
                        return
                    }
                    guard let res else { return }
                    if self.editingRecipe != nil {
                        self.onSave?(res)
                        self.dismiss(animated: true)
                    } else {
                        self.handleNewRecipeAdded(res)
                    }
                }
            }
        }
    }
    
    func handleNewRecipeAdded(_ recipe: Recipe) {
        RecipeStore.shared.resetPagination()
        Task {
            await RecipeStore.shared.add(recipe)
        }
        AccountDetailsStore.shared.add(.create)
        for cb in recipe.cookbooks {
            CookbookStore.shared.update(cb)
        }
        return recipeAddedAlert(viewController: self, title: "Recipe Saved!", message: "Select an option below", recipe: recipe)
    }
    
    @objc private func handleClear() {
        let alert = UIAlertController(title: "Are you sure?", message: "Are you sure you want to clear the form? This action cannot be undone.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .default, handler: nil))
        alert.addAction(UIAlertAction(title: "Clear", style: .default) { _ in
            self.clearForm()
        })
        present(alert, animated: true)
    }
    
    @objc private func photoTapped() {
        var config = PHPickerConfiguration()
        config.selectionLimit = 1
        config.filter = .images
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        present(picker, animated: true)
    }
    
    @objc private func assignCookbook() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        let vc = AssignCookbookController(assigned: assignedCookbooks)
        vc.onAssign = { [weak self] assignedCookbooksRes in
            self?.assignedCookbooks = assignedCookbooksRes
            self?.assignedButtonText()
        }
        let nav = UINavigationController(rootViewController: vc)
        present(nav, animated: true)
    }
    
    func assignedButtonText() {
        if assignedCookbooks.count > 0 {
            let cbLabel = assignedCookbooks.count > 1 ? "\(assignedCookbooks.count) Assigned" : assignedCookbooks.map({ $0.title }).joined(separator: ", ")
            cookbookButton.setFillTitle(cbLabel)
        } else {
            cookbookButton.setFillTitle("Assign")
        }
    }
    
    
    @objc func handleOpenImportOptions() {
        let url = UIAlertAction(title: "URL", style: .default) { action in
            self.showImportAlert(viewController: self, title: "Import Recipe", message: "Paste a recipe URL below")
        }
        
        let optionMenu = UIAlertController(title: nil, message: nil, preferredStyle: .alert)
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)

        optionMenu.addAction(url)
        optionMenu.addAction(cancelAction)
        self.present(optionMenu, animated: true, completion: nil)
    }
    
    func showImportAlert(viewController: UIViewController, title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "Website recipe URL..."
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Import", style: .default) { _ in
            guard let text = alert.textFields?.first?.text, !text.isEmpty else { return }
            self.handleImport(url: text)
        })
        viewController.present(alert, animated: true)
    }
    
    func recipeAddedAlert(viewController: UIViewController, title: String, message: String, recipe: Recipe) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Add Another", style: .default) { _ in
            self.clearForm()
        })
        alert.addAction(UIAlertAction(title: "View Recipe", style: .default) { _ in
            self.clearForm()
            guard let tabBar = viewController.tabBarController, let homeNav = tabBar.viewControllers?.first as? UINavigationController else { return }
            tabBar.selectedIndex = 0
            homeNav.popToRootViewController(animated: false)
            homeNav.pushViewController(RecipeDetailsController(recipe: recipe), animated: false)
            UserDefaults.standard.set(recipe.id, forKey: "lastRecipeId")

        })
        viewController.present(alert, animated: true)
    }
    
    func handleImport(url: String) {
        print("calling api with url: \(url)")
        Task {
            let loadingAlert = await MainActor.run {
                Utilities.showLoadingDialog(on: self, message: "Importing Recipe...")
            }
            Task {
                try? await Task.sleep(for: .seconds(6)) // concurrent task, will not pause execution of fetch if fetch returns in less than 6 seconds
                await MainActor.run {
                    loadingAlert.message = "Digging a little deeper..."
                }
            }
            let (_, error, res) = await recipesApi.generateRecipe(recipeUrl: url)
            await MainActor.run {
                loadingAlert.dismiss(animated: true) {
                    if let errorMessage = error {
                        Utilities.showDialog(on: self, title: "Failed to Import Recipe", message: errorMessage)
                        return
                    }
                    guard let res else { return }
                    
                    self.recipeUrl = url
                    self.loadImage(with: res.imageUrl)
                    self.titleTextField.text = res.title
                    self.ingredients = res.ingredients
                    self.steps = res.steps
                    self.configureNotesTextView(with: res.notes)
                    self.ingredientsTableView.reloadData()
                    self.stepsTableView.reloadData()
                    self.updateTableHeight()
                    self.dismiss(animated: true)
                }
            }
        }
        
    }
    
    @objc func handlePrivacyToggle(_ sender: UISwitch) {
        print("recipe is private", sender.isOn)
    }
    
    var isAddingIngredient = false
    func addIngredient(section: Bool) {
        guard !isAddingIngredient else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        isAddingIngredient = true
        defer { isAddingIngredient = false }
        saveUndoState()
        let newRow: Int
        if section {
            ingredients.insert("SEC:", at: 0)
            newRow = 0
        } else {
            ingredients.append("")
            newRow = ingredients.count - 1
        }
        
        let newIndex = IndexPath(row: newRow, section: 0)
        ingredientsTableView.performBatchUpdates {
            ingredientsTableView.insertRows(at: [newIndex], with: .automatic)
        }
        updateTableHeight()
    }
    
    @objc func addIngredientButtonTapped() {
        addIngredient(section: false)
    }
    
    @objc func clearNotes() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        notesTextView.text = ""
    }

    var isAddingStep = false
    func addStep(section: Bool) {
        guard !isAddingStep else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        isAddingStep = true
        defer { isAddingStep = false }
        saveUndoState()
        let newRow: Int
        if section {
            steps.insert("SEC:", at: 0)
            newRow = 0
        } else {
            steps.append("")
            newRow = steps.count - 1
        }
        
        let newIndex = IndexPath(row: newRow, section: 0)
        stepsTableView.performBatchUpdates {
            stepsTableView.insertRows(at: [newIndex], with: .automatic)
        }
        updateTableHeight()
    }
    
    @objc func addStepButtonTapped() {
        addStep(section: false)
    }
    
    @objc func clearImageButtonTapped() {
        saveUndoState()
        clearImage()
    }
    

    func clearForm() {
        editingRecipe = nil
        clearImage()
        recipeUrl = nil
        titleTextField.text = ""
        assignedCookbooks = []
        assignedButtonText()
        privacyToggle.isOn = false
        ingredients = [""]
        steps = [""]
        notesTextView.text = Utilities.EMPTY_PLACEHOLDER
        notesTextView.textColor = UIColor.olive
        ingredientsTableView.reloadData()
        stepsTableView.reloadData()
        updateTableHeight()
    }
    
    let photoButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.backgroundColor = UIColor.gray
        btn.layer.cornerRadius = 11
        btn.clipsToBounds = true
        btn.configuration = .photoButtonDefault()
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
    
    lazy var deleteButton: UIButton = {
        var config = UIButton.Configuration.plain()
        config.image = UIImage(systemName: "minus.circle.fill")
        config.preferredSymbolConfigurationForImage = UIImage.SymbolConfiguration(
            paletteColors: [.white, .systemRed]  // [minus sign, circle]
        )
        let btn = UIButton(configuration: config)
        btn.addTarget(self, action: #selector(clearImageButtonTapped), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private func updateDeleteButton() {
        deleteButton.isHidden = selectedImage == nil && (imageUrl ?? "").isEmpty
    }
     
    let titleTextField = ForkTextField.make(placeholder: "Title")
    let cookbookButton = ForkButton.fill(title: "Assign", imageName: "books.vertical.fill")
    let importButton = ForkButton.fill(title: nil, imageName: "square.and.arrow.down")

    let privacyLabel = ForkLabel.make(text: "Private")
    lazy var privacyToggle: UISwitch = {
        let toggle = UISwitch()
        toggle.onTintColor = UIColor.olive
        toggle.addTarget(target, action: #selector(handlePrivacyToggle), for: .valueChanged)
        toggle.translatesAutoresizingMaskIntoConstraints = false
        return toggle
    }()
    
    
    let ingredientsLabel = ForkLabel.makeBig(text: "Ingredients")
    lazy var addIngredientButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = UIColor.olive
        config.image = UIImage(systemName: "plus")
        config.cornerStyle = .fixed
        config.background.cornerRadius = 11
        let btn = UIButton(configuration: config)
        btn.addTarget(self, action: #selector(addIngredientButtonTapped), for: .touchUpInside)
        btn.menu = UIMenu(children: [
            UIAction(
                title: "Add Section",
                image: UIImage(systemName: "plus.rectangle.on.rectangle")
            ) { [weak self] _ in
                self?.addIngredient(section: true)
            }
        ])

        // IMPORTANT:
        // false = tap still works normally
        // long press shows menu
        btn.showsMenuAsPrimaryAction = false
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
        tv.backgroundColor = UIColor.lightBg
        tv.isScrollEnabled = false
        tv.layer.cornerRadius = 11
        tv.layer.borderWidth = 1
        tv.layer.borderColor = UIColor.olive.cgColor
        tv.estimatedRowHeight = 44
        tv.clipsToBounds = true
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    
    let stepsLabel = ForkLabel.makeBig(text: "Steps")
     
    lazy var addStepButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.baseBackgroundColor = UIColor.olive
        config.image = UIImage(systemName: "plus")
        config.cornerStyle = .fixed
        config.background.cornerRadius = 11
        let btn = UIButton(configuration: config)
        btn.addTarget(self, action: #selector(addStepButtonTapped), for: .touchUpInside)
        btn.menu = UIMenu(children: [
            UIAction(
                title: "Add Section",
                image: UIImage(systemName: "plus.rectangle.on.rectangle")
            ) { [weak self] _ in
                self?.addStep(section: true)
            }
        ])

        // IMPORTANT:
        // false = tap still works normally
        // long press shows menu
        btn.showsMenuAsPrimaryAction = false
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    lazy var stepsTableView: UITableView = {
        let tv = UITableView()
        tv.register(CreateStepsCell.self, forCellReuseIdentifier: CreateStepsCell.reuseID)
        tv.dataSource = self
        tv.delegate = self
        tv.backgroundColor = UIColor.lightBg
        tv.separatorStyle = .singleLine
        tv.separatorColor = UIColor.olive
        tv.isScrollEnabled = false
        tv.layer.cornerRadius = 11
        tv.layer.borderWidth = 1
        tv.layer.borderColor = UIColor.olive.cgColor
        tv.estimatedRowHeight = 44
        tv.clipsToBounds = true
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    let notesLabel = ForkLabel.makeBig(text: "Notes")
    let notesClearBtn = ForkButton.noFill(title: "Clear")
    let notesTextView: UITextView = {
        let textView = UITextView()
        textView.text = Utilities.NOTE_PLACEHOLDER
        textView.textColor = UIColor.olive
        textView.backgroundColor = UIColor.lightBg
        textView.tintColor = UIColor.olive
        textView.font = UIFont.systemFont(ofSize: 17)
        textView.textContainerInset = UIEdgeInsets(top: 0, left: 2, bottom: 8, right: 2)
        textView.layer.cornerRadius = 11;
        textView.isScrollEnabled = false
        textView.translatesAutoresizingMaskIntoConstraints = false
        return textView
    }()
 
 
    var ingredientsTableHeightConstraint: NSLayoutConstraint!
    var stepsTableHeightConstraint: NSLayoutConstraint!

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
        
        let notesHeader = UIStackView(arrangedSubviews: [notesLabel, notesClearBtn])
        notesHeader.axis = .horizontal
        notesHeader.alignment = .center
        notesHeader.distribution = .equalSpacing
        notesHeader.translatesAutoresizingMaskIntoConstraints = false
 
        contentView.addSubview(photoStack)
        contentView.addSubview(selectedPhotoView)
        contentView.addSubview(deleteButton)
        contentView.addSubview(ingredientsHeader)
        contentView.addSubview(ingredientsTableView)
        contentView.addSubview(stepsHeader)
        contentView.addSubview(stepsTableView)
        contentView.addSubview(notesHeader)
        contentView.addSubview(notesTextView)
 
        ingredientsTableHeightConstraint = ingredientsTableView.heightAnchor.constraint(equalToConstant: CGFloat(ingredients.count * 44))
        stepsTableHeightConstraint = stepsTableView.heightAnchor.constraint(equalToConstant: CGFloat(steps.count * 44))

        NSLayoutConstraint.activate([
            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
 
            // Photo + title row
            photoStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            photoStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            photoStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            photoStack.heightAnchor.constraint(equalToConstant: 120),
 
            photoButton.widthAnchor.constraint(equalToConstant: 120),
 
            // Selected photo overlays the button placeholder
            selectedPhotoView.topAnchor.constraint(equalTo: photoStack.topAnchor),
            selectedPhotoView.leadingAnchor.constraint(equalTo: photoStack.leadingAnchor),
            selectedPhotoView.widthAnchor.constraint(equalToConstant: 120),
            selectedPhotoView.heightAnchor.constraint(equalToConstant: 120),
            // remove photo button top left corner
            deleteButton.topAnchor.constraint(equalTo: photoStack.topAnchor, constant: 4),
            deleteButton.leadingAnchor.constraint(equalTo: photoStack.leadingAnchor, constant: 4),
            deleteButton.widthAnchor.constraint(equalToConstant: 32),
            deleteButton.heightAnchor.constraint(equalToConstant: 32),
            
            
            // Ingredients section
            ingredientsHeader.topAnchor.constraint(equalTo: selectedPhotoView.bottomAnchor, constant: 16),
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
            
            notesHeader.topAnchor.constraint(equalTo: stepsTableView.bottomAnchor, constant: 28),
            notesHeader.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            notesHeader.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            notesTextView.topAnchor.constraint(equalTo: notesHeader.bottomAnchor, constant: 10),
            notesTextView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            notesTextView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            notesTextView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
    }
 
     func buildRightStack() -> UIView {
         let view = UIView()
         view.translatesAutoresizingMaskIntoConstraints = false
         
         let btnRow = UIStackView(arrangedSubviews: [cookbookButton, importButton])
         btnRow.axis = .horizontal
         btnRow.spacing = 10
         btnRow.alignment = .fill
         btnRow.distribution = .fill
         btnRow.translatesAutoresizingMaskIntoConstraints = false
         importButton.widthAnchor.constraint(equalToConstant: 50).isActive = true

         let topStack = UIStackView(arrangedSubviews: [titleTextField, btnRow])
         topStack.axis = .vertical
         topStack.spacing = 5
         topStack.alignment = .fill
         topStack.distribution = .fill
         topStack.translatesAutoresizingMaskIntoConstraints = false
         view.addSubview(topStack)
         
         let bottomStack = UIStackView(arrangedSubviews: [privacyLabel, privacyToggle])
         bottomStack.axis = .horizontal
         bottomStack.alignment = .center
         bottomStack.distribution = .fill
         bottomStack.spacing = 8
         bottomStack.translatesAutoresizingMaskIntoConstraints = false
         view.addSubview(bottomStack)
         titleTextField.heightAnchor.constraint(equalToConstant: 42).isActive = true
         btnRow.heightAnchor.constraint(equalToConstant: 36).isActive = true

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
    
    func updateTableHeight() {
        DispatchQueue.main.async {
            let ingredientsHeight = (0..<self.ingredientsTableView.numberOfRows(inSection: 0)).reduce(0) { total, row in
                total + self.ingredientsTableView.rectForRow(at: IndexPath(row: row, section: 0)).height
            }
            let stepsHeight = (0..<self.stepsTableView.numberOfRows(inSection: 0)).reduce(0) { total, row in
                total + self.stepsTableView.rectForRow(at: IndexPath(row: row, section: 0)).height
            }
            self.ingredientsTableHeightConstraint?.constant = ingredientsHeight
            self.stepsTableHeightConstraint?.constant = stepsHeight
            
            UIView.animate(withDuration: 0.25) { self.view.layoutIfNeeded() }
        }
    }
    
    func addUndoToolbar(to textView: UITextView) {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        
        let undoButton = UIBarButtonItem(image: UIImage(systemName: "arrow.uturn.backward"),
                                         style: .plain,
                                         target: textView.undoManager,
                                         action: #selector(UndoManager.undo))
        let redoButton = UIBarButtonItem(image: UIImage(systemName: "arrow.uturn.forward"),
                                         style: .plain,
                                         target: textView.undoManager,
                                         action: #selector(UndoManager.redo))
        let spacer = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(title: "Done", style: .done, target: textView, action: #selector(UITextField.resignFirstResponder))
        
        toolbar.items = [undoButton, redoButton, spacer, doneButton]
        textView.inputAccessoryView = toolbar
    }
    
    @objc func handleCancel() {
        dismiss(animated: true, completion: nil)
    }
}

