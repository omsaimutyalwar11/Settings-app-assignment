//
//  SettingsCell.swift
//  SettingsApp
//
//  Created by Omsai Mutyalwar on 28/08/26.
//
import Foundation
import UIKit

class SettingsCell: UICollectionViewCell {

    var deleteAction: (() -> Void)?

// MARK: - Views

    private let label: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textColor = .label
        label.font = .systemFont(ofSize: 16)
        return label
    }()

    private let deleteButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.setTitle("Delete", for: .normal)
        button.setTitleColor(.systemRed, for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        return button
    }()

// MARK: - Initializers

    override init(frame: CGRect) {
        super.init(frame: frame)

        backgroundColor = .white
        setupViews()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

// MARK: - Helper methods

    func configureLabel(text: String) {
        label.text = text
    }

    private func setupViews() {
        contentView.addSubview(label)
        contentView.addSubview(deleteButton)

        deleteButton.addTarget(self, action: #selector(handleDelete), for: .touchUpInside)

        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            label.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            label.trailingAnchor.constraint(lessThanOrEqualTo: deleteButton.leadingAnchor, constant: -12),

            deleteButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            deleteButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            deleteButton.heightAnchor.constraint(equalToConstant: 30)
        ])
    }

    @objc private func handleDelete() {
        deleteAction?()
    }
}
