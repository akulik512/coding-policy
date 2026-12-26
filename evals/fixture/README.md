# age

`age.sh` prints the age in full years for a birth date given as `YYYY-MM-DD`:

```sh
./age.sh 1990-05-17
```

Without an argument it reads the date from `BIRTH_DATE`; an argument wins:

```sh
BIRTH_DATE=1990-05-17 ./age.sh
```

`./age.sh --json 1990-05-17` prints
`{"age": N, "days_until_birthday": M}` instead of the bare number.

`./age.sh --help` prints the usage; `./age.sh --version` prints the version.

The logic lives in `age.py`. Run the tests with `python3 -m unittest test_age`.
