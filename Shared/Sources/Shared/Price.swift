import Foundation

public struct Price: Hashable, Sendable {
    public var amount: Decimal
    public var currencyCode: String
    
    public init(amount: Decimal, currencyCode: String) {
        self.amount = amount
        self.currencyCode = currencyCode
    }
}
