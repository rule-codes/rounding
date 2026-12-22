import Rounding
import Testing

private protocol Layout {
    static func bitWidth(of raw: Int) -> Int
    static func fitted(_ raw: Int) -> Int
}

private enum Two: Layout {
    static func bitWidth(of raw: Int) -> Int { 2 }
    static func fitted(_ raw: Int) -> Int {
        precondition((-2...1).contains(raw))
        return raw
    }
}

private enum Minimal: Layout {
    static func bitWidth(of raw: Int) -> Int { Int.bitWidth - (raw < 0 ? ~raw : raw).leadingZeroBitCount + 1 }
    static func fitted(_ raw: Int) -> Int { raw }
}

private struct Stub<Shape: Layout>: SignedInteger {
    var raw: Int
    init(_ raw: Int) { self.raw = Shape.fitted(raw) }
    init(integerLiteral value: Int) { self.init(value) }
    init?<T: BinaryInteger>(exactly source: T) { self.init(Int(source)) }
    init<T: BinaryInteger>(_ source: T) { self.init(Int(source)) }
    init<T: BinaryInteger>(truncatingIfNeeded source: T) { self.init(Int(truncatingIfNeeded: source)) }
    init<T: BinaryInteger>(clamping source: T) { self.init(Int(clamping: source)) }
    init?<T: BinaryFloatingPoint>(exactly source: T) { nil }
    init<T: BinaryFloatingPoint>(_ source: T) { self.init(Int(source)) }
    var bitWidth: Int { Shape.bitWidth(of: raw) }
    var trailingZeroBitCount: Int { raw.trailingZeroBitCount }
    var words: Int.Words { raw.words }
    var magnitude: UInt { raw.magnitude }
    static func + (lhs: Self, rhs: Self) -> Self { Self(lhs.raw + rhs.raw) }
    static func - (lhs: Self, rhs: Self) -> Self { Self(lhs.raw - rhs.raw) }
    static func * (lhs: Self, rhs: Self) -> Self { Self(lhs.raw * rhs.raw) }
    static func / (lhs: Self, rhs: Self) -> Self { Self(lhs.raw / rhs.raw) }
    static func % (lhs: Self, rhs: Self) -> Self { Self(lhs.raw % rhs.raw) }
    static func += (lhs: inout Self, rhs: Self) { lhs = lhs + rhs }
    static func -= (lhs: inout Self, rhs: Self) { lhs = lhs - rhs }
    static func *= (lhs: inout Self, rhs: Self) { lhs = lhs * rhs }
    static func /= (lhs: inout Self, rhs: Self) { lhs = lhs / rhs }
    static func %= (lhs: inout Self, rhs: Self) { lhs = lhs % rhs }
    static func &= (lhs: inout Self, rhs: Self) { lhs.raw &= rhs.raw }
    static func |= (lhs: inout Self, rhs: Self) { lhs.raw |= rhs.raw }
    static func ^= (lhs: inout Self, rhs: Self) { lhs.raw ^= rhs.raw }
    static func <<= <RHS: BinaryInteger>(lhs: inout Self, rhs: RHS) { lhs.raw <<= rhs }
    static func >>= <RHS: BinaryInteger>(lhs: inout Self, rhs: RHS) { lhs.raw >>= rhs }
    static prefix func ~ (value: Self) -> Self { Self(~value.raw) }
    static func < (lhs: Self, rhs: Self) -> Bool { lhs.raw < rhs.raw }
}

@Suite struct `Rounding.Shift Tests` {
    @Test func `Signed byte shifts agree with a wider division oracle`() throws {
        let rules: [(Rounding, FloatingPointRoundingRule)] = [
            (.down, .down), (.up, .up), (.zero, .towardZero), (.away, .awayFromZero),
            (.even, .toNearestOrEven), (.nearest(.away), .toNearestOrAwayFromZero),
        ]
        for value in -128...127 {
            for count in 0...12 {
                for (rule, standard) in rules {
                    let expected = Int((Double(value) / Double(1 << count)).rounded(standard))
                    #expect(try Int8(value).shifted.right(by: count, rounding: rule) == Int8(expected))
                }
            }
        }
    }

