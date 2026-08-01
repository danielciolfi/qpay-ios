import Foundation

/// Remote-configurable feature flags. The values here are the defaults used
/// before the first successful config fetch.
struct FeatureFlags {
    var instantCheckoutEnabled: Bool = true
}
