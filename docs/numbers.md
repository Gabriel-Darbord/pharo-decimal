# With the other numbers of Pharo

A decimal number is a `Number`. It works with integers, fractions and scaled decimals, on both sides of an operator. Three cases need care [when the other number is on the left](#when-the-other-number-is-on-the-left).

| Other number | `+` `-` `*` `/` | `=` | `<` `<=` `>` `>=` | `hash` |
| --- | --- | --- | --- | --- |
| `Integer` | a `Decimal`: the exact result, rounded once as the context asks | compares the exact values | compares the exact values | the same as that of an equal integer |
| `Fraction` | the same | the same | the same | the same as that of an equal fraction |
| `ScaledDecimal` | the same | the same | the same | the same as that of an equal scaled decimal |
| `Float` | an error, which says to send `asDecimal` first | compares the exact values | compares the exact values | the same as that of an equal float |

## The reasons

**The result of an operation is a `Decimal`.** Who has a decimal number wants to know the digits and the rounding. A `Fraction` as result would lose the context, and would grow with each operation.

**The exact result is rounded once.** One third has no decimal digits that are exactly it. If it was rounded before the addition, the sum would be rounded twice, and its last digit could be wrong.

```smalltalk
1 + '0.5' asDecimal.   "1.5"
(1/3) + '0.5' asDecimal.   "0.8333333333333333333333333333333333"
'1.10' asDecimal * 1.5s2.   "1.65"
```

**A `Float` is refused in arithmetic.** `0.1` is a fraction of a power of two, near one tenth. Its exact value has 55 digits. In a computation with decimal numbers this is nearly always a mistake, and it does not show at once. So you say what you want: the exact value, or the digits that Pharo prints.

```smalltalk
'0.5' asDecimal + 0.1.   "raises Error"
0.1 asDecimal.   "0.1000000000000000055511151231257827021181583404541015625"
0.1 printString asDecimal.   "0.1"
```

Python refuses it too.

**A `Float` is accepted in a comparison.** A comparison has an exact answer, and nothing is rounded. Collections compare all sorts of objects, and must not get an error.

```smalltalk
'0.5' asDecimal = 0.5.   "true"
'0.1' asDecimal = 0.1.   "false"
'0.1' asDecimal < 0.1.   "true"
```

**Equal numbers have the same hash.** So a decimal number is found in a `Set` or a `Dictionary` by an equal integer, and the other way round. The zeros at the end do not count.

```smalltalk
'1.00' asDecimal = 1.   "true"
(Set with: '1.00' asDecimal) includes: 1.   "true"
'1.20' asDecimal hash = (6/5) hash.   "true"
```

There are two exceptions. A number whose first digit is more than 100,000 places away from the point has a hash of its own, because to build the integer would take too much time and memory. It is still equal to that integer. And in Pharo itself, some equal scaled decimals, floats and integers with many digits have different hashes. A decimal number has the hash of the integer or of the fraction.

**`=` compares the values, not the digits.** `1.20 = 1.2` is true. To know whether the digits are the same too, use `compareTotal:`, or `sameQuantum:` for the exponent.

**A NaN is equal to nothing, itself included.** To ask whether it is less than a number is an invalid operation, also on the side of a `Float nan`.

## Where Pharo and the specification differ

The messages of the specification follow the specification. The messages that every number of Pharo understands follow Pharo, as long as they do not contradict it.

| Message | What it does here | Why |
| --- | --- | --- |
| `rounded` | A half goes away from zero, and the answer is an `Integer`. | All numbers of Pharo do so. |
| `roundedTo:` | Rounds as the context says, `#halfEven` at first. | It is the `quantize` of the specification. |
| `//` and `\\` | Answer the exact quotient below, as an `Integer`, and its remainder, which has the sign of the divisor. The decimal number must be [on the left](#when-the-other-number-is-on-the-left). | All numbers of Pharo do so. |
| `divideInteger:` and `remainder:` | Cut the quotient towards zero. The remainder has the sign of the first number. The quotient must fit the precision. | It is the specification. |
| `0 raisedTo: 0` | An invalid operation. Pharo answers 1 for an integer. | It is the specification. |
| `1 asDecimal / 0` | `DecimalDivisionByZero`, a `ZeroDivide` with a result. | It is both. |
| `sqrt` of a negative number | An invalid operation, and never a complex number. | It is the specification. |
| `negated` and `abs` | Round to the precision of the context. `copyNegate` and `copyAbs` do not. | It is the specification. |
| `max:` and `min:` | With a decimal number or an integer as the argument, round the answer to the precision of the context. With another argument, or with another number on the left, answer one of the two numbers, unchanged. | The first is the specification, the second is Pharo. |
| `sin`, `cos` and the other functions of trigonometry | Answer a `Float`. | The specification does not have them. |

```smalltalk
'2.5' asDecimal rounded.   "3"
'2.5' asDecimal roundedTo: 0.   "2"
-7 asDecimal \\ 2.   "1"
-7 asDecimal remainder: 2.   "-1"
0 asDecimal raisedTo: 0.   "raises DecimalInvalidOperation"
```

## When the other number is on the left

The library only adds methods to the classes of Pharo, and changes none. So an integer, a fraction or a scaled decimal on the left side decides by itself in three cases.

**A power.** `2 raisedTo: '0.5' asDecimal` raises an error, because an integer computes this power with floats. Convert the integer first:

```smalltalk
2 asDecimal raisedTo: '0.5' asDecimal.   "1.414213562373095048801688724209698"
```

**A quotient with more digits than the precision.** `//`, `\\`, `quo:` and `rem:` compute in several steps, and a step can round to the precision of the context. Then the answer is wrong, and no error tells it. The remainder can even be larger than the divisor. With an integer on the left, only `quo:` is always exact.

```smalltalk
(10 raisedTo: 40) \\ 3 asDecimal.   "0"
((10 raisedTo: 40) + (1/2)) \\ 3 asDecimal.   "1000000.5"
```

The right remainders are 1 and 1.5. Convert the integer to a decimal number. For a fraction or a scaled decimal, convert the decimal number to a fraction instead, because `asDecimal` can round a fraction:

```smalltalk
(10 raisedTo: 40) asDecimal \\ 3 asDecimal.   "1"
((10 raisedTo: 40) + (1/2)) \\ 3 asDecimal asFraction.   "(3/2)"
```

**A division by zero.** Some numbers look for a zero before they ask the decimal number. Then they raise the `ZeroDivide` of Pharo. The context does not decide about this error and does not remember a signal, and there is no infinity to go on with after `resume`. It depends on the number and on the message:

| On the left | `/` | `quo:` `rem:` | `//` `\\` |
| --- | --- | --- | --- |
| a `SmallInteger`, or a scaled decimal with such a value | `ZeroDivide` of Pharo | `ZeroDivide` of Pharo | `ZeroDivide` of Pharo |
| a larger integer | the context decides | the context decides | `ZeroDivide` of Pharo |
| a fraction, or another scaled decimal | the context decides | always an error | always an error |

In the last row, the context decides about the division. But when it raises no error, the quotient is an infinity, and to make an integer of it is an error.

Convert the number on the left, and the context decides in all these cases:

```smalltalk
1 / 0 asDecimal.   "raises ZeroDivide"
(DecimalContext extendedDefault: 9) during: [ 1 / 0 asDecimal ].   "raises ZeroDivide"
(DecimalContext extendedDefault: 9) during: [ (2 raisedTo: 100) / 0 asDecimal ].   "Infinity"
(DecimalContext extendedDefault: 9) during: [ 1 asDecimal / 0 asDecimal ].   "Infinity"
```

## To convert

| From | Message | Result |
| --- | --- | --- |
| `Integer` | `asDecimal` | all the digits |
| `Fraction` | `asDecimal` | rounded as the context asks |
| `ScaledDecimal` | `asDecimal` | the fraction, rounded as the context asks |
| `ScaledDecimal` | `asDecimalWithScale` | with as many decimals as its scale |
| `Float` | `asDecimal` | the exact value, with all its digits |
| `Decimal` | `asFraction` | the exact integer or fraction |
| `Decimal` | `asFloat` | the nearest float |
| `Decimal` | `asScaledDecimal` | the exact value, with as many decimals |
| `Decimal` | `truncated`, `floor`, `ceiling`, `rounded` | an integer |

Each `asDecimal` has a form `asDecimalIn:` that takes a context.

A message that answers an integer, a fraction or a scaled decimal with more than 100,000 digits raises an error instead: `'1E+999999999' asDecimal truncated` would fill the memory. For `asScaledDecimal`, the decimals of a zero count too.
