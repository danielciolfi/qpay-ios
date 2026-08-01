import Foundation

enum PaymentResult {
    case success(transactionId: String)
    case declined(code: String)
    case networkError(Error)
}

protocol PaymentClient {
    func charge(
        amountMinor: Int64,
        currency: String,
        paymentToken: String
    ) async -> PaymentResult
}
