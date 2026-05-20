//
//  PBSpeakApp.swift
//  PBSpeak
//
//  Created by Yoshiyuki Koyanagi on 2026/05/19.
//

import SwiftUI

@main
struct PBSpeakApp: App {
    @StateObject private var appController = AppController()
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        MenuBarExtra("PBSpeak", systemImage: "clock.badge") {
            Button("Speak Clipboard") {
                appController.speakClipboardText()
            }

            Button("Settings...") {
                openWindow(id: "settings")
                NSApp.activate(ignoringOtherApps: true)
            }

            Divider()

            Button("Quit") {
                NSApp.terminate(nil)
            }
        }

        Window("PBSpeak Settings", id: "settings") {
            ContentView(appController: appController)
        }
        .windowResizability(.contentSize)
        .restorationBehavior(.disabled)
    }
}
