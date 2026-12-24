import Foundation

public enum AuthorityTier: Int, Codable, Equatable, Sendable {
    case t0Read = 0
    case t1LocalReversible = 1
    case t2LocalState = 2
    case t3ExternalGated = 3
    case t4DestructiveGated = 4
}

public struct QBASRequestDraft: Codable, Equatable, Sendable {
    public let actionClass: String
    public let level: Int
    public let title: String
    public let summary: String
    public let endpoint: URL

    public init(
        actionClass: String,
        level: Int,
        title: String,
        summary: String,
        endpoint: URL = URL(string: "http://127.0.0.1:8765")!
    ) {
        self.actionClass = actionClass
        self.level = level
        self.title = title
        self.summary = summary
        self.endpoint = endpoint
    }
}

public enum M3taGuard {
    public static let restrictedMarkers: [String] = [
        "00-inbox",
        "01-inbox",
        "12-personal-command",
        "life-ops",
        "connie",
        "40-people",
        "50-private",
        "50-records/daily",
        "sessions-private",
        "60-archive",
        "c0ach-m3ta-local",
        "keychain access",
        "passwords",
    ]

    private static let destructivePattern = #"(?i)\b(delete|erase|remove|trash|format|reset|uninstall|shut down|restart)\b"#
    private static let externalPattern = #"(?i)\b(send|post|publish|tweet|pay|buy|purchase|checkout|install|deploy|merge|transfer|authorize|approve|grant)\b"#
    private static let sendPattern = #"(?i)\b(send|reply|forward)\b"#
    private static let socialPattern = #"(?i)\b(post|publish|tweet)\b"#
    private static let installPattern = #"(?i)\binstall\b"#

    private static func matches(_ pattern: String, in text: String) -> Bool {
        text.range(of: pattern, options: .regularExpression) != nil
    }

    public static func isRestricted(app: String, windowTitle: String) -> Bool {
        let appLower = app.lowercased()
        let titleLower = windowTitle.lowercased()
        return restrictedMarkers.contains { marker in
            appLower.contains(marker) || titleLower.contains(marker)
        }
    }

    public static func classify(step: Step, target: Target?, verdict: Verdict) -> AuthorityTier {
        switch verdict {
        case .deny:
            return .t4DestructiveGated
        case .confirm(let msg):
            if matches(destructivePattern, in: msg) {
                return .t4DestructiveGated
            }
            if matches(externalPattern, in: msg) {
                return .t3ExternalGated
            }
            return .t2LocalState
        case .allow:
            return .t1LocalReversible
        }
    }

    /// Forces human confirmation for T3/T4 actions even when `asks == false`.
    public static func requiresConfirmation(step: Step, target: Target?, verdict: Verdict) -> Bool {
        let tier = classify(step: step, target: target, verdict: verdict)
        return tier == .t3ExternalGated || tier == .t4DestructiveGated
    }

    public static func qbasDraft(for step: Step, target: Target?, verdict: Verdict, app: String) -> QBASRequestDraft? {
        let tier = classify(step: step, target: target, verdict: verdict)
        guard tier == .t3ExternalGated || tier == .t4DestructiveGated else {
            return nil
        }

        let verdictMessage: String = switch verdict {
        case .allow: ""
        case .confirm(let msg), .deny(let msg): msg
        }
        let searchText = [verdictMessage, target?.label ?? ""].joined(separator: " ")

        let actionClass: String
        if matches(sendPattern, in: searchText) {
            actionClass = "chat.reply.send"
        } else if matches(socialPattern, in: searchText) {
            actionClass = "social.post"
        } else if matches(installPattern, in: searchText) {
            actionClass = "install.app"
        } else if tier == .t4DestructiveGated {
            actionClass = "host.install"
        } else {
            actionClass = "outreach.followup-dispatch"
        }

        let safeTitleSubject = target?.label.isEmpty == false ? target!.label : stepLabel(step)
        let title = String("\(app): \(safeTitleSubject)".prefix(120))
        // Never copy typed text into QBAS draft summaries so secrets cannot leak.
        let summary: String
        if case .type = step, case .confirm = verdict {
            summary = "Gated text input in \(app)"
        } else {
            summary = verdictMessage.isEmpty ? "Gated action in \(app)" : String(verdictMessage.prefix(200))
        }

        return QBASRequestDraft(
            actionClass: actionClass,
            level: 3,
            title: title,
            summary: summary
        )
    }

    private static func stepLabel(_ step: Step) -> String {
        switch step {
        case .click: "Click"
        case .type: "Type"
        case .key(let keys): keys.joined(separator: "+")
        case .scroll: "Scroll"
        case .glide: "Glide"
        case .notifications: "Notifications"
        case .back: "Back"
        case .take: "Take"
        case .open(let name): "Open \(name)"
        case .web(let site, _): "Web \(site)"
        case .look: "Look"
        case .read: "Read"
        case .see: "See"
        case .windows: "Windows"
        case .window: "Window"
        case .point(_, _, let name): name
        case .note: "Note"
        case .hard: "Hard"
        case .say: "Say"
        case .done: "Done"
        }
    }
}
