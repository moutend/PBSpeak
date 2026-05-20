//
//  HotKeyService.swift
//  PBSpeak
//
//  Created by Codex on 2026/05/19.
//

import HotKey

@MainActor
final class HotKeyService {
    var onPressed: (() -> Void)?

    private var hotKey: HotKey?

    func configure(configuration: HotKeyConfiguration) {
        unregister()

        let hotKey = HotKey(
            carbonKeyCode: configuration.carbonKeyCode,
            carbonModifiers: configuration.carbonModifiers
        )
        hotKey.keyDownHandler = { [weak self] in
            Task { @MainActor in
                self?.onPressed?()
            }
        }
        self.hotKey = hotKey
    }

    func unregister() {
        hotKey = nil
    }
}
