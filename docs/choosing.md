# Which number to use

A decimal number is not always the best choice. Pharo has other numbers, which are smaller or faster.

| What you need | Use |
| --- | --- |
| Amounts of one currency that are only added, compared and multiplied by integers | an `Integer` of cents |
| Exact results of any division, however many digits they need | a `Fraction` |
| Exact results, printed with a fixed number of decimals | a `ScaledDecimal` |
| Measures from an instrument, physics, graphics, statistics, trigonometry | a `Float` |
| Amounts with rates, taxes or several numbers of decimals; numbers whose digits a person wrote; a rounding that a law gives; exchange with a database, a file or another language that has decimal numbers | a `Decimal` |

## An integer of cents

It is the fastest, it is exact, and every database stores it. But the number does not know that it counts cents. Each multiplication by a rate needs a division and a rounding that you write yourself, and a price of 0.0125 has no place in it.

## A fraction

It never rounds. `1/3 + (1/3) + (1/3)` is 1. But the numerator and the denominator can grow with each operation, and then each operation takes longer. At the end, someone still has to choose a number of decimals.

## A scaled decimal

It is a fraction that also has a number of decimals to print. So what it prints is not always its value:

```smalltalk
| third |
third := 1.00s2 / 3.
third.   "0.33s2"
third * 3 = 1.   "true"
third = 0.33s2.   "false"
```

This is what you want when results must stay exact and the text is only for reading. It is not what you want on an invoice, where the number that is printed must be the number that is added.

A decimal number is what it prints:

```smalltalk
| third |
third := 1 asDecimal / 3 roundedTo: 2.
third.   "0.33"
third * 3.   "0.99"
```

## A float

The processor computes with it, so it is much faster than all others: see [the times](speed.md). It has about 16 digits, and it holds fractions of powers of two exactly, but not `0.1`. When the numbers come from a measure, their error is larger than that one, and a float is right.

```smalltalk
0.1 + 0.2 = 0.3.   "false"
'0.1' asDecimal + '0.2' asDecimal = '0.3' asDecimal.   "true"
```

## What a decimal number does not do

- It rounds. One third times three is 0.999…, with as many digits as the precision. The signal `#inexact` tells you.
- It is not a class for money: it has no currency.
- It has no trigonometry of its own.
