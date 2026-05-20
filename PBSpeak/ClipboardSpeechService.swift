//
//  ClipboardSpeechService.swift
//  PBSpeak
//
//  Created by Codex on 2026/05/19.
//

import AppKit
import AVFoundation
import Foundation

@MainActor
final class ClipboardSpeechService {
    private let synthesizer = AVSpeechSynthesizer()
    var speechRate: Float
    var speechVoiceIdentifier: String?
    var isSpeaking: Bool {
        synthesizer.isSpeaking
    }

    init(
        speechRate: Float = AVSpeechUtteranceDefaultSpeechRate,
        speechVoiceIdentifier: String? = nil
    ) {
        self.speechRate = speechRate
        self.speechVoiceIdentifier = speechVoiceIdentifier
    }

    func speakClipboardText() {
        guard let text = NSPasteboard.general.string(forType: .string)?
            .trimmingCharacters(in: .whitespacesAndNewlines),
            !text.isEmpty else {
            return
        }

        speak(text)
    }

    func speakPreview() {
        speakClipboardText()
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    private func speak(_ text: String) {
        if synthesizer.isSpeaking {
            stop()
        }

        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = min(max(speechRate, AVSpeechUtteranceMinimumSpeechRate), AVSpeechUtteranceMaximumSpeechRate)

        if let speechVoiceIdentifier {
            utterance.voice = AVSpeechSynthesisVoice(identifier: speechVoiceIdentifier)
        }

        synthesizer.speak(utterance)
    }
}
