# Texts, files and databases

## From a text and back

`asDecimal` reads a text, and `printString` writes it. No digit is lost in either direction, zeros at the end included.

```smalltalk
'1.20' asDecimal printString.   "'1.20'"
'1.2E+3' asDecimal printString.   "'1.2E+3'"
'1,20' asDecimal.   "raises DecimalInvalidOperation"
```

The text has an exponent when the number has zeros that are not digits of it, and when it is very small. When the reader of the file does not know exponents, ask for a number of decimals:

```smalltalk
'1.2E+3' asDecimal printShowingDecimalPlaces: 2.   "'1200.00'"
```

This message rounds a half away from zero. Round the number before, when another rounding is needed.

To read a number inside a longer text, use a `DecimalReader`. It leaves the rest in the stream:

```smalltalk
(DecimalReader on: '12.50 EUR' readStream) next.   "12.50"
```

A text with other separators, such as `1.234,56`, must be changed first. The library cannot guess whether a comma stands for the decimals or for the thousands:

```smalltalk
((('1.234,56' copyWithout: $.) copyReplaceAll: ',' with: '.')) asDecimal.   "1234.56"
```

## A file with columns

Read the column as a text, then send `asDecimal`. With NeoCSV, for example, `addField: #price: converter: [ :text | text asDecimal ]` does this. Do not use a converter that makes a `Float` first.

## JSON

JSON writes a number in decimal digits, but most readers make a `Float` of it. STON does so already when it writes: it writes the nearest `Float` of a decimal number, so digits are lost, and so are zeros at the end.

```smalltalk
STON toString: '0.1234567890123456789' asDecimal.   "'0.12345678901234568'"
STON toString: '19.990' asDecimal.   "'19.99'"
```

So give STON the text of the number, and not the number. For other writers of JSON, do the same when both sides can agree on it:

```smalltalk
| text |
text := STON toString: '19.990' asDecimal printString.
(STON fromString: text) asDecimal.   "19.990"
```

An infinity and a NaN have no place in JSON.

## A column of a database

What to do depends on what the driver answers for a column `NUMERIC(p, s)` or `DECIMAL(p, s)`:

- A text: send `asDecimal`.
- A `ScaledDecimal`: send `asDecimalWithScale`, which keeps the number of decimals. `asDecimal` answers the same number, but it is made from the fraction.
- A `Float`: the digits may be lost already. Ask the driver for a text, for instance with a `CAST` in the query.
- An `Integer` of cents: send `asDecimal`, then `scaleB: -2`.

```smalltalk
19.90s2 asDecimalWithScale.   "19.90"
1990 asDecimal scaleB: -2.   "19.90"
('19.90' asDecimal scaleB: 2) asInteger.   "1990"
```

To write, round the number to the decimals of the column first. Then the database has nothing to round, and the number in memory is the number that is stored. A context that traps `#inexact` refuses a number with too many decimals:

```smalltalk
'19.9' asDecimal roundedTo: 2.   "19.90"
(DecimalContext new trap: #inexact) during: [ '19.999' asDecimal roundedTo: 2 ].   "raises DecimalInexact"
```

Then give the driver the text of the number, or `asScaledDecimal` when it knows this class.

```smalltalk
'19.90' asDecimal asScaledDecimal.   "19.90s2"
```

MongoDB and some other databases store the 128 bits of IEEE 754 themselves. See [the formats of IEEE 754](formats.md).
