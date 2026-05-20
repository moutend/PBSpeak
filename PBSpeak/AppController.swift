//
//  AppController.swift
//  PBSpeak
//
//  Created by Codex on 2026/05/19.
//

import Combine
import Foundation

@MainActor
final class AppController: ObservableObject {
    @Published var hotKeyConfiguration: HotKeyConfiguration {
        didSet {
            guard hotKeyConfiguration != oldValue else {
                return
            }

            settings.hotKeyConfiguration = hotKeyConfiguration
            configureHotKey()
        }
    }

    @Published var isRecordingHotKey = false

    @Published var speechRate: Float {
        didSet {
            guard speechRate != oldValue else {
                return
            }

            settings.speechRate = speechRate
            clipboardSpeechService.speechRate = speechRate
        }
    }

    @Published var speechVoiceIdentifier: String? {
        didSet {
            guard speechVoiceIdentifier != oldValue else {
                return
            }

            settings.speechVoiceIdentifier = speechVoiceIdentifier
            clipboardSpeechService.speechVoiceIdentifier = speechVoiceIdentifier
        }
    }

    private let settings: AppSettings
    private let hotKeyService: HotKeyService
    private let clipboardSpeechService: ClipboardSpeechService

    init() {
        let settings = AppSettings()
        let hotKeyService = HotKeyService()
        let clipboardSpeechService = ClipboardSpeechService(
            speechRate: settings.speechRate,
            speechVoiceIdentifier: settings.speechVoiceIdentifier
        )

        self.settings = settings
        self.hotKeyService = hotKeyService
        self.clipboardSpeechService = clipboardSpeechService
        self.hotKeyConfiguration = settings.hotKeyConfiguration
        self.speechRate = settings.speechRate
        self.speechVoiceIdentifier = settings.speechVoiceIdentifier

        hotKeyService.onPressed = { [weak self] in
            self?.handleHotKeyPressed()
        }
        configureHotKey()
    }

    func speakClipboardText() {
        clipboardSpeechService.speakClipboardText()
    }

    func speakPreview() {
        clipboardSpeechService.speakPreview()
    }

    func beginRecordingHotKey() {
        hotKeyService.unregister()
        isRecordingHotKey = true
    }

    func recordHotKey(_ configuration: HotKeyConfiguration) {
        isRecordingHotKey = false
        guard configuration != hotKeyConfiguration else {
            configureHotKey()
            return
        }

        hotKeyConfiguration = configuration
    }

    func cancelRecordingHotKey() {
        isRecordingHotKey = false
        configureHotKey()
    }

    private func configureHotKey() {
        hotKeyService.configure(configuration: hotKeyConfiguration)
    }

    private func handleHotKeyPressed() {
        if clipboardSpeechService.isSpeaking {
            clipboardSpeechService.stop()
            return
        }

        clipboardSpeechService.speakClipboardText()
    }
}
