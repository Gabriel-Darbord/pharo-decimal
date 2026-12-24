# Speed

The table gives the time of one operation in nanoseconds. Lower is better.

| Operation | Digits | Decimal | ScaledDecimal | Fraction | Float | Python, in C | Python, in Python |
| --- | --- | --- | --- | --- | --- | --- | --- |
| add | 6 | 290 | 300 | 130 | 6 | 156 | 4307 |
| subtract | 6 | 310 | 430 | 200 | 10 | 116 | 6447 |
| multiply | 6 | 400 | 330 | 140 | 5 | 100 | 3739 |
| divide | 6 | 4380 | 360 | 200 | 13 | 184 | 8578 |
| less | 6 | 64 | 190 | 33 | 5 | 61 | 1170 |
| equal | 6 | 68 | 120 | 20 | 6 | 45 | 1188 |
| hash | 6 | 320 | 19 | 26 | 86 | 34 | 3450 |
| round | 6 | 670 | 840 | 310 | 470 | 240 | 4746 |
| print | 6 | 590 | 780 | 670 | 1250 | 121 | 695 |
| read | 6 | 1530 | 1280 | - | 1130 | 343 | 2180 |
| add | 34 | 2690 | 14000 | 13000 | - | 137 | 11777 |
| subtract | 34 | 3380 | 14500 | 15500 | - | 155 | 14030 |
| multiply | 34 | 4000 | 19000 | 16000 | - | 156 | 9291 |
| divide | 34 | 5880 | 18000 | 15000 | - | 377 | 8773 |
| less | 34 | 710 | 1560 | 670 | - | 85 | 1098 |
| equal | 34 | 560 | 1470 | 700 | - | 42 | 929 |
| hash | 34 | 3690 | 810 | 890 | - | 40 | 4047 |
| round | 34 | 4880 | 16750 | 14750 | - | 222 | 10014 |
| print | 34 | 3130 | 7250 | 4750 | - | 213 | 700 |
| read | 34 | 5630 | 14250 | - | 8500 | 930 | 2348 |

## What the table shows

- With the few digits of an amount of money, a `Decimal` is about as fast as a `ScaledDecimal`. A `Float` is much faster, because the processor computes with it, but it does not hold most amounts exactly.
- With 34 digits, a `Decimal` takes a third to a fifth of the time of a `ScaledDecimal` to compute. A `ScaledDecimal` is a fraction, and a fraction must be reduced after each operation.
- To divide is the slow operation with few digits. The result of `1234.56 / 1.055` has 34 digits, so it needs large integers. A `ScaledDecimal` only keeps the two integers of the fraction, and divides later, when it is printed. When fewer digits are enough, a context with a smaller precision makes the division faster. With a precision of 8 digits, all its steps fit in small integers, and it takes about a tenth of the time.
- The module `decimal` of Python is written in C, and it is faster than this library. The same module written in Python is slower.

## How it was measured

- `DecimalBenchmark new run`, in the package `Decimal-Tests`, gives the first four columns. `python scripts/benchmark.py` gives the last two. Both use the same numbers: `1234.56` and `1.055`, then `1234567890.123456789012345678901234` and `9.876543210987654321098765432109876`.
- Each operation is repeated for about a twentieth of a second. This is done fifteen times, and the shortest time counts. The time of the empty loop is taken off.
- The precision is 34 digits. `round` rounds the first number to two decimals. `hash`, `print` and `read` use the first number only.
- The times are those of Pharo 14 and Python 3.14.5 on one computer with Windows, on which other programs were running. Another run gave times up to one and a half times as long, for all the columns of Pharo together. So compare the columns with each other, and do not take the numbers as those of your computer.

## Very large numbers

A number with an exponent of a billion takes no more time than another one. No row of zeros is made for it:

```smalltalk
'1E+999999999' asDecimal + 1.
```
