# The formats of IEEE 754

IEEE 754 stores a decimal number in 32, 64 or 128 bits.

| Bits | Digits | Largest exponent | Smallest exponent |
| --- | --- | --- | --- |
| 32 | 7 | 96 | -95 |
| 64 | 16 | 384 | -383 |
| 128 | 34 | 6144 | -6143 |

The exponent is the one of scientific notation: 1.5E+96 has 96.

There are two encodings of the digits:

- `DecimalFormat packed: 128` keeps three digits in ten bits. The standard calls it DPD. IBM uses it.
- `DecimalFormat binary: 128` keeps all the digits as one binary integer. The standard calls it BID. Intel and MongoDB use it.

**The bytes do not say which encoding they have.** The one who writes and the one who reads must agree on it, and on the order of the bytes. The first byte has the sign, unless you ask for `littleEndian`, the order that most processors and MongoDB use.

```smalltalk
| format bytes |
format := (DecimalFormat binary: 128) littleEndian.
bytes := format encode: '19.99' asDecimal.
bytes hex.   "'cf070000000000000000000000003c30'"
format decode: bytes.   "19.99"
```

The zeros at the end are kept: `1.20` and `1.2` have different bytes. The sign of zero, the infinities, and the payload of a NaN are kept too.

## Numbers that do not fit

A number with too many digits, or with an exponent out of the limits, is rounded in the way of the context of the process. Its signals are raised or remembered there. Trap `#inexact` to refuse such a number:

```smalltalk
(DecimalFormat packed: 32) decode: ((DecimalFormat packed: 32) encode: '1.23456789' asDecimal).   "1.234568"
(DecimalContext new trap: #inexact) during: [ (DecimalFormat packed: 32) encode: '1.23456789' asDecimal ].   "raises DecimalInexact"
```

To compute as a program with one of these formats does, use its context. `DecimalContext decimal32`, `decimal64` and `decimal128` have its precision and its limits, and raise no error:

```smalltalk
DecimalContext decimal64 during: [ 2 asDecimal / 3 ].   "0.6666666666666667"
```

## Bytes that no program should write

Some bytes stand for the same number as others. The standard calls them not canonical. They are read as the standard asks, and they are never written. So bytes that are read and written again can change, but the number does not.
