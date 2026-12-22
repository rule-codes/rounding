extension Rounding {

    public struct Shift<T: BinaryInteger> {
        @usableFromInline
        let value: T

        @usableFromInline
        internal init(_ value: T) {
            self.value = value
        }
    }
}

extension Rounding.Shift {

    @inlinable
    internal func right(
        by count: Int,
        rounding rule: Rounding = .down
    ) throws(Rounding.Error) -> T {

        if count == 0 { return value }

        if count < 0 {
            let shifted = value >> count
            if case .exact = rule, shifted >> count.magnitude != value {
                throw .inexact
            }
            return shifted
        }

        var truncated: T = 0
        var fraction: Order.Comparison?

        if count >= value.bitWidth {

            if value.bitWidth <= 1 {
                return try T(Int8(value).shifted.right(by: count, rounding: rule))
            }

            if value != 0 {
                fraction =
                    count > value.bitWidth
                    ? .less : Order.Comparison(value.magnitude, (1 as T.Magnitude) << (value.bitWidth - 1))
            }
        } else {

            let mask = (T.Magnitude(1) << count) - 1
            let low = T.Magnitude(truncatingIfNeeded: value) & mask
            let lost = value < 0 && low != 0 ? mask - low + 1 : low

            truncated = value >> count
            if lost != 0 {
                if value < 0 { truncated += 1 }
                fraction = Order.Comparison(lost, (1 as T.Magnitude) << (count &- 1))
            }
        }

        let increments = try rule.increments(
            sign: value < 0 ? .minus : .plus,
            parity: truncated & 1 == 0 ? .even : .odd,
            fraction: fraction
        )

        guard increments else { return truncated }

        return value < 0 ? truncated - 1 : truncated + 1
    }

    @inlinable @inline(always)
    public func right<Count: BinaryInteger>(
        by count: Count,
        rounding rule: Rounding = .down
    ) throws(Rounding.Error) -> T {
        try self.right(by: Int(clamping: count), rounding: rule)
    }
}

extension Rounding.Shift: Swift::Sendable where T: Swift::Sendable {}

extension Rounding.Shift: Swift.Equatable where T: Swift.Equatable {}
extension Rounding.Shift: Swift.Hashable where T: Swift.Hashable {}
