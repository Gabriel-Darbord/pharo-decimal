"""Measure the operations of DecimalBenchmark in Python, with the same operands.

    python scripts/benchmark.py

prints a table in Markdown, in nanoseconds for one operation. `decimal` is the
module written in C, `_pydecimal` is the same module written in Python. As in
DecimalBenchmark, the shortest of fifteen runs counts, and the time of the loop
alone is taken off.
"""

import _decimal
import _pydecimal
import sys
import timeit

PAIRS = [
    ("1234.56", "1.055"),
    ("1234567890.123456789012345678901234", "9.876543210987654321098765432109876"),
]

OPERATIONS = [
    ("add", "x + y"),
    ("subtract", "x - y"),
    ("multiply", "x * y"),
    ("divide", "x / y"),
    ("less", "x < y"),
    ("equal", "x == y"),
    ("hash", "hash(x)"),
    ("round", "x.quantize(cent)"),
    ("print", "str(x)"),
    ("read", "Decimal(text)"),
]


def shortest(statement, names):
    timer = timeit.Timer(statement, globals=names)
    count = 100
    while timer.timeit(count) < 0.04:
        count *= 2
    return min(timer.repeat(15, count)) / count * 1e9


def measure(module, first, second, statement):
    module.setcontext(module.Context(prec=34))
    names = {
        "x": module.Decimal(first),
        "y": module.Decimal(second),
        "cent": module.Decimal("0.01"),
        "text": first,
        "Decimal": module.Decimal,
    }
    if statement == "hash(x)" and module is _pydecimal:
        return shortest("x.__hash__()", names) - shortest("x", names)
    return shortest(statement, names) - shortest("x", names)


def main():
    print(f"Python {sys.version.split()[0]}\n")
    print("| Operation | Digits | decimal | _pydecimal |")
    print("| --- | --- | --- | --- |")
    for first, second in PAIRS:
        digits = sum(each.isdigit() for each in first)
        for name, statement in OPERATIONS:
            times = [measure(module, first, second, statement) for module in (_decimal, _pydecimal)]
            print(f"| {name} | {digits} | " + " | ".join(f"{each:.0f}" for each in times) + " |")


if __name__ == "__main__":
    main()
