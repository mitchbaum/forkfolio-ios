//
//  Utilities.swift
//  f
//
//  Created by Mitch Baumgartner on 2/2/26.
//
import UIKit
import FirebaseAuth
extension UIViewController {
    func share(_ items: [Any], from sourceView: UIView? = nil) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        let vc = UIActivityViewController(activityItems: items, applicationActivities: nil)
        vc.popoverPresentationController?.sourceView = sourceView ?? view
        present(vc, animated: true)
    }
}
extension UIFont {
    var isBold: Bool {
        fontDescriptor.symbolicTraits.contains(.traitBold)
    }
}
extension UITextField {
    func setLeftPaddingPoints(_ amount:CGFloat){
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        self.leftView = paddingView
        self.leftViewMode = .always
    }
    func setRightPaddingPoints(_ amount:CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        self.rightView = paddingView
        self.rightView = paddingView
        self.rightViewMode = .always
    }
}

extension UITextField {
    private static let associatedKey = "doneToolbarKey"
    
    func addDoneToolbar() {
        let toolbar = UIToolbar()
        toolbar.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 44)

        let flexibleSpace = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
        let doneButton = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: #selector(dismissKeyboardExtension))
        
        toolbar.items = [flexibleSpace, doneButton]
        inputAccessoryView = toolbar
    }
    
    @objc private func dismissKeyboardExtension() {
        resignFirstResponder()
    }
}

extension JSONDecoder {
    static let api: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let dateString = try container.decode(String.self)
            guard let date = formatter.date(from: dateString) else {
                throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date: \(dateString)")
            }
            return date
        }
        return decoder
    }()
}

class Utilities {
    // placeholder text
    static let EMPTY_PLACEHOLDER = "Begin typing..."
    static let INGREDIENT_PLACEHOLDER = "e.g. 1 cup flour"
    static let HEADER_PLACEHOLDER = "e.g. Sauce"
    static let STEP_PLACEHOLDER = "e.g. Preheat oven to 350 F"
    static let NOTE_PLACEHOLDER = "e.g. Really good with warm bread."
    
    static func animateView(_ viewToAnimate: UIView) {
        UIView.animate(withDuration: 0.10, delay: 0, usingSpringWithDamping: 0.3, initialSpringVelocity: 0.6, options: .curveEaseIn, animations: {
            viewToAnimate.transform = CGAffineTransform(scaleX: 0.90, y: 0.90)
        }) { (_) in
            UIView.animate(withDuration: 0.10, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 2, options: .curveEaseIn, animations: {
                viewToAnimate.transform = CGAffineTransform(scaleX: 1, y: 1)
            }, completion: nil)
        }
    }
    
    static func showDialog(on viewController: UIViewController, title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Ok", style: .default))
        viewController.present(alert, animated: true)
    }
    
    static func showLoadingDialog(on viewController: UIViewController, message: String = "Loading...") -> UIAlertController {
        let loadingAlert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.startAnimating()
        loadingAlert.view.addSubview(spinner)
        
        let height = NSLayoutConstraint(item: loadingAlert.view!, attribute: .height, relatedBy: .equal, toItem: nil, attribute: .notAnAttribute, multiplier: 1, constant: 90)
        loadingAlert.view.addConstraint(height)
        
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: loadingAlert.view.centerXAnchor),
            spinner.topAnchor.constraint(equalTo: loadingAlert.view.topAnchor, constant: 50)
        ])
        
        viewController.present(loadingAlert, animated: true)
        return loadingAlert
    }
    
    static func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == UIColor.olive {
            textView.text = ""
            textView.textColor = UIColor.brown
        }
    }
    
    static func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = EMPTY_PLACEHOLDER
            textView.textColor = UIColor.olive
        }
    }
    
    static func isPlaceholder(text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return [EMPTY_PLACEHOLDER, INGREDIENT_PLACEHOLDER, HEADER_PLACEHOLDER, STEP_PLACEHOLDER, NOTE_PLACEHOLDER].contains(trimmed)
    }
    
    enum ToastStyle {
        case success
        case warning
        case failure

        var color: UIColor {
            switch self {
            case .success: return .olive
            case .warning: return .systemOrange
            case .failure: return .systemRed
            }
        }
    }
    
    static func showToast(on viewController: UIViewController, message: String, style: ToastStyle = .success, duration: Int = 2000) {
        let color = style.color
        
        let container = UIView()
        container.backgroundColor = UIColor.lightBg
        container.layer.borderColor = color.cgColor
        container.layer.borderWidth = 1.0
        container.layer.cornerRadius = 11
        container.clipsToBounds = true
        container.alpha = 0
        container.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.text = message
        label.textColor = color
        label.textAlignment = .center
        label.font = UIFont(name: "SourceSansPro-Regular", size: 14)
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false

        container.addSubview(label)
        viewController.view.addSubview(container)

        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
            label.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -10),
            label.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 48),
            label.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -48),

            container.centerXAnchor.constraint(equalTo: viewController.view.centerXAnchor),
            container.topAnchor.constraint(equalTo: viewController.view.safeAreaLayoutGuide.topAnchor, constant: 0),
            container.leadingAnchor.constraint(greaterThanOrEqualTo: viewController.view.leadingAnchor, constant: 20),
            container.trailingAnchor.constraint(lessThanOrEqualTo: viewController.view.trailingAnchor, constant: -20),
        ])

        UIView.animate(withDuration: 0.3) {
            container.alpha = 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(duration)) {
            UIView.animate(withDuration: 0.5, animations: {
                container.alpha = 0
            }) { _ in
                container.removeFromSuperview()
            }
        }
    }
    
    static func clearLastRecipe(id: Int) {
        guard let lastId = UserDefaults.standard.object(forKey: "lastRecipeId") as? Int else { return }
        if lastId != id { return }
        UserDefaults.standard.removeObject(forKey: "lastRecipeId")
    }
    
    private static let lastButtonTag = 9001
    // Adds or removes the "last recipe" button depending on whether lastRecipeId is set.
    static func updateLastRecipeButton(for viewController: UIViewController, target: Any?, action: Selector) {
       let item = viewController.navigationItem
       var items = item.rightBarButtonItems ?? []

       // Always remove any existing instance first so this is safe to call repeatedly
       items.removeAll { $0.tag == lastButtonTag }

       if UserDefaults.standard.object(forKey: "lastRecipeId") != nil {
           let button = UIBarButtonItem(image: UIImage(systemName: "book.pages"), style: .plain, target: target, action: action)
           button.tintColor = .olive
           button.tag = lastButtonTag
           items.insert(button, at: 0)
       }

       item.rightBarButtonItems = items
    }
    
    
    static func findRecipeById(id: Int, forceServer: Bool = false) async -> Recipe? {
        // Check the local store first
        if forceServer == false, let recipe = RecipeStore.shared.recipes.first(where: { $0.id == id }) {
            return recipe
        }

        // Fall back to the server
        guard let uid = Auth.auth().currentUser?.uid else { return nil }
        let (success, _, recipe) = await recipesApi.fetchRecipe(recipeId: id, userId: uid)
        return success ? recipe : nil
    }
}