    @Test func `Exact shifts reject lost bits and extreme counts remain defined`() throws {
        #expect(throws: Rounding.Error.inexact) { try Int8(-3).shifted.right(by: 1, rounding: .exact) }
        #expect(try Int8(-3).shifted.right(by: Int.max, rounding: .even) == 0)
        #expect(try Int8(-3).shifted.right(by: Int.max, rounding: .down) == -1)
        #expect(try UInt8(255).shifted.right(by: UInt.max, rounding: .up) == 1)
        #expect(try Int8(1).shifted.right(by: Int.min) == 0)
    }

    @Test func `Negative counts shift left and exact rejects lost high bits`() throws {
        #expect(try Int8(3).shifted.right(by: -2, rounding: .exact) == 12)
        #expect(try Int8(-64).shifted.right(by: -1, rounding: .exact) == -128)
        #expect(try UInt8(255).shifted.right(by: -1, rounding: .down) == 254)
        #expect(throws: Rounding.Error.inexact) { try UInt8(255).shifted.right(by: -1, rounding: .exact) }
        #expect(throws: Rounding.Error.inexact) { try Int8(64).shifted.right(by: -1, rounding: .exact) }
        #expect(throws: Rounding.Error.inexact) { try Int8(1).shifted.right(by: -8, rounding: .exact) }
        #expect(throws: Rounding.Error.inexact) { try Int8(1).shifted.right(by: Int.min, rounding: .exact) }
        #expect(try Int8(0).shifted.right(by: Int.min, rounding: .exact) == 0)
    }

    @Test
    func `shift down matches standard right shift operator`() throws {
        #expect(try 7.shifted.right(by: 1) == 7 >> 1)
        #expect(try 7.shifted.right(by: 2) == 7 >> 2)
        #expect(try (-7).shifted.right(by: 1) == -7 >> 1)
        #expect(try (-7).shifted.right(by: 2) == -7 >> 2)
    }

    @Test
    func `shift by zero returns original value`() throws {
        #expect(try 42.shifted.right(by: 0) == 42)
        #expect(try (-42).shifted.right(by: 0) == -42)
    }

    @Test
    func `negative shift count means left shift`() throws {
        #expect(try 3.shifted.right(by: -1) == 6)
        #expect(try 3.shifted.right(by: -2) == 12)
    }

    @Test
    func `round down floors toward negative infinity`() throws {
        #expect(try 3.shifted.right(by: 1, rounding: .down) == 1)
        #expect(try 7.shifted.right(by: 2, rounding: .down) == 1)
        #expect(try (-3).shifted.right(by: 1, rounding: .down) == -2)
    }

    @Test
    func `round up ceils toward positive infinity`() throws {
        #expect(try 3.shifted.right(by: 1, rounding: .up) == 2)
        #expect(try 7.shifted.right(by: 2, rounding: .up) == 2)
        #expect(try (-3).shifted.right(by: 1, rounding: .up) == -1)
    }

    @Test
    func `round toward zero truncates`() throws {
        #expect(try 3.shifted.right(by: 1, rounding: .zero) == 1)
        #expect(try (-3).shifted.right(by: 1, rounding: .zero) == -1)
    }

    @Test
    func `Integer shifts round discarded fractions away from zero`() throws {
        #expect(try 3.shifted.right(by: 1, rounding: .away) == 2)
        #expect(try (-3).shifted.right(by: 1, rounding: .away) == -2)
    }

    @Test
    func `nearest or even rounds ties to even`() throws {
        #expect(try 3.shifted.right(by: 1, rounding: .even) == 2)
        #expect(try 5.shifted.right(by: 1, rounding: .even) == 2)
        #expect(try 7.shifted.right(by: 1, rounding: .even) == 4)
    }

