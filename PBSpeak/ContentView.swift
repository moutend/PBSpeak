//
//  ContentView.swift
//  PBSpeak
//
//  Created by Yoshiyuki Koyanagi on 2026/05/19.
//

import AVFoundation
import SwiftUI

struct ContentView: View {
    @ObservedObject var appController: AppController

    var body: some View {
        SettingsView(appController: appController)
            .frame(width: 460)
    }
}

struct SettingsView: View {
    @ObservedObject var appController: AppController

    private var speechRateRange: ClosedRange<Float> {
        AVSpeechUtteranceMinimumSpeechRate...AVSpeechUtteranceMaximumSpeechRate
    }

    private var speechRateDescription: String {
        String(format: "%.2f", appController.speechRate)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Hot Key")
                    .font(.headline)

                HStack(spacing: 10) {
                    Label(appController.hotKeyConfiguration.displayName, systemImage: "keyboard")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Button {
                        appController.beginRecordingHotKey()
                    } label: {
                        Label(
                            appController.isRecordingHotKey ? "Waiting" : "Record",
                            systemImage: appController.isRecordingHotKey ? "record.circle" : "keyboard.badge.ellipsis"
                        )
                    }
                    .disabled(appController.isRecordingHotKey)
                }

                Text(appController.isRecordingHotKey ? "Press the new hot key." : "Use Record to change it.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .background(
                HotKeyRecorderView(
                    isRecording: appController.isRecordingHotKey,
                    onRecord: { configuration in
                        appController.recordHotKey(configuration)
                    },
                    onInvalidInput: {
                        appController.cancelRecordingHotKey()
                    }
                )
                .frame(width: 0, height: 0)
            )

            Divider()

            VStack(alignment: .leading, spacing: 10) {
                Text("Speech")
                    .font(.headline)

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Rate")

                        Spacer()

                        Text(speechRateDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Slider(
                        value: $appController.speechRate,
                        in: speechRateRange
                    ) {
                        Text("Rate")
                    } minimumValueLabel: {
                        Image(systemName: "tortoise")
                    } maximumValueLabel: {
                        Image(systemName: "hare")
                    }
                }

                HStack(spacing: 10) {
                    Text("Voice")

                    Spacer()

                    SpeechVoiceMenu(
                        selectedVoiceIdentifier: $appController.speechVoiceIdentifier
                    )
                    .frame(maxWidth: 280, alignment: .trailing)
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                Text("Current Settings")
                    .font(.headline)

                Label(appController.hotKeyConfiguration.displayName, systemImage: "keyboard")
                    .foregroundStyle(.secondary)
            }

            HStack {
                Button {
                    appController.speakPreview()
                } label: {
                    Label("Test Clipboard", systemImage: "speaker.wave.2")
                }

                Spacer()
            }
        }
        .padding(24)
    }
}

private struct SpeechVoiceMenu: View {
    @Binding var selectedVoiceIdentifier: String?

    private var groupedVoices: [SpeechVoiceGroup] {
        let voices = AVSpeechSynthesisVoice.speechVoices()
            .sorted {
                if $0.language != $1.language {
                    return $0.language.localizedStandardCompare($1.language) == .orderedAscending
                }

                if $0.name != $1.name {
                    return $0.name.localizedStandardCompare($1.name) == .orderedAscending
                }

                return $0.quality.sortOrder < $1.quality.sortOrder
            }

        let groups = Dictionary(grouping: voices, by: \.language)
        return groups
            .map { language, voices in
                SpeechVoiceGroup(language: language, voices: voices)
            }
            .sorted {
                $0.language.localizedStandardCompare($1.language) == .orderedAscending
            }
    }

    private var selectedVoice: AVSpeechSynthesisVoice? {
        guard let selectedVoiceIdentifier else {
            return nil
        }

        return AVSpeechSynthesisVoice(identifier: selectedVoiceIdentifier)
    }

    private var selectedVoiceLabel: String {
        guard let selectedVoice else {
            return "System Default"
        }

        return "\(selectedVoice.language) \(selectedVoice.displayNameWithQuality)"
    }

    var body: some View {
        Menu {
            Button {
                selectedVoiceIdentifier = nil
            } label: {
                menuItemLabel("System Default", isSelected: selectedVoiceIdentifier == nil)
            }

            Divider()

            ForEach(groupedVoices) { group in
                Menu(group.language) {
                    ForEach(group.voices, id: \.identifier) { voice in
                        Button {
                            selectedVoiceIdentifier = voice.identifier
                        } label: {
                            menuItemLabel(
                                voice.displayNameWithQuality,
                                isSelected: selectedVoiceIdentifier == voice.identifier
                            )
                        }
                    }
                }
            }
        } label: {
            Label(selectedVoiceLabel, systemImage: "speaker.wave.2")
                .lineLimit(1)
        }
        .menuStyle(.button)
    }

    @ViewBuilder
    private func menuItemLabel(_ title: String, isSelected: Bool) -> some View {
        if isSelected {
            Label(title, systemImage: "checkmark")
        } else {
            Text(title)
        }
    }
}

private struct SpeechVoiceGroup: Identifiable {
    var id: String {
        language
    }

    let language: String
    let voices: [AVSpeechSynthesisVoice]
}

private extension AVSpeechSynthesisVoice {
    var displayNameWithQuality: String {
        "\(name) (\(quality.displayName))"
    }
}

private extension AVSpeechSynthesisVoiceQuality {
    var displayName: String {
        switch self {
        case .default:
            return "Default"
        case .enhanced:
            return "Enhanced"
        case .premium:
            return "Premium"
        @unknown default:
            return "Unknown"
        }
    }

    var sortOrder: Int {
        switch self {
        case .default:
            return 0
        case .enhanced:
            return 1
        case .premium:
            return 2
        @unknown default:
            return 3
        }
    }
}

#Preview {
    ContentView(appController: AppController())
}
