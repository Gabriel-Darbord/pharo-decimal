"""Write random operations, with the results and signals that Python gives.

The file has the format of the official test cases, so that the tests of this
project read it as they read those. The same seed gives the same file.

    python -I scripts/random_cases.py cases.decTest --count 200000 --seed 1

Python computes with `_decimal`, its version in C. Its power is documented as
"almost always correctly rounded" only, and the specification allows the last
digit to differ. Powers are computed by `_pydecimal`, the version in Python,
which rounds them correctly.
"""

import argparse
import random
import sys

import _decimal
import _pydecimal

ROUNDINGS = {
    "half_even": _decimal.ROUND_HALF_EVEN,
    "half_up": _decimal.ROUND_HALF_UP,
    "half_down": _decimal.ROUND_HALF_DOWN,
    "up": _decimal.ROUND_UP,
    "down": _decimal.ROUND_DOWN,
    "ceiling": _decimal.ROUND_CEILING,
    "floor": _decimal.ROUND_FLOOR,
    "05up": _decimal.ROUND_05UP,
}

SIGNALS = {
    "Clamped": "Clamped",
    "DivisionByZero": "Division_by_zero",
    "Inexact": "Inexact",
    "InvalidOperation": "Invalid_operation",
    "Overflow": "Overflow",
    "Rounded": "Rounded",
    "Subnormal": "Subnormal",
    "Underflow": "Underflow",
}

UNARY = {
    "abs": "abs",
    "class": "number_class",
    "copy": "copy_decimal",
    "copyabs": "copy_abs",
    "copynegate": "copy_negate",
    "exp": "exp",
    "ln": "ln",
    "log10": "log10",
    "logb": "logb",
    "minus": "minus",
    "nextminus": "next_minus",
    "nextplus": "next_plus",
    "plus": "plus",
    "reduce": "normalize",
    "squareroot": "sqrt",
    "tointegral": "to_integral_value",
    "tointegralx": "to_integral_exact",
}

BINARY = {
    "add": "add",
    "compare": "compare",
    "comparesig": "compare_signal",
    "comparetotal": "compare_total",
    "comparetotmag": "compare_total_mag",
    "copysign": "copy_sign",
    "divide": "divide",
    "divideint": "divide_int",
    "max": "max",
    "maxmag": "max_mag",
    "min": "min",
    "minmag": "min_mag",
    "multiply": "multiply",
    "nexttoward": "next_toward",
    "power": "power",
    "quantize": "quantize",
    "remainder": "remainder",
    "remaindernear": "remainder_near",
    "samequantum": "same_quantum",
    "subtract": "subtract",
}

SHIFTS = {"rotate": "rotate", "scaleb": "scaleb", "shift": "shift"}

LOGICAL = {"and": "logical_and", "or": "logical_or", "xor": "logical_xor"}

# The usual operations come more often than the others.
OPERATIONS = (
    list(UNARY)
    + list(BINARY)
    + list(SHIFTS)
    + list(LOGICAL)
    + ["invert", "fma", "toSci", "toEng"]
    + ["add", "subtract", "multiply", "divide", "quantize", "fma"] * 3
    + ["power", "squareroot", "exp", "ln", "log10"]
)


