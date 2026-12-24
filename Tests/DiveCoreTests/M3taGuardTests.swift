import Foundation
import Testing
@testable import DiveCore

@Test func m3taGuardDetectsRestrictedAppsAndWindows() {
    #expect(M3taGuard.isRestricted(app: "Keychain Access", windowTitle: ""))
    #expect(M3taGuard.isRestricted(app: "Passwords", windowTitle: "Saved Logins"))
    #expect(M3taGuard.isRestricted(app: "Obsidian", windowTitle: "00-Inbox - M3TA-Vault"))
    #expect(M3taGuard.isRestricted(app: "Obsidian", windowTitle: "01-Inbox notes"))
    #expect(M3taGuard.isRestricted(app: "Obsidian", windowTitle: "12-Personal-Command"))
    #expect(M3taGuard.isRestricted(app: "Finder", windowTitle: "life-ops"))
    #expect(M3taGuard.isRestricted(app: "Notes", windowTitle: "Connie medical notes"))
    #expect(M3taGuard.isRestricted(app: "Finder", windowTitle: "40-People"))
    #expect(M3taGuard.isRestricted(app: "Finder", windowTitle: "50-Private"))
    #expect(M3taGuard.isRestricted(app: "Obsidian", windowTitle: "50-Records/Daily"))
    #expect(M3taGuard.isRestricted(app: "Finder", windowTitle: "Sessions-Private"))
    #expect(M3taGuard.isRestricted(app: "Finder", windowTitle: "60-Archive"))
    #expect(M3taGuard.isRestricted(app: "Finder", windowTitle: "C0ach-M3ta-Local"))
    #expect(!M3taGuard.isRestricted(app: "Safari", windowTitle: "Apple Developer Documentation"))
    #expect(!M3taGuard.isRestricted(app: "Notes", windowTitle: "Project Roadmap"))
}

@Test func m3taGuardClassifiesAuthorityTiers() {
    let safeButton = Target(role: "button", label: "Next")
    #expect(M3taGuard.classify(step: .click(1), target: safeButton, verdict: .allow) == .t1LocalReversible)

    #expect(M3taGuard.classify(step: .open("Terminal"), target: nil, verdict: .confirm("Open Terminal?")) == .t2LocalState)
    #expect(M3taGuard.classify(step: .click(1), target: Target(role: "button", label: "Sender"), verdict: .confirm("Click “Sender”?")) == .t2LocalState)
    #expect(M3taGuard.classify(step: .click(1), target: Target(role: "button", label: "Address"), verdict: .confirm("Click “Address”?")) == .t2LocalState)

    #expect(M3taGuard.classify(step: .click(1), target: Target(role: "button", label: "Send"), verdict: .confirm("Click “Send”?")) == .t3ExternalGated)
    #expect(M3taGuard.classify(step: .click(1), target: Target(role: "button", label: "Post"), verdict: .confirm("Click “Post”?")) == .t3ExternalGated)
    #expect(M3taGuard.classify(step: .click(1), target: Target(role: "button", label: "Install"), verdict: .confirm("Click “Install”?")) == .t3ExternalGated)
    #expect(M3taGuard.classify(step: .click(1), target: Target(role: "button", label: "Pay"), verdict: .confirm("Click “Pay”?")) == .t3ExternalGated)

    #expect(M3taGuard.classify(step: .click(1), target: Target(role: "button", label: "Delete"), verdict: .confirm("Click “Delete”?")) == .t4DestructiveGated)
    #expect(M3taGuard.classify(step: .click(1), target: Target(role: "button", label: "Shut Down"), verdict: .confirm("Click “Shut Down”?")) == .t4DestructiveGated)
    #expect(M3taGuard.classify(step: .type(1, "secret"), target: Target(role: "password", label: "Password"), verdict: .deny("I never type into password fields.")) == .t4DestructiveGated)
}

@Test func m3taGuardRequiresConfirmationOnlyForT3AndT4() {
    #expect(!M3taGuard.requiresConfirmation(step: .click(1), target: Target(role: "button", label: "Next"), verdict: .allow))
    #expect(!M3taGuard.requiresConfirmation(step: .open("Terminal"), target: nil, verdict: .confirm("Open Terminal?")))
    #expect(M3taGuard.requiresConfirmation(step: .click(1), target: Target(role: "button", label: "Send"), verdict: .confirm("Click “Send”?")))
    #expect(M3taGuard.requiresConfirmation(step: .click(1), target: Target(role: "button", label: "Delete"), verdict: .confirm("Click “Delete”?")))
    #expect(M3taGuard.requiresConfirmation(step: .type(1, "secret"), target: Target(role: "password", label: "Password"), verdict: .deny("I never type into password fields.")))
}

@Test func m3taGuardBuildsQBASDraftOnlyForGatedTiers() {
    let t1 = M3taGuard.qbasDraft(for: .click(1), target: Target(role: "button", label: "Next"), verdict: .allow, app: "Safari")
    #expect(t1 == nil)

    let t2 = M3taGuard.qbasDraft(for: .open("Terminal"), target: nil, verdict: .confirm("Open Terminal?"), app: "Finder")
    #expect(t2 == nil)

    let sendDraft = M3taGuard.qbasDraft(for: .click(1), target: Target(role: "button", label: "Send"), verdict: .confirm("Click “Send”?"), app: "Mail")
    #expect(sendDraft?.actionClass == "chat.reply.send")
    #expect(sendDraft?.level == 3)
    #expect(sendDraft?.endpoint == URL(string: "http://127.0.0.1:8765")!)

    let postDraft = M3taGuard.qbasDraft(for: .click(1), target: Target(role: "button", label: "Publish"), verdict: .confirm("Click “Publish”?"), app: "Safari")
    #expect(postDraft?.actionClass == "social.post")
    #expect(postDraft?.level == 3)

    let installDraft = M3taGuard.qbasDraft(for: .click(1), target: Target(role: "button", label: "Install"), verdict: .confirm("Click “Install”?"), app: "App Store")
    #expect(installDraft?.actionClass == "install.app")
    #expect(installDraft?.level == 3)

    let payDraft = M3taGuard.qbasDraft(for: .click(1), target: Target(role: "button", label: "Checkout"), verdict: .confirm("Click “Checkout”?"), app: "Safari")
    #expect(payDraft?.actionClass == "outreach.followup-dispatch")
    #expect(payDraft?.level == 3)

    let deleteDraft = M3taGuard.qbasDraft(for: .click(1), target: Target(role: "button", label: "Delete"), verdict: .confirm("Click “Delete”?"), app: "Finder")
    #expect(deleteDraft?.actionClass == "host.install")
    #expect(deleteDraft?.level == 3)

    let typeDraft = M3taGuard.qbasDraft(for: .type(1, "TOP_SECRET_VALUE"), target: Target(role: "field", label: "Deploy token"), verdict: .confirm("Type to approve deploy?"), app: "Terminal")
    #expect(typeDraft != nil)
    #expect(typeDraft?.summary == "Gated text input in Terminal")
    #expect(typeDraft?.summary.contains("TOP_SECRET_VALUE") == false)
}
