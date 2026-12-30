# Speed

The table gives the time of one operation in nanoseconds. Lower is better.

| Operation | Digits | Decimal | ScaledDecimal | Fraction | Float | Python, in C | Python, in Python |
| --- | --- | --- | --- | --- | --- | --- | --- |
| add | 6 | 110 | 130 | 56 | 3 | 45 | 2049 |
| subtract | 6 | 110 | 140 | 76 | 2 | 45 | 2432 |
| multiply | 6 | 96 | 130 | 61 | 2 | 34 | 1450 |
| divide | 6 | 700 | 210 | 130 | 3 | 62 | 2677 |
| less | 6 | 27 | 44 | 11 | 2 | 20 | 444 |
| equal | 6 | 29 | 45 | 10 | 2 | 19 | 486 |
| hash | 6 | 140 | 13 | 13 | 24 | 15 | 1420 |
| round | 6 | 270 | 410 | 250 | 250 | 96 | 1288 |
| print | 6 | 310 | 340 | 270 | 530 | 36 | 276 |
| read | 6 | 700 | 730 | - | 530 | 120 | 904 |
| add | 34 | 1310 | 6750 | 5630 | - | 58 | 3405 |
| subtract | 34 | 1560 | 6500 | 5750 | - | 61 | 3728 |
| multiply | 34 | 1470 | 8000 | 7500 | - | 58 | 2579 |
| divide | 34 | 2500 | 7380 | 6880 | - | 139 | 2942 |
| less | 34 | 300 | 770 | 350 | - | 20 | 459 |
| equal | 34 | 310 | 810 | 390 | - | 20 | 692 |
| hash | 34 | 1840 | 470 | 470 | - | 14 | 1846 |
| round | 34 | 2130 | 8000 | 6750 | - | 99 | 3046 |
| print | 34 | 1690 | 3500 | 2440 | - | 95 | 299 |
| read | 34 | 2880 | 7250 | - | 4750 | 337 | 1134 |

## What the table shows

- With the few digits of an amount of money, a `Decimal` is about as fast as a `ScaledDecimal`. A `Float` is much faster, because the processor computes with it, but it does not hold most amounts exactly.
- With 34 digits, a `Decimal` takes a third to a fifth of the time of a `ScaledDecimal` to compute. A `ScaledDecimal` is a fraction, and a fraction must be reduced after each operation.
- To divide is the slow operation with few digits, because the result of `1234.56 / 1.055` has 34 digits. A `ScaledDecimal` only keeps the two integers of the fraction, and divides later, when it is printed.
- The module `decimal` of Python is written in C, and it is faster than this library. The same module written in Python is slower.

## Division

Short numbers are divided as one does by hand, but with a group of digits at each step. Each step computes with small integers, and only the end of the work needs a large one. This is so when the first number has at most 18 digits, the second at most 12, and the precision is at most 72. Other numbers are divided once, as large integers.

Before, all numbers were divided in this second way. The table gives the time of one division before and after, in nanoseconds, in the same run:

| Division | Precision | Before | After | ScaledDecimal |
| --- | --- | --- | --- | --- |
| `1234.56 / 1.055` | 34 | 1940 | 700 | 210 |
| `1234.56 / 1.055` | 16 | 1340 | 230 | 210 |
| `1234.56 / 1.055` | 8 | 230 | 270 | 210 |
| `100 / 4` | 34 | 1810 | 300 | 34 |
| 34 digits by 34 digits | 34 | 2560 | 2630 | 7380 |

A smaller precision still makes a division faster, when fewer digits are enough.

## How it was measured

- `DecimalBenchmark new run`, in the package `Decimal-Tests`, gives the first four columns. `python scripts/benchmark.py` gives the last two. Both use the same numbers: `1234.56` and `1.055`, then `1234567890.123456789012345678901234` and `9.876543210987654321098765432109876`.
- Each operation is repeated for about a twentieth of a second. This is done fifteen times, and the shortest time counts. The time of the empty loop is taken off.
- The precision is 34 digits. `round` rounds the first number to two decimals. `hash`, `print` and `read` use the first number only.
- The times are those of Pharo 14 and Python 3.14.5 on one computer with Windows, on which other programs were running. Another run gave times up to twice as long, for all the columns of Pharo together. So compare the columns with each other, and do not take the numbers as those of your computer.

## Very large numbers

A number with an exponent of a billion takes no more time than another one. No row of zeros is made for it:

```smalltalk
'1E+999999999' asDecimal + 1.
```
