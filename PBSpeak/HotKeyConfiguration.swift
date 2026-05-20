//
//  HotKeyConfiguration.swift
//  PBSpeak
//
//  Created by Codex on 2026/05/19.
//

import AppKit
import HotKey

struct HotKeyConfiguration: Equatable {
    static let defaultValue = HotKeyConfiguration(key: .t, modifiers: [.option, .command])

    let carbonKeyCode: UInt32
    let carbonModifiers: UInt32

    init(key: Key, modifiers: NSEvent.ModifierFlags) {
        let combo = KeyCombo(key: key, modifiers: modifiers.normalizedHotKeyModifiers)
        self.carbonKeyCode = combo.carbonKeyCode
        self.carbonModifiers = combo.carbonModifiers
    }

    init?(carbonKeyCode: UInt32, carbonModifiers: UInt32) {
        guard
            let key = Key(carbonKeyCode: carbonKeyCode),
            HotKeyConfiguration.isSupportedKey(key)
        else {
            return nil
        }

        self.carbonKeyCode = carbonKeyCode
        self.carbonModifiers = carbonModifiers
    }

    init?(event: NSEvent) {
        let keyCode = UInt32(event.keyCode)
        guard
            let key = Key(carbonKeyCode: keyCode),
            HotKeyConfiguration.isSupportedKey(key)
        else {
            return nil
        }

        self.init(key: key, modifiers: event.modifierFlags.normalizedHotKeyModifiers)
    }

    var key: Key {
        Key(carbonKeyCode: carbonKeyCode) ?? .t
    }

    var modifiers: NSEvent.ModifierFlags {
        NSEvent.ModifierFlags(carbonFlags: carbonModifiers)
    }

    var displayName: String {
        let modifierNames = modifiers.displayNames
        let keyName = key.displayName

        if modifierNames.isEmpty {
            return keyName
        }

        return (modifierNames + [keyName]).joined(separator: " + ")
    }

    private static func isSupportedKey(_ key: Key) -> Bool {
        switch key {
        case .command, .rightCommand, .option, .rightOption, .control, .rightControl,
             .shift, .rightShift, .function, .capsLock, .escape:
            false
        default:
            true
        }
    }
}

private extension NSEvent.ModifierFlags {
    var normalizedHotKeyModifiers: NSEvent.ModifierFlags {
        intersection([.control, .option, .shift, .command])
    }

    var displayNames: [String] {
        var names: [String] = []

        if contains(.control) {
            names.append("Control")
        }

        if contains(.option) {
            names.append("Option")
        }

        if contains(.shift) {
            names.append("Shift")
        }

        if contains(.command) {
            names.append("Command")
        }

        return names
    }
}

private extension Key {
    var displayName: String {
        switch self {
        case .space:
            "Space"
        case .tab:
            "Tab"
        case .return:
            "Return"
        case .delete:
            "Delete"
        case .forwardDelete:
            "Forward Delete"
        case .pageUp:
            "Page Up"
        case .pageDown:
            "Page Down"
        case .upArrow:
            "Up Arrow"
        case .rightArrow:
            "Right Arrow"
        case .downArrow:
            "Down Arrow"
        case .leftArrow:
            "Left Arrow"
        case .keypad0, .keypad1, .keypad2, .keypad3, .keypad4, .keypad5,
             .keypad6, .keypad7, .keypad8, .keypad9:
            "Keypad \(description)"
        case .keypadClear:
            "Keypad Clear"
        case .keypadDecimal:
            "Keypad Decimal"
        case .keypadDivide:
            "Keypad Divide"
        case .keypadEnter:
            "Keypad Enter"
        case .keypadEquals:
            "Keypad Equals"
        case .keypadMinus:
            "Keypad Minus"
        case .keypadMultiply:
            "Keypad Multiply"
        case .keypadPlus:
            "Keypad Plus"
        case .volumeUp:
            "Volume Up"
        case .volumeDown:
            "Volume Down"
        case .mute:
            "Mute"
        default:
            description
        }
    }
}