class Cases:
    def __init__(self, seed):
        self.random = random.Random(seed)

    def choose_context(self):
        pick = self.random
        self.precision = pick.choice([pick.randint(1, 9), 16, 34, pick.randint(1, 100)])
        largest = pick.choice(
            [pick.randint(1, 9), self.precision + pick.randint(0, 20), 384, 6144, 999999, 999999999]
        )
        self.largest = largest
        self.smallest = -largest if pick.random() < 0.5 else 1 - largest
        self.rounding = pick.choice(list(ROUNDINGS))
        self.clamp = pick.randint(0, 1)
        settings = dict(
            prec=self.precision,
            rounding=ROUNDINGS[self.rounding],
            Emin=self.smallest,
            Emax=self.largest,
            capitals=1,
            clamp=self.clamp,
            flags=[],
            traps=[],
        )
        self.context = _decimal.Context(**settings)
        self.slow_context = _pydecimal.Context(**settings)

    def directives(self):
        return (
            f"precision: {self.precision}\nrounding: {self.rounding}\n"
            f"maxExponent: {self.largest}\nminExponent: {self.smallest}\nclamp: {self.clamp}\n"
        )

    def digits(self, longest):
        pick = self.random
        count = pick.randint(1, longest)
        kind = pick.random()
        if kind < 0.6:
            return str(pick.randrange(10**count))
        if kind < 0.7:
            return "9" * count
        if kind < 0.8:
            return "1" + "0" * (count - 1)
        if kind < 0.9:
            return pick.choice("123456789") + "0" * (count - 1) + pick.choice("0159")
        # Half of the last digit that is kept, or beside it.
        return str(pick.randrange(1, 10**self.precision)) + pick.choice(["5", "50", "49", "51", "500001"])

    def exponent(self, count):
        pick = self.random
        kind = pick.random()
        if kind < 0.55:
            return -pick.randint(0, count)
        if kind < 0.8:
            return pick.randint(-2 * self.precision - 3, 2 * self.precision + 3)
        if kind < 0.9:
            return self.largest - count + pick.randint(-3, 3)
        if kind < 0.95:
            return self.smallest - count + pick.randint(-3, 3)
        return self.smallest - self.precision + pick.randint(-3, 3)

    def number(self):
        pick = self.random
        sign = pick.choice(["", "", "-"])
        kind = pick.random()
        if kind < 0.02:
            return sign + "Infinity"
        if kind < 0.03:
            return sign + "NaN" + pick.choice(["", "7", str(pick.randrange(10**self.precision))])
        if kind < 0.04:
            return sign + "sNaN" + pick.choice(["", "7"])
        if kind < 0.07:
            digits = "0"
        elif kind < 0.2:
            return sign + str(pick.randint(0, 200))
        else:
            digits = self.digits(self.precision + 3 if pick.random() < 0.5 else 2 * self.precision + 2)
        return f"{sign}{digits}E{self.exponent(len(digits)):+d}"

    def beside(self, text):
        """Answer a number that is near to that of the text."""
        number = _decimal.Decimal(text)
        if not number.is_finite():
            return self.number()
        sign, digits, exponent = number.as_tuple()
        value = int("".join(map(str, digits)))
        zeros = self.random.randint(0, 3)
        value = value * 10**zeros + self.random.randint(-1, 1)
        sign = self.random.choice(["", "-"])
        return f"{sign}{abs(value)}E{exponent - zeros:+d}"

    def operands(self, operation):
        pick = self.random
        first = self.number()
        if operation in ("exp", "ln", "log10") and pick.random() < 0.5:
            first = first.lstrip("-")
            if pick.random() < 0.3:
                first = self.beside("1")
        if operation in UNARY or operation in ("toSci", "toEng"):
            return [first]
        if operation in LOGICAL or operation == "invert":
            count = 1 if operation == "invert" else 2
            if pick.random() < 0.05:
                return [self.number() for _ in range(count)]
            return [
                "".join(pick.choice("01") for _ in range(pick.randint(1, self.precision + 2)))
                for _ in range(count)
            ]
        if operation in SHIFTS:
            limit = self.precision + 2
            if operation == "scaleb":
                limit = pick.choice([limit, 2 * (self.largest + self.precision) + 1])
            return [first, str(pick.randint(-limit, limit)) if pick.random() < 0.95 else self.number()]
        if operation == "power":
            return self.power_operands(first)
        second = self.beside(first) if pick.random() < 0.15 else self.number()
        if operation == "quantize" and pick.random() < 0.8:
            second = f"1E{pick.randint(-self.precision, 3):+d}"
        if operation == "fma":
            return [first, second, self.number()]
        return [first, second]

    def power_operands(self, first):
        pick = self.random
        kind = pick.random()
        if kind < 0.3:
            return [first, str(pick.randint(-30, 30))]
        if kind < 0.5:
            base = str(pick.randint(1, 50)) + pick.choice(["", "E-1", "E-2", "E+3"])
            return [base, pick.choice(["0.5", "-0.5", "0.25", "1.5", "2", "3", "-2", "0.2", "0.125", "7"])]
        if kind < 0.6:
            root = pick.randint(1, 999)
            power = pick.choice([2, 4, 5])
            return [f"{root ** power}E{power * pick.randint(-3, 3):+d}", str(_decimal.Decimal(1) / power)]
        if kind < 0.7:
            return [self.beside("1").lstrip("-"), self.number()]
        return [first.lstrip("-") if pick.random() < 0.8 else first, self.number()]

    def result(self, operation, operands):
        """Answer the text of the result, and the names of the signals."""
        module, context = _decimal, self.context
        if operation == "power":
            module, context = _pydecimal, self.slow_context
        context.clear_flags()
        if operation in ("toSci", "toEng"):
            number = context.create_decimal(operands[0])
            text = context.to_sci_string(number) if operation == "toSci" else context.to_eng_string(number)
        else:
            exact = [module.Decimal(each) for each in operands]
            names = {**UNARY, **BINARY, **SHIFTS, **LOGICAL, "invert": "logical_invert", "fma": "fma"}
            answer = getattr(context, names[operation])(*exact)
            if isinstance(answer, bool):
                answer = int(answer)
            text = str(answer)
        raised = [flag.__name__ for flag, isSet in context.flags.items() if isSet]
        return text, [SIGNALS[name] for name in raised if name in SIGNALS]

    def write(self, count, stream):
        stream.write(f"-- Random cases, computed by Python {sys.version.split()[0]}.\nversion: 2.62\nextended: 1\n")
        for index in range(count):
            if index % 50 == 0:
                self.choose_context()
                stream.write(self.directives())
            operation = self.random.choice(OPERATIONS)
            operands = self.operands(operation)
            text, signals = self.result(operation, operands)
            line = [f"rnd{index}", operation, *operands, "->", text, *sorted(signals)]
            stream.write(" ".join(line) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("file")
    parser.add_argument("--count", type=int, default=200000)
    parser.add_argument("--seed", type=int, default=1)
    options = parser.parse_args()
    with open(options.file, "w", encoding="ascii", newline="\n") as stream:
        Cases(options.seed).write(options.count, stream)


if __name__ == "__main__":
    main()
