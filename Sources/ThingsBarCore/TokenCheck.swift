import Foundation

/// Whether Things accepts an auth token, from its reply to `ThingsURL.tokenCheck`.
public enum TokenCheck: Equatable, Sendable {
    case valid
    /// Things replied that it doesn't accept the token.
    case invalid(String)
    /// No answer: Things never replied, or couldn't be asked. A wrong token gets no reply,
    /// but so does a slow Things or a reply that went to another copy of ThingsBar, so
    /// this never counts against a token that's already saved.
    case unconfirmed(String)

    /// Why a new token can't be saved, or nil when Things accepted it.
    public var problem: String? {
        switch self {
        case .valid: nil
        case let .invalid(message), let .unconfirmed(message): message
        }
    }

    public static let rejected = "Things didn't accept this token. Check that Enable Things URLs is on in Things → Settings → General, and that the whole token was copied."

    /// `result` is "success" or "error"; nil means Things never replied, which is what
    /// it does for a wrong token or with Things URLs turned off (and when it's just slow).
    public static func interpret(result: String?, errorCode: String?, errorMessage: String?) -> TokenCheck {
        switch result {
        case "success": return .valid
        // -12: the (deliberately nonexistent) to-do wasn't found, so the token was accepted.
        case "error" where errorCode == "-12": return .valid
        case "error": return .invalid(errorMessage.map { "Things: \($0)" } ?? rejected)
        default: return .unconfirmed(rejected)
        }
    }
}
