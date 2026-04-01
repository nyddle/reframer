import Foundation

class Settings: ObservableObject {
    static let shared = Settings()

    private let defaults = UserDefaults.standard

    @Published var apiKey: String {
        didSet { defaults.set(apiKey, forKey: "apiKey") }
    }

    @Published var model: String {
        didSet { defaults.set(model, forKey: "model") }
    }

    @Published var mode: ReframeMode {
        didSet { defaults.set(mode.rawValue, forKey: "mode") }
    }

    private init() {
        self.apiKey = defaults.string(forKey: "apiKey") ?? ""
        self.model = defaults.string(forKey: "model") ?? "claude-sonnet-4-5-20250514"
        self.mode = ReframeMode(rawValue: defaults.integer(forKey: "mode")) ?? .fixGrammar
    }
}
