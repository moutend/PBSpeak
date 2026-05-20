//
//  HotKeyRecorderView.swift
//  PBSpeak
//
//  Created by Codex on 2026/05/19.
//

import AppKit
import SwiftUI

struct HotKeyRecorderView: NSViewRepresentable {
    let isRecording: Bool
    let onRecord: (HotKeyConfiguration) -> Void
    let onInvalidInput: () -> Void

    func makeNSView(context: Context) -> RecorderNSView {
        let view = RecorderNSView()
        view.onRecord = onRecord
        view.onInvalidInput = onInvalidInput
        return view
    }

    func updateNSView(_ nsView: RecorderNSView, context: Context) {
        nsView.onRecord = onRecord
        nsView.onInvalidInput = onInvalidInput

        guard isRecording else {
            if nsView.window?.firstResponder === nsView {
                nsView.window?.makeFirstResponder(nil)
            }
            return
        }

        DispatchQueue.main.async {
            nsView.window?.makeFirstResponder(nsView)
        }
    }
}

final class RecorderNSView: NSView {
    var onRecord: ((HotKeyConfiguration) -> Void)?
    var onInvalidInput: (() -> Void)?

    override var acceptsFirstResponder: Bool {
        true
    }

    override func keyDown(with event: NSEvent) {
        guard let configuration = HotKeyConfiguration(event: event) else {
            onInvalidInput?()
            return
        }

        onRecord?(configuration)
    }
}
