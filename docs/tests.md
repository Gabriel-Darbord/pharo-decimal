# How it is checked

The tests are in the packages `Decimal-Tests` and `Decimal-NeoJSON-Tests`. Load the group `Tests` of the baseline. The numbers load without the tests and without any test data.

## The official test cases

Mike Cowlishaw, who wrote the General Decimal Arithmetic specification, also wrote test cases for it. They give the result and the signals of each operation. `DecimalOfficialTest` runs version 2.62 and compares both.

The files are not in this repository, because they do not say under which licence they are. `DecimalTestFiles` downloads them from https://speleotrove.com/decimal/dectest.zip and refuses an archive with another SHA-256 than the one it knows. The archive is kept in the directory that the environment variable `DECIMAL_TEST_DATA` names, or in `decimal-test-data` in the working directory. If the archive cannot be had, the tests fail.

Some cases are not run. `DecimalOfficialTest new leftOut` answers their names with the reason:

- 22 cases of `exp`, `ln`, `log10` and `power` expect that a precision or an exponent with more than six digits is refused. This is a limit of the program decNumber. The specification does not have it. The tests of Python leave out the same cases.
- 72 cases copy bytes that are not canonical and expect the same bytes. A decimal number here is no longer its bytes. The tests of Python leave out all cases with bytes.

The 141 cases with the operand `#` are not run either. It stands for a null reference in C, which an operation here cannot get.

## Beside Python

`DecimalPythonTest` compares the result and the signals of random operations with those of the module `decimal` of Python. A script writes the cases:

```sh
python -I scripts/random_cases.py cases.decTest --count 200000 --seed 1
export DECIMAL_RANDOM_CASES=$PWD/cases.decTest
```

They have all operations, all roundings, precisions from 1 to 100, and special values. The module written in C does not promise the last digit of a power, so the script takes powers from the module written in Python.

## Beside other libraries

`DecimalLibrariesTest` compares the bytes of the formats of IEEE 754. The binary encoding comes from the package `pymongo`, and the packed encoding from the C library decNumber:

```sh
python -I scripts/random_formats.py formats.txt --count 100000 --decnumber libdecnumber.so
export DECIMAL_RANDOM_FORMATS=$PWD/formats.txt
```

## JSON

`DecimalSTONTest` and `DecimalNeoJSONTest` run the same tests with the two libraries. Two of these tests need files.

Which texts are accepted is compared on the files of [JSONTestSuite](https://github.com/nst/JSONTestSuite), by Nicolas Seriot, under the MIT licence. On each file, a reader must accept or refuse what the one that it extends does. For two files, the test for STON says itself what is expected. `STONReader` computes the power of ten. It accepts `123e-10000000` after some minutes, and the exponent of the other file has more than 100 digits, so no memory can hold its power of ten.

The values and digits are compared with those of the module `json` of Python, with `parse_float=Decimal`. A script writes random documents and what Python reads in them. The tests read them and write them again, and then the script checks what they wrote:

```sh
git clone https://github.com/nst/JSONTestSuite.git suite
git -C suite checkout 1ef36fa01286573e846ac449e8683f8833c5b26a
mkdir json
python -I scripts/random_json.py write json --count 20000 --seed 1
export DECIMAL_JSON_SUITE=$PWD/suite DECIMAL_RANDOM_JSON=$PWD/json
# run the tests, then
python -I scripts/random_json.py check json
```

## All the files at once

On Linux, `sh scripts/test_data.sh DIRECTORY` makes all of this, and the archive of the official cases, from pinned versions. It writes the variables in the file `environment` of that directory. The CI uses it.

The tests that need a file are skipped when its variable is not set. The official cases are never skipped.

## Other checks

- Random pairs of decimal numbers, integers, fractions and floats are compared with the exact fractions, for `=`, `<` and `hash`.
- Eight processes with eight contexts run at the same time, and give the results that they give alone.
- `DecimalExamplesTest` runs the examples in the class comments, and those on these pages when `DECIMAL_DOCUMENTATION` names the root of the project.
