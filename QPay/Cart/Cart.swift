import Foundation

struct CartItem: Equatable {
    let sku: String
    let quantity: Int
    let unitPriceMinor: Int64
}

struct Cart: Equatable {
    var items: [CartItem] = []
    var currency: String = "EUR"

    var totalMinor: Int64 {
        items.reduce(0) { $0 + $1.unitPriceMinor * Int64($1.quantity) }
    }
}
