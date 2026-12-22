# rounding

Use this package when a value has to be rounded to an integer under a policy chosen as a value: one that can be stored, compared or encoded, that covers ties toward either infinity, round-to-odd and an exact mode that refuses to round, and that fails rather than passing NaN or infinity through.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/rounding", branch: "main")`
- `.product(name: "Rounding", package: "rounding")`

## Products

- `Rounding` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Rounding

- `Rounding` (enum)
- `Rounding.Direction` (enum)
- `Rounding.Error` (enum)
- `Rounding.Nearest` (enum)
- `Rounding.Shift` (struct)
