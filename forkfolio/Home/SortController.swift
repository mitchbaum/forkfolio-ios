//
//  SortController.swift
//  forkfolio
//
//  Created by Mitch Baumgartner on 2/11/26.
//

import UIKit

class SortController<T: RawRepresentable & CaseIterable & Equatable>: UITableViewController where T.RawValue == String, T.AllCases: RandomAccessCollection {

    var selectedSort: T
    var onSelect: ((T) -> Void)?
    var title_: String


    init(selected: T, title: String) {
        self.selectedSort = selected
        self.title_ = title
        super.init(style: .plain)
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationItem.title = title_
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(handleCancel))
        view.backgroundColor = UIColor.lightBg
        tableView.separatorColor = UIColor.lightBg
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        T.allCases.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let option = T.allCases[T.allCases.index(T.allCases.startIndex, offsetBy: indexPath.row)]
        let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
        cell.textLabel?.text = option.rawValue
        cell.accessoryType = option == selectedSort ? .checkmark : .none
        cell.tintColor = UIColor.olive
        cell.textLabel?.textColor = UIColor.brown
        cell.textLabel?.font = UIFont(name: "SourceSansPro-Regular", size: 16)!
        cell.backgroundColor = UIColor.lightBg

        return cell
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let option = T.allCases[T.allCases.index(T.allCases.startIndex, offsetBy: indexPath.row)]
        onSelect?(option)
        dismiss(animated: true)
    }
    
    @objc func handleCancel() {
        dismiss(animated: true, completion: nil)
    }

}
