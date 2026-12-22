extension Swift::BinaryInteger {

    @inlinable
    public var shifted: Rounding.Shift<Self> {
        Rounding.Shift(self)
    }
}
