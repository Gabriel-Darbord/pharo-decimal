# Amounts of money

This library has no class for money, for currencies or for taxes. It gives the numbers that such a class needs. This page shows three usual computations. `DecimalMoneyTest` runs them too.

Always make the numbers from a text, or from an integer. A `Float` such as `19.99` is not exactly 19.99, so arithmetic with it is refused.

## A tax

The product is exact, because 34 digits are more than it needs. It is rounded once, at the end, and you say how.

```smalltalk
| price tax |
price := '19.99' asDecimal.
price * '0.055' asDecimal.   "1.09945"
tax := price * '0.055' asDecimal roundedTo: 2 mode: #halfUp.
tax.   "1.10"
price + tax.   "21.09"
```

The law or the contract says which rounding to use. The usual ones are `#halfUp`, which rounds a half away from zero, and `#halfEven`, which rounds a half to the even digit. `DecimalRounding modes` answers all eight names.

## An invoice whose lines give its sum

A reader of the invoice adds the amounts that are printed. So round each line, and add the rounded lines:

```smalltalk
| lines rounded |
lines := {
	3 * '0.335' asDecimal.
	1 * '7.055' asDecimal.
	2 * '1.115' asDecimal }.
rounded := lines collect: [ :each | each roundedTo: 2 mode: #halfUp ].
rounded first.   "1.01"
rounded sum.   "10.30"
lines sum roundedTo: 2 mode: #halfUp.   "10.29"
```

The last number is the rounded sum of the exact lines. It is nearer to the exact sum, but it is not the sum of what the invoice shows. Some countries accept one of the two only. The library does not decide this for you.

## 100 shared among 3

A third of 100.00 has no end in decimal digits. If each part is rounded alone, their sum is 99.99. So share the units of the last digit, and give the rest to the first ones:

```smalltalk
| amount units parts |
amount := '100.00' asDecimal.
units := (amount scaleB: 2) asInteger.
units.   "10000"
parts := (1 to: 3) collect: [ :index | (units // 3 + (index <= (units \\ 3)) asBit) asDecimal scaleB: -2 ].
parts first.   "33.34"
parts last.   "33.33"
parts sum.   "100.00"
```

## When no digit may be lost

Trap the signal `#inexact`. Then an operation whose result is not exact raises an error, and does not go on with a rounded number:

```smalltalk
(DecimalContext new trap: #inexact) during: [ '100.00' asDecimal * '1.055' asDecimal ].   "105.50000"
(DecimalContext new trap: #inexact) during: [ '100.00' asDecimal / 3 ].   "raises DecimalInexact"
```
