# Texts, JSON, files and databases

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

JSON writes a number in decimal digits, but most readers make a `Float` of it. The two readers here make a `Decimal`, with all its digits and the zeros at its end. Each one extends a reader that you may know already:

| Library | Read | Write |
| --- | --- | --- |
| STON, which is part of Pharo | `DecimalSTONReader` | `STONJSON` |
| [NeoJSON](https://github.com/svenvc/NeoJSON), with the group `WithNeoJSON` | `DecimalNeoJSONReader` | `NeoJSONWriter` |

This reads an invoice, adds it up, and writes it with its total:

```smalltalk
| invoice net total json |
invoice := DecimalSTONReader fromString: '{
	"number": "2026-17",
	"taxRate": 0.055,
	"lines": [
		{ "count": 3, "price": 19.90 },
		{ "count": 2, "price": 0.15 } ] }'.
net := (invoice at: 'lines') inject: 0 into: [ :sum :line |
	(line at: 'count') * (line at: 'price') + sum ].
net.   "60.00"
total := net + (net * (invoice at: 'taxRate') roundedTo: 2 mode: #halfUp).
total.   "63.30"
invoice at: 'total' put: total.
json := STONJSON toString: invoice.
(DecimalSTONReader fromString: json) at: 'total'.   "63.30"
STONJSON toString: { net. total }.   "'[60.00,63.30]'"
```

With NeoJSON, only the names of the classes change. The mappings of NeoJSON work with this reader too:

```smalltalk
| prices |
prices := DecimalNeoJSONReader fromString: '[19.90, 0.1234567890123456789]'.
prices sum.   "20.0234567890123456789"
NeoJSONWriter toString: prices.   "'[19.90,0.1234567890123456789]'"
```

### What is read

- A number with a point or an exponent becomes a `Decimal`. The precision of the context does not matter: no digit is rounded.
- A number without them stays an integer. So the total `60` is an `Integer`, and `60.00` is a `Decimal`. Send `asDecimal` when you need a `Decimal` in both cases.
- A large exponent makes no row of zeros: `1E999999999` takes no more memory than `1E9`. `DecimalSTONReader` reads it, and refuses an exponent with more than 18 digits. `DecimalNeoJSONReader` refuses an exponent beyond those of a `Float`, below -1022 or above 1023, because NeoJSON does.

For all other texts, a reader accepts and refuses what the one that it extends does.

Only these two classes give decimal numbers. `STON fromString:`, `STONJSON fromString:` and `NeoJSONReader` still answer a `Float`, so other code in the image reads what it did before:

```smalltalk
(STONJSON fromString: '19.990') class = 19.99 class.   "true"
```

### What is written

- All digits are written, and the zeros at the end. A number whose text has an exponent, such as `1.2E+3`, is written so. This is valid in JSON.
- A `Decimal` without decimals, such as `60`, is written without a point. It is an integer for who reads it.
- JSON has no NaN and no infinity. Writing one raises an error. It is not written as `null`, because a missing amount and a wrong computation are not the same.

```smalltalk
STONJSON toString: Decimal infinity.   "raises STONWriterError"
NeoJSONWriter toString: Decimal nan.   "raises Error"
```

When the reader on the other side makes a `Float` of each number, agree on a text: write `printString`, and send `asDecimal` to what you read.

## STON

STON saves the text of a decimal number, and reads it again with the same digits and zeros. NaN and the infinities are saved too.

```smalltalk
STON toString: '19.990' asDecimal.   "'Decimal[''19.990'']'"
STON fromString: (STON toString: '19.990' asDecimal).   "19.990"
STON fromString: (STON toString: Decimal infinity).   "Infinity"
```

To read a file in STON, use `STON` and not `DecimalSTONReader`, which makes a `Decimal` of every number with a point.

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
