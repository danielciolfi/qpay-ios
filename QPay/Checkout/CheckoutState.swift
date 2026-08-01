import Foundation

enum CheckoutState: Equatable {
    case idle
    case submitting
    case complete(transactionId: String)
    case error(String)
}
