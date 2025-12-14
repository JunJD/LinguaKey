//
//  KeyboardViewController.swift
//  Lingua
//
//  Created by junjie ding on 2025/12/14.
//

import UIKit
import Shared

class KeyboardViewController: UIInputViewController {

    @IBOutlet var nextKeyboardButton: UIButton!
    private let topBar = UIView()
    private let translationLabel = UILabel()
    private var translateTask: Task<Void, Never>? = nil
    
    override func updateViewConstraints() {
        super.updateViewConstraints()
        
        // Add custom view sizing constraints here
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Perform custom UI setup here
        // Example usage from Shared package (verifies linkage)
        NSLog("[Lingua Keyboard] Shared version: \(LKShared.version())")
        self.nextKeyboardButton = UIButton(type: .system)

        setupTopBar()
        
        self.nextKeyboardButton.setTitle(NSLocalizedString("Next Keyboard", comment: "Title for 'Next Keyboard' button"), for: [])
        self.nextKeyboardButton.sizeToFit()
        self.nextKeyboardButton.translatesAutoresizingMaskIntoConstraints = false
        
        self.nextKeyboardButton.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)
        
        self.view.addSubview(self.nextKeyboardButton)
        
        self.nextKeyboardButton.leftAnchor.constraint(equalTo: self.view.leftAnchor, constant: 8).isActive = true
        self.nextKeyboardButton.bottomAnchor.constraint(equalTo: self.view.bottomAnchor, constant: -8).isActive = true
    }
    
    override func viewWillLayoutSubviews() {
        self.nextKeyboardButton.isHidden = !self.needsInputModeSwitchKey
        super.viewWillLayoutSubviews()
    }
    
    override func textWillChange(_ textInput: UITextInput?) {
        // The app is about to change the document's contents. Perform any preparation here.
    }
    
    override func textDidChange(_ textInput: UITextInput?) {
        // The app has just changed the document's contents, the document context has been updated.
        
        var textColor: UIColor
        let proxy = self.textDocumentProxy
        if proxy.keyboardAppearance == UIKeyboardAppearance.dark {
            textColor = UIColor.white
        } else {
            textColor = UIColor.black
        }
        self.nextKeyboardButton.setTitleColor(textColor, for: [])

        refreshTranslation()
    }

    private func setupTopBar() {
        topBar.translatesAutoresizingMaskIntoConstraints = false
        translationLabel.translatesAutoresizingMaskIntoConstraints = false
        translationLabel.numberOfLines = 2
        translationLabel.font = UIFont.preferredFont(forTextStyle: .callout)
        translationLabel.text = "开始输入以查看翻译…"

        topBar.backgroundColor = UIColor.systemGray6.withAlphaComponent(0.9)
        topBar.layer.cornerRadius = 10
        topBar.clipsToBounds = true

        view.addSubview(topBar)
        topBar.addSubview(translationLabel)

        NSLayoutConstraint.activate([
            topBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            topBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            topBar.topAnchor.constraint(equalTo: view.topAnchor, constant: 8),
            topBar.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),

            translationLabel.leadingAnchor.constraint(equalTo: topBar.leadingAnchor, constant: 12),
            translationLabel.trailingAnchor.constraint(equalTo: topBar.trailingAnchor, constant: -12),
            translationLabel.topAnchor.constraint(equalTo: topBar.topAnchor, constant: 8),
            translationLabel.bottomAnchor.constraint(equalTo: topBar.bottomAnchor, constant: -8),
        ])
    }

    private func refreshTranslation() {
        let text = (textDocumentProxy.documentContextBeforeInput ?? "")
        translateTask?.cancel()
        translateTask = Task { [weak self, text] in
            guard let self else { return }
            do {
                try await Task.sleep(nanoseconds: 200_000_000) // debounce 200ms
                if Task.isCancelled { return }
                let result = try await LKTranslator.shared.translate(text, from: .auto, to: .zh)
                await MainActor.run {
                    self.translationLabel.text = result.isEmpty ? "开始输入以查看翻译…" : result
                }
            } catch {
                await MainActor.run {
                    self.translationLabel.text = ""
                }
            }
        }
    }
}
