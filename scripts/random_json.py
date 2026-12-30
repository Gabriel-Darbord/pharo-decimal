"""Compare how Pharo and Python read and write numbers in JSON.

    python -I scripts/random_json.py write DIRECTORY --count 20000 --seed 1

writes DIRECTORY/documents.txt: random documents, with the values that the
module `json` of Python reads in them with `parse_float=Decimal`. The tests of
this project read them, and write them again to files `written-*.txt` in the
same directory. Then

    python -I scripts/random_json.py check DIRECTORY

reads those files and says where a value or a digit has changed. The same seed
gives the same documents.

Each line is a list in JSON, whose first element says what the line is:

- "float range": a document, and its values. The exponents are those of a Float.
- "any range": the same, but an exponent of the document is larger.
- "decimals": a list of texts, one for each decimal number to write.

In the values, a text begins with S, an integer with I and a decimal number
with D, so that no reader changes the digits.
"""

import argparse
import json
import pathlib
import random
import sys
from decimal import Decimal

CHARACTERS = ["a", "Z", " ", "0", ".", "/", "\\", '"', "'", "{", "\n", "\t", "\x01", "\x7f", "é", "€", "日", "😀"]


def typed(value):
    """Answer the value with a text for each number and for each text."""
    if isinstance(value, dict):
        return {key: typed(each) for key, each in value.items()}
    if isinstance(value, list):
        return [typed(each) for each in value]
    if isinstance(value, str):
        return "S" + value
    if value is None or isinstance(value, bool):
        return value
    return ("D" if isinstance(value, Decimal) else "I") + str(value)


def read(text):
    return json.loads(text, parse_float=Decimal)


class Documents:
    def __init__(self, seed):
        self.random = random.Random(seed)
        self.wide = False

    def digits(self):
        pick = self.random
        count = pick.choice([1, 2, 2, 3, 5, 9, 17, 34, 35, pick.randint(1, 120)])
        kind = pick.random()
        if kind < 0.7:
            return "".join(pick.choice("0123456789") for _ in range(count))
        if kind < 0.85:
            return pick.choice(["", "1", "5"]) + "0" * count
        return "9" * count

    def number(self):
        pick = self.random
        text = pick.choice(["", "", "-"]) + (self.digits().lstrip("0") or "0")
        kind = pick.random()
        if kind < 0.25:
            return text
        if kind < 0.85:
            text += "." + self.digits()
        if kind > 0.65:
            limit = 999999999 if self.wide else 1022
            exponent = pick.choice([pick.randint(0, 9), pick.randint(0, 50), pick.randint(0, limit)])
            text += pick.choice("eE") + pick.choice(["", "+", "-"]) + pick.choice(["", "", "0"]) + str(exponent)
        return text

    def string(self):
        pick = self.random
        text = "".join(pick.choice(CHARACTERS) for _ in range(pick.randint(0, 8)))
        return json.dumps(text, ensure_ascii=pick.random() < 0.5)

    def space(self):
        return self.random.choice(["", "", "", " ", "\n", "\t ", "\r\n"])

    def value(self, depth):
        kind = self.random.random()
        if depth > 0 and kind < 0.25:
            return "[" + ",".join(self.value(depth - 1) for _ in range(self.random.randint(0, 5))) + self.space() + "]"
        if depth > 0 and kind < 0.5:
            members = (
                self.space() + self.string() + self.space() + ":" + self.value(depth - 1)
                for _ in range(self.random.randint(0, 5))
            )
            return "{" + ",".join(members) + self.space() + "}"
        if kind < 0.9:
            text = self.number()
        elif kind < 0.95:
            text = self.string()
        else:
            text = self.random.choice(["true", "false", "null"])
        return self.space() + text + self.space()

    def decimals(self):
        """Answer texts of numbers in all the forms that a calculation gives."""
        pick = self.random
        exponents = [0, -2, -pick.randint(0, 40), pick.randint(1, 40), pick.randint(-1000, 900)]
        numbers = [Decimal(f"{pick.choice(['', '-'])}{self.digits()}E{pick.choice(exponents)}") for _ in range(5)]
        return [str(each) for each in numbers]

    def lines(self, count):
        for index in range(count):
            if index % 10 == 0:
                yield ["decimals", self.decimals()]
                continue
            self.wide = index % 10 == 1
            document = self.value(4)
            if self.wide:
                document = f"[{document}, 1E+{self.random.randint(1024, 999999999)}]"
            yield ["any range" if self.wide else "float range", document, typed(read(document))]


def write(directory, options):
    with open(directory / "documents.txt", "w", encoding="ascii", newline="\n") as stream:
        for line in Documents(options.seed).lines(options.count):
            stream.write(json.dumps(line) + "\n")


def is_same(expected, value):
    """Compare all the digits. A decimal number whose text has no point and no
    exponent, such as 5, is an integer for who reads it, and an integer has no
    sign when it is zero."""
    if isinstance(expected, dict):
        return (
            isinstance(value, dict)
            and expected.keys() == value.keys()
            and all(is_same(each, value[key]) for key, each in expected.items())
        )
    if isinstance(expected, list):
        return isinstance(value, list) and len(expected) == len(value) and all(map(is_same, expected, value))
    if isinstance(expected, Decimal) and expected.as_tuple().exponent == 0:
        expected = int(expected)
    return typed(expected) == typed(value)


def is_right(line, written):
    kind, source, *_ = line
    return is_same([Decimal(text) for text in source] if kind == "decimals" else read(source), read(written))


def check_file(path, documents):
    """Answer how many documents are wrong or missing. A line in the file is the
    index of a document and what Pharo wrote for it. NeoJSON does not read an
    exponent beyond the range of a Float, so such a document may be missing."""
    missing = {index for index, line in enumerate(documents, 1) if line[0] != "any range"}
    wrong = 0
    lines = path.read_bytes().decode("utf-8").removesuffix("\n").split("\n")
    for text in lines:
        index, written = json.loads(text)
        missing.discard(index)
        if not is_right(documents[index - 1], written):
            wrong += 1
            if wrong <= 20:
                print(f"{path.name}, document {index}: {documents[index - 1][1]!a} was written as {written!a}")
    print(f"{path.name}: {len(lines)} documents, {wrong} wrong, {len(missing)} missing")
    return wrong + len(missing)


def check(directory, options):
    documents = [json.loads(line) for line in (directory / "documents.txt").read_text(encoding="ascii").splitlines()]
    files = sorted(directory.glob("written-*.txt"))
    if len(files) < options.files:
        print(f"{len(files)} files were written instead of {options.files}")
        return 1
    return 1 if sum(check_file(path, documents) for path in files) else 0


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("action", choices=["write", "check"])
    parser.add_argument("directory", type=pathlib.Path)
    parser.add_argument("--count", type=int, default=20000)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--files", type=int, default=2, help="how many files the tests write")
    options = parser.parse_args()
    sys.exit({"write": write, "check": check}[options.action](options.directory, options))


if __name__ == "__main__":
    main()
