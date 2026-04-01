import Foundation

enum ReframeMode: Int, CaseIterable, Identifiable, Codable {
    case fixGrammar = 0
    case rewrite = 1
    case simplify = 2
    case formal = 3
    case casual = 4
    case shorten = 5
    case expand = 6

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .fixGrammar: return "Fix Grammar & Spelling"
        case .rewrite:    return "Rewrite / Improve"
        case .simplify:   return "Simplify"
        case .formal:     return "Make Formal"
        case .casual:     return "Make Casual"
        case .shorten:    return "Shorten"
        case .expand:     return "Expand"
        }
    }

    var instruction: String {
        switch self {
        case .fixGrammar: return "Fix all grammar, spelling, and punctuation errors. Change nothing else."
        case .rewrite:    return "Rewrite the text to be clearer and better written while preserving the meaning."
        case .simplify:   return "Simplify the text so a 10-year-old could understand it."
        case .formal:     return "Rewrite the text in a formal, professional tone."
        case .casual:     return "Rewrite the text in a friendly, casual tone."
        case .shorten:    return "Make the text significantly shorter while keeping the key points."
        case .expand:     return "Expand the text with more detail and explanation."
        }
    }
}
