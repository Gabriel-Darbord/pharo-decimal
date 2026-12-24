# The context

A `DecimalContext` says how an operation makes its result:

- `precision`: how many digits a result has at most. The first context has 34.
- `rounding`: how the digits that do not fit are rounded. The first context has `#halfEven`.
- `maximumExponent` and `minimumExponent`: the limits of the exponent.
- `clamp`: whether the exponent must also fit the formats of IEEE 754.
- `traps`: which signals raise an error.

The context also remembers which signals were given.

```smalltalk
(DecimalContext precision: 5) during: [ 1 asDecimal / 3 ].   "0.33333"
(DecimalContext precision: 5 rounding: #up) during: [ 1 asDecimal / 3 ].   "0.33334"
```

To make a number from a text does not use the precision. `asDecimal` keeps all the digits. Only operations round:

```smalltalk
(DecimalContext precision: 3) during: [ '1.23456' asDecimal ].   "1.23456"
(DecimalContext precision: 3) during: [ '1.23456' asDecimal + 0 ].   "1.23"
```

## Where the context comes from

- `during:` runs a block with a copy of the context, and gives the copy to the block. When the block ends, the process has its former context again.
- Each process has its own context. A new process begins with `DecimalContext default`. It does not take the one of the process that forked it. Give it the context in the block: `[ context during: [ ... ] ] fork`.
- Each operation also takes a context as its last argument, as in `add:in:` and `divide:in:`. Then the one of the process is not used.

```smalltalk
1 asDecimal divide: 3 in: (DecimalContext precision: 5).   "0.33333"
```

`DecimalContext default: aContext` changes what new processes begin with. A library should not do this, because it changes the results of all others. It should use `during:`.

## Signals and errors

An operation can give eight signals. A new context raises an error for the first three.

| Signal | Error | When | Result if no error is raised |
| --- | --- | --- | --- |
| `#invalidOperation` | `DecimalInvalidOperation` | The operation has no result. | NaN |
| `#divisionByZero` | `DecimalDivisionByZero` | A number is divided by zero. | an infinity |
| `#overflow` | `DecimalOverflow` | The result is too large. | an infinity or the largest number |
| `#underflow` | `DecimalUnderflow` | The result is subnormal and not exact. | the rounded number |
| `#subnormal` | `DecimalSubnormal` | The result is below the smallest normal number. | the number |
| `#inexact` | `DecimalInexact` | Digits that are not zero were discarded. | the rounded number |
| `#rounded` | `DecimalRounded` | Digits were discarded, zeros included. | the rounded number |
| `#clamped` | `DecimalClamped` | The exponent was changed to fit. | the same value |

`DecimalDivisionByZero` is a `ZeroDivide`, and the others are a `DecimalError`. All are an `ArithmeticError`.

```smalltalk
1 asDecimal / 0.   "raises DecimalDivisionByZero"
[ 1 asDecimal / 0 ] on: ZeroDivide do: [ :error | error resume ].   "Infinity"
(DecimalContext new ignore: #divisionByZero) during: [ 1 asDecimal / 0 ].   "Infinity"
(DecimalContext precision: 5) during: [ :context | 1 asDecimal / 3. context signals ].   "#(#inexact #rounded)"
```

`resume` goes on with the result of the table. `resume:` goes on with another number.

The context decides only when the decimal number is asked. With another number on the left, Pharo can raise its own `ZeroDivide` before that, as for `1 / 0 asDecimal`. [The page about the other numbers](numbers.md#when-the-other-number-is-on-the-left) says when. `1 asDecimal / 0` always asks the context.

## Ready-made contexts

- `DecimalContext new`: 34 digits.
- `DecimalContext basicDefault`: 9 digits, `#halfUp`, and errors for most signals, as the specification describes it.
- `DecimalContext extendedDefault: 9`: no error for any signal, as IEEE 754 asks.
- `DecimalContext decimal32`, `decimal64`, `decimal128`: those of [the formats of IEEE 754](formats.md).