    @Test
    func `nearest or up rounds ties up`() throws {
        #expect(try 3.shifted.right(by: 1, rounding: .nearest(.up)) == 2)
        #expect(try 5.shifted.right(by: 1, rounding: .nearest(.up)) == 3)
    }

    @Test
    func `nearest or down rounds ties down`() throws {
        #expect(try 3.shifted.right(by: 1, rounding: .nearest(.down)) == 1)
        #expect(try 5.shifted.right(by: 1, rounding: .nearest(.down)) == 2)
    }

    @Test
    func `nearest or away rounds ties away from zero`() throws {
        #expect(try 3.shifted.right(by: 1, rounding: .nearest(.away)) == 2)
        #expect(try (-3).shifted.right(by: 1, rounding: .nearest(.away)) == -2)
    }

    @Test
    func `nearest or zero rounds ties toward zero`() throws {
        #expect(try 3.shifted.right(by: 1, rounding: .nearest(.zero)) == 1)
        #expect(try (-3).shifted.right(by: 1, rounding: .nearest(.zero)) == -1)
    }

    @Test
    func `non-tie values round to nearest`() throws {
        #expect(try 7.shifted.right(by: 2, rounding: .even) == 2)
        #expect(try 7.shifted.right(by: 2, rounding: .nearest(.up)) == 2)
        #expect(try 7.shifted.right(by: 2, rounding: .nearest(.down)) == 2)
    }

    @Test
    func `Inexact integer shifts select an odd result`() throws {
        #expect(try 4.shifted.right(by: 1, rounding: .odd) == 2)
        #expect(try 3.shifted.right(by: 1, rounding: .odd) == 1)
        #expect(try 6.shifted.right(by: 1, rounding: .odd) == 3)
        #expect(try 5.shifted.right(by: 1, rounding: .odd) == 3)
    }

    @Test
    func `exact shift requires no rounding`() throws {
        #expect(try 4.shifted.right(by: 2, rounding: .exact) == 1)
        #expect(try 8.shifted.right(by: 1, rounding: .exact) == 4)
    }

    @Test
    func `Integer shifts handle counts larger than the storage width`() throws {
        let value: Int8 = 127
        #expect(try value.shifted.right(by: 100, rounding: .down) == 0)
        #expect(try value.shifted.right(by: 100, rounding: .up) == 1)
    }

    @Test
    func `Unsigned integer shifts follow the selected rounding policy`() throws {
        let value: UInt8 = 7
        #expect(try value.shifted.right(by: 1, rounding: .down) == 3)
        #expect(try value.shifted.right(by: 1, rounding: .up) == 4)
    }

    @Test
    func `Integer shifts accept different integer count types`() throws {
        let value = 7
        let countInt8: Int8 = 1
        let countUInt: UInt = 1
        #expect(try value.shifted.right(by: countInt8) == 3)
        #expect(try value.shifted.right(by: countUInt) == 3)
    }

    @Test func `narrow conformers round a shift past their width`() throws {
        #expect(try Stub<Minimal>(1).shifted.right(by: 2, rounding: .nearest(.up)).raw == 0)
        #expect(try Stub<Minimal>(1).shifted.right(by: 2, rounding: .nearest(.away)).raw == 0)
        #expect(try Stub<Two>(1).shifted.right(by: 2, rounding: .nearest(.up)).raw == 0)
    }

    @Test func `conformers of a narrow width agree with scalar rounding`() throws {
        let rules: [Rounding] = [.down, .up, .zero, .away, .odd]
        for rule in rules + Rounding.Nearest.allCases.map(Rounding.nearest) {
            for count in 0...8 {
                let divisor = Double(1 << count)
                for value in -20...20 {
                    let expected = Int(try (Double(value) / divisor).rounding(rule))
                    #expect(try Stub<Minimal>(value).shifted.right(by: count, rounding: rule).raw == expected)
                }
                for value in -2...1 {
                    let expected = Int(try (Double(value) / divisor).rounding(rule))
                    #expect(try Stub<Two>(value).shifted.right(by: count, rounding: rule).raw == expected)
                }
            }
        }
    }
}
