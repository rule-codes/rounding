extension Rounding {
    /// The parity of the integral part that a rounding rule rounds from.
    public enum Parity: Sendable, Hashable, CaseIterable { case even, odd }
}

#if !hasFeature(Embedded)
    extension Rounding.Parity: Swift::Codable {}
#endif
