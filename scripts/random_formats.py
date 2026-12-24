"""Write random numbers with their bytes, as other libraries encode them.

Each line has the encoding, the bytes, the number that they stand for, and the
bytes that the number is written to. These differ from the first when those
were not canonical.

    python scripts/random_formats.py formats.txt --count 100000 --decnumber libdecnumber.so

The binary encoding of 128 bits comes from `bson`, which is part of `pymongo`.
The packed encoding of 32, 64 and 128 bits comes from decNumber, the library of
the author of the specification, built as a shared library. Without
`--decnumber` the packed encoding is left out.
"""

import argparse
import ctypes
import random
import sys
from decimal import Decimal

from bson.decimal128 import Decimal128


class DecNumber:
    """The functions of decNumber for the text of a format."""

    def __init__(self, path):
        self.library = ctypes.CDLL(path)

    def text(self, data):
        """Answer the text of the bytes, which begin with the sign."""
        text = ctypes.create_string_buffer(64)
        getattr(self.library, f"decimal{len(data) * 8}ToString")(self.native(data), text)
        return text.value.decode("ascii")

    def encode(self, text, width):
        context = ctypes.create_string_buffer(64)
        self.library.decContextDefault(context, width)
        result = ctypes.create_string_buffer(width // 8)
        getattr(self.library, f"decimal{width}FromString")(result, text.encode("ascii"), context)
        return self.native(result.raw)

    @staticmethod
    def native(data):
        return data[::-1] if sys.byteorder == "little" else data


def random_number(pick, precision, largest):
    kind = pick.random()
    sign = pick.choice(["", "-"])
    if kind < 0.01:
        return sign + "Infinity"
    if kind < 0.02:
        return "NaN"
    digits = pick.randrange(10 ** pick.randint(1, precision))
    if kind < 0.05:
        digits = 0
    smallest = 2 - largest - precision
    exponent = pick.randint(smallest, largest - precision + 1)
    if kind < 0.6:
        exponent = pick.randint(-precision, 5)
    return str(Decimal(f"{sign}{digits}E{exponent:+d}"))


def binary_lines(pick, count):
    for _ in range(count):
        text = random_number(pick, 34, 6144)
        encoded = Decimal128(text)
        data = encoded.bid[::-1].hex()
        yield f"binary {data} {encoded.to_decimal()} {data}"


def packed_lines(pick, count, library):
    for index in range(count):
        width, precision, largest = pick.choice([(32, 7, 96), (64, 16, 384), (128, 34, 6144), (128, 34, 6144)])
        if index % 2:
            data = library.encode(random_number(pick, precision, largest), width)
        else:
            data = pick.randbytes(width // 8)
        text = library.text(data)
        yield f"packed {data.hex()} {text} {library.encode(text, width).hex()}"


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("file")
    parser.add_argument("--count", type=int, default=100000, help="how many numbers for each encoding")
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--decnumber", help="the path of the shared library")
    options = parser.parse_args()
    pick = random.Random(options.seed)
    with open(options.file, "w", encoding="ascii", newline="\n") as stream:
        for line in binary_lines(pick, options.count):
            stream.write(line + "\n")
        if options.decnumber:
            for line in packed_lines(pick, options.count, DecNumber(options.decnumber)):
                stream.write(line + "\n")


if __name__ == "__main__":
    main()
