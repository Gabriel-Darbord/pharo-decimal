#!/bin/sh
# Make all the data that the tests read, in a new directory.
#
#     sh scripts/test_data.sh /tmp/decimal
#
# It needs Linux, curl, git, unzip, a C compiler and Python 3.14. The last lines
# write the file `environment` with the variables that the tests look for. What
# is downloaded is refused when its checksum has changed.
set -eu

scripts=$(cd "$(dirname "$0")" && pwd)
mkdir -p "$1"
cd "$1"

download() {
    curl --fail --silent --show-error --location --retry 5 --retry-all-errors --output "$1" "$2"
    echo "$3  $1" | sha256sum --check
}

# The official test cases. The tests read the archive itself.
mkdir -p cases
download cases/dectest.zip https://speleotrove.com/decimal/dectest.zip \
    b70a224cd52e82b7a8150aedac5efa2d0cb3941696fd829bdbe674f9f65c3926

# The library of the author of the specification, for the packed encoding. Its
# code breaks the aliasing rules of C, so the compiler must not rely on them.
download decnumber.zip https://speleotrove.com/decimal/decNumber-icu-368.zip \
    14ec2cf30b58758493a7661b78b80abfb281652b61a425b85cda83173518fe25
unzip -q -o decnumber.zip -d decnumber
sources=decnumber/decNumber
cc -shared -fPIC -O2 -fno-strict-aliasing -w -o libdecnumber.so \
    "$sources/decNumber.c" "$sources/decContext.c" \
    "$sources/decimal32.c" "$sources/decimal64.c" "$sources/decimal128.c"

# pymongo has the binary encoding.
python -m venv venv
venv/bin/python -m pip install --quiet --no-deps --only-binary :all: --require-hashes -r "$scripts/requirements.txt"

venv/bin/python -I "$scripts/random_cases.py" cases.decTest --count 200000 --seed 1
venv/bin/python -I "$scripts/random_formats.py" formats.txt --count 100000 --decnumber ./libdecnumber.so

# Documents in JSON that a reader must accept or refuse, by Nicolas Seriot, under
# the MIT licence. Git checks what it downloads against the name of the commit.
git init --quiet suite
git -C suite fetch --quiet --depth 1 https://github.com/nst/JSONTestSuite.git 1ef36fa01286573e846ac449e8683f8833c5b26a
git -C suite checkout --quiet FETCH_HEAD -- test_parsing test_transform

# The tests write files in this directory, which `random_json.py check` reads.
mkdir -p json
venv/bin/python -I "$scripts/random_json.py" write json --count 20000 --seed 1

cat > environment <<END
DECIMAL_TEST_DATA=$PWD/cases
DECIMAL_RANDOM_CASES=$PWD/cases.decTest
DECIMAL_RANDOM_FORMATS=$PWD/formats.txt
DECIMAL_JSON_SUITE=$PWD/suite
DECIMAL_RANDOM_JSON=$PWD/json
DECIMAL_DOCUMENTATION=$(dirname "$scripts")
END
