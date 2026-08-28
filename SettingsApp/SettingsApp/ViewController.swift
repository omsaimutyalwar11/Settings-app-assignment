//
//  ViewController.swift
//  SettingsApp
//
//  Created by Omsai Mutyalwar on 28/08/26.
//
import UIKit

private struct SectionIdentifier: Hashable {
    let id: UUID
    let title: String
}

private struct SettingsSection {
    let id: UUID
    let title: String
    var items: [String]
    var isExpanded: Bool
}

final class ViewController: UIViewController {

// MARK: - Data

    private var sections: [SettingsSection] = [
        SettingsSection(id: UUID(), title: "General", items: ["About", "Software Update", "AirDrop", "AirPlay & Continuity"], isExpanded: true),
        SettingsSection(id: UUID(), title: "Accessibility", items: ["VoiceOver", "Zoom", "Display & Text Size", "Motion"], isExpanded: true),
        SettingsSection(id: UUID(), title: "Privacy & Security", items: ["Location Services", "Tracking", "Photos", "Contacts"], isExpanded: true),
        SettingsSection(id: UUID(), title: "Notifications", items: ["Notification Style", "Scheduled Summary", "Show Previews"], isExpanded: true),
        SettingsSection(id: UUID(), title: "Sounds & Haptics", items: ["Ringtone", "Text Tone", "New Mail", "Keyboard Feedback"], isExpanded: true),
        SettingsSection(id: UUID(), title: "Display & Brightness", items: ["Appearance", "Brightness", "Night Shift", "True Tone"], isExpanded: true),
        SettingsSection(id: UUID(), title: "Battery", items: ["Battery Percentage", "Low Power Mode", "Battery Health", "Charging"], isExpanded: true)
    ]

    private var backupSection: [SettingsSection] = []
    private var searchText = ""
    private var dataSource: UICollectionViewDiffableDataSource<SectionIdentifier, String>!

// MARK: - Views

    private let searchBar: UISearchBar = {
        let bar = UISearchBar()
        bar.placeholder = "Search settings"
        bar.translatesAutoresizingMaskIntoConstraints = false
        return bar
    }()

    private let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 1
        layout.sectionInset = UIEdgeInsets(top: 10, left: 20, bottom: 10, right: 20)

        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .systemGroupedBackground
        return view
    }()

    override func viewDidLoad() {
        super.viewDidLoad()

        backupSection = sections
        title = "Settings"
        view.backgroundColor = .systemGroupedBackground
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Reset All", style: .plain, target: self, action: #selector(resetAllTapped))
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Add Section", style: .plain, target: self, action: #selector(addSectionTapped))

        setupSearchBar()
        setupCollectionView()
        setupDataStore()
        setupConstraints()
        applySnapshot()
    }

