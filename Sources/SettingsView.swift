import SwiftUI

struct SettingsView: View {
    @ObservedObject private var settings = Settings.shared

    var body: some View {
        Form {
            Section("Anthropic API") {
                SecureField("API Key", text: $settings.apiKey)
                    .textFieldStyle(.roundedBorder)

                Picker("Model", selection: $settings.model) {
                    Text("Claude Haiku 4.5 (fast & cheap)").tag("claude-haiku-4-5-20251001")
                    Text("Claude Sonnet 4.5 (balanced)").tag("claude-sonnet-4-5-20250514")
                    Text("Claude Opus 4 (smartest)").tag("claude-opus-4-20250514")
                }
            }

            Section("Default Mode") {
                Picker("Mode", selection: $settings.mode) {
                    ForEach(ReframeMode.allCases) { mode in
                        Text(mode.label).tag(mode)
                    }
                }
            }

            Section("Usage") {
                Text("1. Select text in any app\n2. Press ⌘⇧R\n3. Review the result\n4. Click \"Accept & Replace\" or press ⌘↩")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 420, height: 340)
    }
}
