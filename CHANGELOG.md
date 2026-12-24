# Changelog

## Unreleased

- Decimal numbers with their digits, exponent and sign, the infinities, and the
  quiet and signaling NaN with a payload. They are read from a text and written
  in scientific and engineering notation.
- A context for each process, with a precision, one of eight roundings, limits
  for the exponent, and a choice for each signal: raise an error or remember it.
- The operations of the General Decimal Arithmetic specification: arithmetic,
  fused multiply-add, remainders, comparison and total order, quantize, logical
  operations, shift and rotate, and the next number up or down.
- Square root, exponential, natural and decimal logarithm, and power. Their results
  are right to the last digit, for any precision.
- The formats of IEEE 754 with 32, 64 and 128 bits, to bytes and back, with
  packed decimal digits or with a binary integer, and in both orders of bytes.
- Decimal numbers work with the integers, fractions and scaled decimals of Pharo:
  the exact result is rounded once. Comparison with floats is exact, and
  arithmetic with them is refused. Equal numbers have the same hash.
- `floor`, `rounded`, `//`, `roundTo:`, `sqrt` and the other messages that numbers
  understand in Pharo.
