import SwiftUI

struct PopupView: View {
    @EnvironmentObject var popup: PopupManager

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Image(systemName: "text.redline")
                    .foregroundStyle(.secondary)
                Text("Reframer")
                    .font(.headline)
                Spacer()
                Text(Settings.shared.mode.label)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.quaternary)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 10)

            Divider()

            // Content
            Group {
                switch popup.state {
                case .idle:
                    EmptyView()

                case .loading(let original):
                    loadingView(original: original)

                case .result(let original, let result):
                    resultView(original: original, result: result)

                case .error(let message):
                    errorView(message: message)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: 480, height: 320)
        .background(.ultraThickMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Subviews

    private func loadingView(original: String) -> some View {
        VStack(spacing: 12) {
            Spacer()
            ProgressView()
                .scaleEffect(1.2)
            Text("Reframing…")
                .foregroundStyle(.secondary)
            Spacer()
        }
    }

    private func resultView(original: String, result: String) -> some View {
        VStack(spacing: 0) {
            ScrollView {
                Text(result)
                    .textSelection(.enabled)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Divider()

            // Action buttons
            HStack(spacing: 12) {
                Button("Dismiss") {
                    popup.dismiss()
                }
                .keyboardShortcut(.escape, modifiers: [])

                Spacer()

                Button("Copy") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(result, forType: .string)
                    popup.dismiss()
                }
                .keyboardShortcut("c", modifiers: .command)

                Button("Accept & Replace") {
                    popup.accept()
                }
                .keyboardShortcut(.return, modifiers: .command)
                .buttonStyle(.borderedProminent)
            }
            .padding(12)
        }
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(.orange)
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
            Spacer()
            Button("Dismiss") {
                popup.dismiss()
            }
            .keyboardShortcut(.escape, modifiers: [])
            .padding(.bottom, 12)
        }
    }
}
