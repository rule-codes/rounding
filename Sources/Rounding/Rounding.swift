public import Order

public enum Rounding: Sendable, Hashable {
    case direction(Direction)
    case nearest(Nearest)

    case odd

    case exact
}

extension Rounding {
    public static var down: Self { .direction(.down) }
    public static var up: Self { .direction(.up) }
    public static var zero: Self { .direction(.zero) }
    public static var away: Self { .direction(.away) }
    public static var even: Self { .nearest(.even) }

    /// Whether this rule moves the magnitude of the integral part up by one.
    ///
    /// - Parameters:
    ///   - sign: The sign of the value that is rounded.
    ///   - parity: The parity of its integral part (the value rounded toward zero).
    ///   - fraction: How the magnitude of the fractional part compares to one half;
    ///     `nil` when the value is integral.
    /// - Throws: ``Rounding/Error/inexact`` for ``Rounding/exact`` when the value is not integral.
    public func increments(
        sign: FloatingPointSign,
        parity: Parity,
        fraction: Order.Comparison?
    ) throws(Error) -> Bool {
        guard let fraction else { return false }
        switch self {
        case .exact: throw .inexact

        case .odd: return parity == .even

        case .direction(.down): return sign == .minus

        case .direction(.up): return sign == .plus

        case .direction(.zero): return false

        case .direction(.away): return true

        case .nearest(let tie):
            switch fraction {
            case .less: return false

            case .greater: return true

            case .equal:
                switch tie {
                case .down: return sign == .minus

                case .up: return sign == .plus

                case .zero: return false

                case .away: return true

                case .even: return parity == .odd
                }
            }
        }
    }

    @available(*, deprecated, message: "rewrite: increments(sign: $0 ? .minus : .plus, parity: $1 ? .odd : .even, fraction: $2)")
    public func incrementsMagnitude(
        isNegative: Bool,
        integralPartIsOdd: Bool,
        fractionComparedToHalf: Order.Comparison?
    ) throws(Error) -> Bool {
        try increments(
            sign: isNegative ? .minus : .plus,
            parity: integralPartIsOdd ? .odd : .even,
            fraction: fractionComparedToHalf
        )
    }

    public func callAsFunction<T: FloatingPoint>(_ value: T) throws(Error) -> T {
        guard value.isFinite else { throw .nonfinite }
        let integral = value.rounded(.towardZero)
        let fraction = (value - integral).magnitude
        let half: T = 1 / 2
        let comparison: Order.Comparison? = fraction == 0 ? nil : (fraction < half ? .less : (fraction > half ? .greater : .equal))
        let increment = try increments(
            sign: value.sign,
            parity: integral.truncatingRemainder(dividingBy: 2) == 0 ? .even : .odd,
            fraction: comparison
        )
        return increment ? integral + T(signOf: value, magnitudeOf: 1) : integral
    }
}

#if !hasFeature(Embedded)
    extension Rounding: Swift::Codable {}
#endif

extension Rounding {
    public init(_ rule: FloatingPointRoundingRule) {
        switch rule {
        case .down: self = .down
        case .up: self = .up
        case .towardZero: self = .zero
        case .awayFromZero: self = .away
        case .toNearestOrEven: self = .even
        case .toNearestOrAwayFromZero: self = .nearest(.away)
        @unknown default: self = .even
        }
    }
}
