import UIKit
import Combine

final class CheckoutViewController: UIViewController {

    private let viewModel: CheckoutViewModel
    private var cancellables = Set<AnyCancellable>()

    init(viewModel: CheckoutViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        viewModel.$state
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                switch state {
                case .complete(let transactionId):
                    self?.finishWithSuccess(transactionId: transactionId)
                case .error(let message):
                    self?.showError(message)
                default:
                    break
                }
            }
            .store(in: &cancellables)
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(
            title: NSLocalizedString("checkout.error.title", comment: ""),
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(
            UIAlertAction(
                title: NSLocalizedString("action.ok", comment: ""),
                style: .default
            )
        )
        present(alert, animated: true)
    }

    private func finishWithSuccess(transactionId: String) {
        navigationController?.popViewController(animated: true)
    }
}
