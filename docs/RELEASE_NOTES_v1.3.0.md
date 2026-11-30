# Release Notes - 🔎 dotenv-fp v1.3.0

**Release Date:** November 30, 2026

## 🚀 Overview

See where every value came from, write defaults in `.env` files, and leak
fewer secrets. The unit is a third shorter and easier to read.

## ✨ New

- **`ToReport()`** — every variable, its redacted value and its source:

  ```text
  KEY           VALUE                                  SOURCE
  ------------  -------------------------------------  ---------------
  APP_PORT      8080                                   .env.production
  DATABASE_URL  postgres://[REDACTED]@localhost/hello  .env
  APP_DEBUG     false                                  OS environment

  3 variables, 2 files loaded
  ```

- **`${VAR:-default}`** — used when `VAR` is unset or empty. Defaults may
  contain references: `${XDG_CACHE_HOME:-${HOME}/.cache}`.
- **`TDotEnvPair.Source`** — the source of each pair from `AsArray`.
- **Verbose mode** reports keys skipped because the OS environment wins.

## 🛡️ Security

- `GenerateExample()` copied the lines of multi-line values into the example
  file. **If you generated an example from a `.env` with a multi-line key or
  certificate, check it, and rotate the secret if it was shared.**
- Error messages printed secret values and whole malformed lines.
- Redaction missed `PASSWD`, `PASSPHRASE`, `ACCESS_KEY`, `APIKEY`, `*_PASS`,
  `*_PWD` and credentials inside URLs.

## 🐛 Fixes

- Changing a copy of a `TDotEnv` changed the original.
- `PRICE=$100` loaded as an empty value.
- `"\\$VAR"` did not expand `VAR`.
- Trailing spaces on the first line of a multi-line value were lost.
- `export` followed by a tab was not recognised.
- A byte order mark hid the first key in `LoadFromString()`.

## ⚠️ Behaviour changes

| Before | Now |
|--------|-----|
| `KEY=value#comment` loads `value` | Loads `value#comment`; write `value #comment` |
| `KEY=$1` loads an empty value | Loads `$1` |
| `GenerateExample()` copies invalid lines | Drops them, and keys such as `my-key` |
| `Load()` raises a system exception for an unreadable file | Raises `EDotEnvException` |

## ✅ Validation

- FPC 3.2.2 on Windows: 143 tests, 0 errors, 0 failures, 0 leaked blocks
- Lazarus package and all five examples build; examples run
- 60,000 random inputs compared with v1.2.2
- Linux is verified by CI
