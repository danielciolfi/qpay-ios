import Foundation

@MainActor
final class CheckoutViewModel: ObservableObject {

    @Published private(set) var state: CheckoutState = .idle

    private let paymentClient: PaymentClient
    private let cart: Cart

    init(paymentClient: PaymentClient, cart: Cart) {
        self.paymentClient = paymentClient
        self.cart = cart
    }

    func submit(paymentToken: String) async {
        state = .submitting

        let result = await paymentClient.charge(
            amountMinor: cart.totalMinor,
            currency: cart.currency,
            paymentToken: paymentToken
        )

        switch result {
        case .success(let transactionId):
            state = .complete(transactionId: transactionId)
        case .declined:
            state = .error("Card declined.")
        case .networkError:
            state = .error("Something went wrong.")
        }
    }
}