// MARK: - Helper methods

    private func setupSearchBar() {
        view.addSubview(searchBar)
        searchBar.delegate = self
    }

    private func setupCollectionView() {
        view.addSubview(collectionView)

        collectionView.register(SettingsCell.self, forCellWithReuseIdentifier: SettingsCell.self.description())
        collectionView.register(HeaderCell.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: HeaderCell.self.description())

        collectionView.delegate = self
    }

    private func setupDataStore() {
        dataSource = UICollectionViewDiffableDataSource<SectionIdentifier, String>(collectionView: collectionView) { [weak self] collectionView, indexPath, itemIdentifier in
            guard let self else { return UICollectionViewCell() }

            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: SettingsCell.self.description(), for: indexPath) as! SettingsCell
            cell.configureLabel(text: itemIdentifier)

            let sectionIdentifier = self.dataSource.snapshot().sectionIdentifiers[indexPath.section]
            let section = self.sections.first { $0.id == sectionIdentifier.id }

            cell.deleteAction = { [weak self] in
                guard let self, let section else { return }
                self.deleteItem(itemIdentifier, from: section.id)
            }

            return cell
        }

        dataSource.supplementaryViewProvider = { [weak self] collectionView, kind, indexPath in
            guard let self else { return nil }

            let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: HeaderCell.self.description(), for: indexPath) as! HeaderCell
            let sectionIdentifier = self.dataSource.snapshot().sectionIdentifiers[indexPath.section]
            let section = self.sections.first { $0.id == sectionIdentifier.id }

            header.configure(title: sectionIdentifier.title, isExpanded: section?.isExpanded ?? true)

            header.toggleAction = { [weak self] in
                guard let self, let section else { return }
                self.toggleSection(section.id)
            }

            header.addItemAction = { [weak self] in
                guard let self, let section else { return }
                self.presentAddItemAlert(for: section.id)
            }

            header.deleteSectionAction = { [weak self] in
                guard let self, let section else { return }
                self.deleteSection(section.id)
            }

            return header
        }
    }

    private func setupConstraints() {
        NSLayoutConstraint.activate([
            searchBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            searchBar.heightAnchor.constraint(equalToConstant: 56),

            collectionView.topAnchor.constraint(equalTo: searchBar.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func applySnapshot(completion: (() -> Void)? = nil) {
        var snapshot = NSDiffableDataSourceSnapshot<SectionIdentifier, String>()

        let visibleSections = sections.filter { section in
            if searchText.isEmpty {
                return true
            }
            return section.items.contains { $0.localizedCaseInsensitiveContains(searchText) }
        }

        for section in visibleSections {
            let sectionIdentifier = SectionIdentifier(id: section.id, title: section.title)
            snapshot.appendSections([sectionIdentifier])

            let visibleItems: [String]
            if searchText.isEmpty {
                visibleItems = section.isExpanded ? section.items : []
            } else {
                visibleItems = section.items.filter { $0.localizedCaseInsensitiveContains(searchText) }
            }

            snapshot.appendItems(visibleItems, toSection: sectionIdentifier)
        }

        dataSource.apply(snapshot, animatingDifferences: true, completion: completion)
    }

    private func toggleSection(_ sectionID: UUID) {
        guard let index = sections.firstIndex(where: { $0.id == sectionID }) else { return }
        sections[index].isExpanded.toggle()

        // Apply snapshot and then update only the header supplementary view for this section
        applySnapshot { [weak self] in
            guard let self else { return }
            // Find the displayed section index in the current snapshot
            if let displayedIndex = self.dataSource.snapshot().sectionIdentifiers.firstIndex(where: { $0.id == sectionID }) {
                let headerIndexPath = IndexPath(item: 0, section: displayedIndex)
                if let header = self.collectionView.supplementaryView(forElementKind: UICollectionView.elementKindSectionHeader, at: headerIndexPath) as? HeaderCell {
                    header.configure(title: self.sections[index].title, isExpanded: self.sections[index].isExpanded)
                }
            }
        }
    }

    private func deleteSection(_ sectionID: UUID) {
        sections.removeAll { $0.id == sectionID }
        applySnapshot()
    }

    private func deleteItem(_ item: String, from sectionID: UUID) {
        guard let index = sections.firstIndex(where: { $0.id == sectionID }) else { return }
        sections[index].items.removeAll { $0 == item }
        applySnapshot()
    }

    @objc private func addSectionTapped() {
        let alert = UIAlertController(title: "Add Section", message: nil, preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "Section name"
        }

        alert.addAction(UIAlertAction(title: "Add Section", style: .default, handler: { _ in
            guard let text = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !text.isEmpty else {
                self.presentSimpleAlert(title: "Missing section name", message: "Please enter a valid section name.")
                return
            }

            let newSection = SettingsSection(id: UUID(), title: text, items: [], isExpanded: true)
            self.sections.append(newSection)
            self.applySnapshot()
        }))

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func presentAddItemAlert(for sectionID: UUID) {
        let alert = UIAlertController(title: "Add Item", message: "Add an item to this section", preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = "Item name"
        }

        alert.addAction(UIAlertAction(title: "Add Item", style: .default, handler: { _ in
            guard let text = alert.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !text.isEmpty else {
                self.presentSimpleAlert(title: "Missing item name", message: "Please enter a valid item name.")
                return
            }

            guard let index = self.sections.firstIndex(where: { $0.id == sectionID }) else { return }
            self.sections[index].items.append(text)
            self.sections[index].isExpanded = true
            self.applySnapshot()
        }))

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func presentSimpleAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func resetAllTapped() {
        sections = backupSection
        searchText = ""
        searchBar.text = ""
        applySnapshot()
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension ViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width - 40, height: 50)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        CGSize(width: collectionView.bounds.width, height: 44)
    }
}

// MARK: - UISearchBarDelegate

extension ViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        self.searchText = searchText
        applySnapshot()
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}
