//
//  HeaderCell.swift
//  SettingsApp
//
//  Created by Omsai Mutyalwar on 28/08/26.
//
import UIKit

final class HeaderCell: UICollectionReusableView {
    var toggleAction: (() -> Void)?
    var addItemAction: (() -> Void)?
    var deleteSectionAction: (() -> Void)?

// MARK: - Views

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .bold)
        label.textColor = .label
        return label
    }()

    private let chevronButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "chevron.down"), for: .normal)
        button.tintColor = .secondaryLabel
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let addItemButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Add Item", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        button.tintColor = .systemBlue
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let deleteSectionButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Delete Section", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 13, weight: .semibold)
        button.tintColor = .systemRed
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 8
        stackView.alignment = .center
        stackView.distribution = .fill
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()

// MARK: - Initializers

    override init(frame: CGRect) {
        super.init(frame: frame)

        backgroundColor = .secondarySystemGroupedBackground

        addSubview(stackView)

        let spacer = UIView()
        stackView.addArrangedSubview(chevronButton)
        stackView.addArrangedSubview(titleLabel)
        stackView.addArrangedSubview(spacer)
        stackView.addArrangedSubview(addItemButton)
        stackView.addArrangedSubview(deleteSectionButton)

        chevronButton.addTarget(self, action: #selector(handleToggle), for: .touchUpInside)
        addItemButton.addTarget(self, action: #selector(handleAddItem), for: .touchUpInside)
        deleteSectionButton.addTarget(self, action: #selector(handleDeleteSection), for: .touchUpInside)

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleToggle))
        addGestureRecognizer(tapGesture)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            stackView.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),
            chevronButton.widthAnchor.constraint(equalToConstant: 20),
            chevronButton.heightAnchor.constraint(equalToConstant: 20),
            addItemButton.heightAnchor.constraint(equalToConstant: 30),
            deleteSectionButton.heightAnchor.constraint(equalToConstant: 30)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

// MARK: - Helper methods

    func configure(title: String, isExpanded: Bool) {
        titleLabel.text = title
        let imageName = isExpanded ? "chevron.down" : "chevron.right"
        chevronButton.setImage(UIImage(systemName: imageName), for: .normal)
    }

    @objc private func handleToggle() {
        toggleAction?()
    }

    @objc private func handleAddItem() {
        addItemAction?()
    }

    @objc private func handleDeleteSection() {
        deleteSectionAction?()
    }
}
