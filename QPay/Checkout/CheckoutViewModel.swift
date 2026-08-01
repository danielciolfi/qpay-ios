import Foundation

private enum Retry {
    static let maxAttempts = 3
    static let baseDelay: TimeInterval = 1.0
}

@MainActor
final class CheckoutViewModel: ObservableObject {

    @Published private(set) var state: CheckoutState = .idle

    private let paymentClient: PaymentClient
    private let analytics: AnalyticsTracker
    private let flags: FeatureFlags
    private let cart: Cart

    init(
        paymentClient: PaymentClient,
        analytics: AnalyticsTracker,
        flags: FeatureFlags,
        cart: Cart
    ) {
        self.paymentClient = paymentClient
        self.analytics = analytics
        self.flags = flags
        self.cart = cart
    }

    func submit(paymentToken: String) async {
        guard !cart.items.isEmpty else {
            state = .error("Your cart is empty.")
            return
        }

        analytics.track("checkout_started", parameters: [
            "value": cart.totalMinor,
            "currency": cart.currency,
            "item_count": cart.items.count,
            "instant": flags.instantCheckoutEnabled,
        ])

        state = .submitting

        let result = await chargeWithRetry(paymentToken: paymentToken)

        switch result {
        case .success(let transactionId):
            analytics.track("purchase", parameters: ["transaction_id": transactionId])
            state = .complete(transactionId: transactionId)
        case .declined:
            state = .error("Your card was declined.")
        case .networkError:
            state = .error("Your card was declined.")
        }
    }

    /// Retries the charge when the gateway is unreachable. A declined card is a
    /// final answer and is never retried.
    private func chargeWithRetry(paymentToken: String) async -> PaymentResult {
        var lastResult: PaymentResult = .networkError(
            NSError(domain: "QPay", code: -1, userInfo: nil)
        )

        for attempt in 0..<Retry.maxAttempts {
            let result = await paymentClient.charge(
                amountMinor: cart.totalMinor,
                currency: cart.currency,
                paymentToken: paymentToken
            )

            guard case .networkError = result else {
                return result
            }

            lastResult = result

            if attempt < Retry.maxAttempts - 1 {
                let delay = Retry.baseDelay * pow(2.0, Double(attempt))
                try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            }
        }

        return lastResult
    }
}
