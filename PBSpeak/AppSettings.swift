//
//  AppSettings.swift
//  PBSpeak
//
//  Created by Codex on 2026/05/19.
//

import AppKit
import AVFoundation
import Foundation
import HotKey

struct AppSettings {
    private enum Key {
        static let hotKeyPresetID = "hotKeyPresetID"
        static let hotKeyCarbonKeyCode = "hotKeyCarbonKeyCode"
        static let hotKeyCarbonModifiers = "hotKeyCarbonModifiers"
        static let speechRate = "speechRate"
        static let speechVoiceIdentifier = "speechVoiceIdentifier"
    }

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    var hotKeyConfiguration: HotKeyConfiguration {
        get {
            if userDefaults.object(forKey: Key.hotKeyCarbonKeyCode) != nil,
               userDefaults.object(forKey: Key.hotKeyCarbonModifiers) != nil {
                let keyCode = UInt32(userDefaults.integer(forKey: Key.hotKeyCarbonKeyCode))
                let modifiers = UInt32(userDefaults.integer(forKey: Key.hotKeyCarbonModifiers))
                return HotKeyConfiguration(
                    carbonKeyCode: keyCode,
                    carbonModifiers: modifiers
                ) ?? .defaultValue
            }

            if let presetID = userDefaults.string(forKey: Key.hotKeyPresetID),
               let migratedConfiguration = HotKeyConfiguration(presetID: presetID) {
                saveHotKeyConfiguration(migratedConfiguration)
                return migratedConfiguration
            }

            return .defaultValue
        }
        nonmutating set {
            saveHotKeyConfiguration(newValue)
        }
    }

    var speechRate: Float {
        get {
            guard userDefaults.object(forKey: Key.speechRate) != nil else {
                return AVSpeechUtteranceDefaultSpeechRate
            }

            let storedRate = userDefaults.float(forKey: Key.speechRate)
            return min(max(storedRate, AVSpeechUtteranceMinimumSpeechRate), AVSpeechUtteranceMaximumSpeechRate)
        }
        nonmutating set {
            let rate = min(max(newValue, AVSpeechUtteranceMinimumSpeechRate), AVSpeechUtteranceMaximumSpeechRate)
            userDefaults.set(rate, forKey: Key.speechRate)
        }
    }

    var speechVoiceIdentifier: String? {
        get {
            userDefaults.string(forKey: Key.speechVoiceIdentifier)
        }
        nonmutating set {
            if let newValue {
                userDefaults.set(newValue, forKey: Key.speechVoiceIdentifier)
            } else {
                userDefaults.removeObject(forKey: Key.speechVoiceIdentifier)
            }
        }
    }

    private func saveHotKeyConfiguration(_ configuration: HotKeyConfiguration) {
        userDefaults.set(Int(configuration.carbonKeyCode), forKey: Key.hotKeyCarbonKeyCode)
        userDefaults.set(Int(configuration.carbonModifiers), forKey: Key.hotKeyCarbonModifiers)
    }
}

private extension HotKeyConfiguration {
    init?(presetID: String) {
        switch presetID {
        case "optionCommandT":
            self.init(key: .t, modifiers: [.option, .command])
        case "controlOptionT":
            self.init(key: .t, modifiers: [.control, .option])
        case "shiftOptionCommandT":
            self.init(key: .t, modifiers: [.shift, .option, .command])
        default:
            return nil
        }
    }
}
