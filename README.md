# Decimal

[![CI](https://github.com/Gabriel-Darbord/pharo-decimal/actions/workflows/ci.yml/badge.svg)](https://github.com/Gabriel-Darbord/pharo-decimal/actions/workflows/ci.yml)
[![Pharo 13 to 15](https://img.shields.io/badge/Pharo-13--15-%23aac9ff.svg)](https://pharo.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Decimal floating-point numbers for Pharo, for money and measures. `0.1` is exactly one tenth, a number keeps the digits that you wrote, and you choose the precision and the rounding.

```smalltalk
'19.99' asDecimal * '1.055' asDecimal roundedTo: 2 mode: #halfEven.   "21.09"
'1.20' asDecimal + 1.   "2.20"
(DecimalContext precision: 50) during: [ 1 asDecimal / 3 ].   "0.33333333333333333333333333333333333333333333333333"
'1E+999999999' asDecimal + 1 > 0.   "true"
```

It follows the [General Decimal Arithmetic](https://speleotrove.com/decimal/decarith.html) specification and the decimal numbers of IEEE 754, as the module `decimal` of Python does:

- All operations of the specification, with their eight roundings and their eight signals.
- Square root, exponential, logarithms and power, right to the last digit, for any precision.
- The formats of 32, 64 and 128 bits, in both encodings.
- Arithmetic and comparison with the integers, fractions and scaled decimals of Pharo.
- Numbers in JSON and STON, read and written with every digit.

It is written in Pharo only, and checked with the official test cases of the specification.

## An invoice in JSON

Most readers of JSON make a `Float` of `19.90`. This one keeps the digits, and so does the text that is written:

```smalltalk
| invoice total |
invoice := DecimalSTONReader fromString:
	'{"lines": [{"count": 3, "price": 19.90}, {"count": 2, "price": 0.15}]}'.
total := (invoice at: 'lines') inject: 0 into: [ :sum :line |
	(line at: 'count') * (line at: 'price') + sum ].
total.   "60.00"
STONJSON toString: (Dictionary with: 'total' -> total).   "'{""total"":60.00}'"
```

There is [a reader for NeoJSON](docs/storage.md#json) too.

## Load it

```smalltalk
Metacello new
	baseline: 'Decimal';
	repository: 'github://Gabriel-Darbord/pharo-decimal:main/src';
	load.
```

It loads in Pharo 13, 14 and 15, and needs nothing else. To choose a group, write `load: 'WithNeoJSON'` instead of `load`:

- `Core` leaves out the pane for the Inspector.
- `WithNeoJSON` adds NeoJSON, at a fixed version, and a reader for it.
- `Tests` adds the tests, and what `WithNeoJSON` adds.

## Read more

- [Amounts of money](docs/money.md): a tax, an invoice, 100 shared among 3.
- [Which number to use](docs/choosing.md): when an integer of cents, a fraction, a scaled decimal or a float is better.
- [The context](docs/context.md): precision, rounding and signals.
- [With the other numbers of Pharo](docs/numbers.md): what `+`, `=`, `<` and `hash` do, and why.
- [Texts, JSON, files and databases](docs/storage.md)
- [The formats of IEEE 754](docs/formats.md)
- [Speed](docs/speed.md)
- [How it is checked](docs/tests.md)

The comment of each class has examples too. The [changelog](CHANGELOG.md) says what is new.

## What it does not cover

- It is not a library for money. It knows no currency and no tax.
- It has no trigonometry. `sin` and the like answer a `Float`.
- A `Float` is refused in arithmetic. Turn it into a decimal number first.

## Licence

MIT. See [LICENSE](LICENSE).
