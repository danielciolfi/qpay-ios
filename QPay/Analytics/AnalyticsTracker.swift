import Foundation

/// Thin wrapper over the analytics SDK.
///
/// Event names are shared with the Android client. There is a spreadsheet
/// somewhere that is supposed to be the source of truth for them.
protocol AnalyticsTracker {
    func track(_ name: String, parameters: [String: Any])
}

extension AnalyticsTracker {
    func track(_ name: String) {
        track(name, parameters: [:])
    }
}
