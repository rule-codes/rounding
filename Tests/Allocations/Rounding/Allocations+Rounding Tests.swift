#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Rounding
    import Testing

    extension Allocations {
        @Test
        func `Rounding.init(_:)`() {
            Self.record("Rounding.init(_:)", expected: 0) {
                Benchmark.consume(Rounding(FloatingPointRoundingRule.toNearestOrAwayFromZero))
            }
        }

        @Test
        func `Rounding.increments(sign:parity:fraction:)`() {
            Self.record("Rounding.increments(sign:parity:fraction:)", expected: 0) {
                Benchmark.consume(Result { () throws(Rounding.Error) in try Rounding.even.increments(sign: .minus, parity: .odd, fraction: .equal) })
            }
        }
    }
#endif
