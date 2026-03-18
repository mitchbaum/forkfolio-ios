//
//  AssignCookbookController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 3/14/26.
//

import UIKit

class AssignCookbookController: UITableViewController {
    var onAssign: (([Cookbook]) -> Void)?
    var cookbooks: [Cookbook] = [
        Cookbook(id: 1, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Lunch", createdAt: Date(), updatedAt: Date()),
        Cookbook(id: 2, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Dinner", createdAt: Date(), updatedAt: Date()),
        Cookbook(id: 3, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Special Occasion", createdAt: Date(), updatedAt: Date()),
        Cookbook(id: 4, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Desserts", createdAt: Date(), updatedAt: Date()),
        Cookbook(id: 5, ownerId: "1t6751wXFvP9uFN8hh0GAK3iR2z2", title: "Family Secrets", createdAt: Date(), updatedAt: Date())
    ]
    var assignedCookbooks: [Cookbook]
    
    init(assigned: [Cookbook]) {
       self.assignedCookbooks = assigned
       super.init(style: .plain)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationItem.title = "Assign Cookbook"
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(handleDone))
        view.backgroundColor = UIColor.lightBg
        tableView.separatorColor = UIColor.lightBg
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        cookbooks.count
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let book = cookbooks[indexPath.row]
        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        cell.textLabel?.text = book.title
        cell.accessoryType = assignedCookbooks.contains(where: { $0.id == book.id })  ? .checkmark : .none
        cell.tintColor = UIColor.olive
        cell.textLabel?.textColor = UIColor.brown
        cell.backgroundColor = UIColor.lightBg

        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let book = cookbooks[indexPath.row]
        if let index = assignedCookbooks.firstIndex(where: { $0.id == book.id}) {
            assignedCookbooks.remove(at: index)
        } else {
            assignedCookbooks.append(book)
        }
        tableView.reloadRows(at: [indexPath], with: .automatic)
    }

    @objc func handleDone() {
        onAssign?(assignedCookbooks)
        dismiss(animated: true, completion: nil)
    }
    
}
