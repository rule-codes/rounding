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
        @Test
        func `Rounding.Shift.right(by:rounding:) of a machine integer is inline`() {
            Self.record("Rounding.Shift.right(by:rounding:)", expected: 0) {
                do throws(Rounding.Error) {
                    Benchmark.consume(try Int.max.shifted.right(by: 3 as Int))
                } catch {
                    Issue.record(error)
                }
            }
        }
    }
#endif
